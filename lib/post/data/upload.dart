import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/tag/tag.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final Logger _logger = Logger('PostUpload');

/// Media extensions accepted by e621/e926 post uploads.
const Set<String> allowedUploadExtensions = {
  'jpg',
  'jpeg',
  'png',
  'gif',
  'webp',
  'webm',
  'mp4',
};

/// Image extensions that can be previewed directly with `Image.file`.
const Set<String> previewableUploadImageExtensions = {
  'jpg',
  'jpeg',
  'png',
  'gif',
  'webp',
};

/// Valid post rating codes accepted by `POST /uploads.json`.
const Set<String> allowedUploadRatings = {'s', 'q', 'e'};

/// Default client-side upload size ceiling (100 MiB).
const int defaultMaxUploadBytes = 100 * 1024 * 1024;

/// Recommended minimum tag count shown as a pre-check warning (#76).
/// e621's help:upload page asks for at least four tags.
const int recommendedMinUploadTags = 4;

/// Tags associated with e621 Avoid Posting (DNP) entries.
const Set<String> dnpUploadHintTags = {'avoid_posting', 'conditional_dnp'};

/// Why [PostUploadRequest.validate] rejected the request.
enum PostUploadError {
  noFile,
  fileMissing,
  fileEmpty,
  fileTooLarge,
  badExtension,
  noTags,
  badRating,
  badParentId,
}

/// Non-blocking guideline warnings surfaced during upload pre-check (#76).
enum PostUploadWarning { lowTagCount, missingSource, dnpTag }

/// Severity level for a pre-check entry.
enum PostUploadCheckSeverity { blocker, warning }

/// A single pre-check finding (either a hard blocker or a guideline warning).
class PostUploadCheckItem {
  const PostUploadCheckItem.blocker(this.error, {this.detail})
    : severity = PostUploadCheckSeverity.blocker,
      warning = null;

  const PostUploadCheckItem.warning(this.warning, {this.detail})
    : severity = PostUploadCheckSeverity.warning,
      error = null;

  final PostUploadCheckSeverity severity;
  final PostUploadError? error;
  final PostUploadWarning? warning;
  final String? detail;
}

/// Aggregated result of running local e621 upload guideline pre-checks (#76).
class PostUploadPrecheckResult {
  const PostUploadPrecheckResult({required this.items, required this.tagCount});

  final List<PostUploadCheckItem> items;
  final int tagCount;

  bool get hasBlockers =>
      items.any((e) => e.severity == PostUploadCheckSeverity.blocker);

  bool get hasWarnings =>
      items.any((e) => e.severity == PostUploadCheckSeverity.warning);

  List<PostUploadCheckItem> get blockers => items
      .where((e) => e.severity == PostUploadCheckSeverity.blocker)
      .toList();

  List<PostUploadCheckItem> get warnings => items
      .where((e) => e.severity == PostUploadCheckSeverity.warning)
      .toList();
}

/// Why a draft was saved to [UploadDraftStore].
enum UploadDraftReason { manual, precheck, quota }

/// Persisted upload form draft (#76).
class PostUploadDraft {
  const PostUploadDraft({
    required this.id,
    required this.filePath,
    required this.tagString,
    required this.rating,
    required this.sources,
    required this.description,
    required this.parentId,
    required this.asPending,
    required this.updatedAt,
    this.reason = UploadDraftReason.manual,
  });

  factory PostUploadDraft.fromJson(Map<String, dynamic> json) {
    final String rawReason = json['reason']?.toString() ?? 'manual';
    final UploadDraftReason reason = UploadDraftReason.values.firstWhere(
      (e) => e.name == rawReason,
      orElse: () => UploadDraftReason.manual,
    );
    final rawSources = json['sources'];
    final List<String> sources = rawSources is List
        ? rawSources.map((e) => e.toString()).toList()
        : const [];
    final rawParent = json['parent_id'];
    final int? parentId = rawParent is int
        ? rawParent
        : (rawParent == null ? null : int.tryParse(rawParent.toString()));
    return PostUploadDraft(
      id: json['id']?.toString() ?? '',
      filePath: json['file_path']?.toString() ?? '',
      tagString: json['tag_string']?.toString() ?? '',
      rating: json['rating']?.toString() ?? 'q',
      sources: sources,
      description: json['description']?.toString() ?? '',
      parentId: parentId,
      asPending: json['as_pending'] == true,
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
      reason: reason,
    );
  }

  final String id;
  final String filePath;
  final String tagString;
  final String rating;
  final List<String> sources;
  final String description;
  final int? parentId;
  final bool asPending;
  final DateTime updatedAt;
  final UploadDraftReason reason;

  PostUploadRequest toRequest() => PostUploadRequest(
    filePath: filePath,
    tagString: tagString,
    rating: rating,
    sources: sources,
    description: description.isEmpty ? null : description,
    parentId: parentId,
    asPending: asPending,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'file_path': filePath,
    'tag_string': tagString,
    'rating': rating,
    'sources': sources,
    'description': description,
    'parent_id': parentId,
    'as_pending': asPending,
    'updated_at': updatedAt.toIso8601String(),
    'reason': reason.name,
  };
}

/// File-backed persistent draft store for upload forms (#76).
///
/// Mirrors `#74`'s JSON file storage strategy (`upload_drafts.json` under the
/// app support directory, atomic rename write, bounded at [maxDrafts]) so
/// `SharedPreferences` startup RAM is unaffected.
class UploadDraftStore {
  UploadDraftStore._();

  static const int maxDrafts = 20;
  static const String _fileName = 'upload_drafts.json';

  static Future<File> _resolveFile() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File(p.join(dir.path, _fileName));
  }

  /// Lists stored drafts, newest first. An unreadable file reads as
  /// empty: the draft picker then simply shows nothing.
  static Future<List<PostUploadDraft>> list() async {
    try {
      return await _readAll();
    } on Object catch (e, s) {
      _logger.warn('Failed to read upload drafts', null, e, s);
      return [];
    }
  }

  /// Reads and sorts every stored draft; throws when the file cannot be
  /// read, so a writer can tell "nothing stored" from "storage broken".
  static Future<List<PostUploadDraft>> _readAll() async {
    final File file = await _resolveFile();
    // Only a missing file reads as empty. File.existsSync would also say
    // "missing" for a directory in its place; that must fail the read below.
    final FileSystemEntityType type = FileSystemEntity.typeSync(file.path);
    if (type == FileSystemEntityType.notFound) return [];
    final String raw = await file.readAsString();
    if (raw.trim().isEmpty) return [];
    final Object? decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    final List<PostUploadDraft> drafts = decoded
        .whereType<Map<String, dynamic>>()
        .map(PostUploadDraft.fromJson)
        // An entry with neither a file nor an id restores nothing.
        .where((e) => e.filePath.isNotEmpty || e.id.isNotEmpty)
        .toList();
    drafts.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return drafts;
  }

  /// Writes the store through [write], unless the current contents cannot
  /// be read: a file that failed to read is then left alone instead of being
  /// replaced by a list that lost every draft it held.
  static Future<void> _rewrite(
    List<PostUploadDraft> Function(List<PostUploadDraft> current) write,
  ) async {
    final List<PostUploadDraft> current;
    try {
      current = await _readAll();
    } on Object catch (e, s) {
      _logger.warn('Failed to read upload drafts', null, e, s);
      return;
    }
    await _writeAll(write(current));
  }

  static Future<void> _writeAll(List<PostUploadDraft> drafts) async {
    final File file = await _resolveFile();
    await file.parent.create(recursive: true);
    final File tmp = File('${file.path}.tmp');
    final List<PostUploadDraft> trimmed = drafts.take(maxDrafts).toList();
    final String encoded = jsonEncode(trimmed.map((e) => e.toJson()).toList());
    await tmp.writeAsString(encoded, flush: true);
    await tmp.rename(file.path);
  }

  /// Stores [request] as a draft, replacing the draft with [existingId],
  /// and returns it. A draft the store could not read is still returned, so
  /// the form keeps a handle on it; the file is then left untouched.
  static Future<PostUploadDraft> save(
    PostUploadRequest request, {
    String? existingId,
    UploadDraftReason reason = UploadDraftReason.manual,
  }) async {
    final String id = (existingId != null && existingId.isNotEmpty)
        ? existingId
        : DateTime.now().microsecondsSinceEpoch.toString();
    final PostUploadDraft draft = PostUploadDraft(
      id: id,
      filePath: request.filePath,
      tagString: request.tagString,
      rating: request.rating,
      sources: request.sources,
      description: request.description ?? '',
      parentId: request.parentId,
      asPending: request.asPending,
      updatedAt: DateTime.now(),
      reason: reason,
    );
    await _rewrite(
      (current) => [draft, ...current.where((e) => e.id != draft.id)],
    );
    return draft;
  }

  static Future<void> remove(String id) async {
    await _rewrite((current) => current.where((e) => e.id != id).toList());
  }

  static Future<void> clear() async {
    await _rewrite((_) => const []);
  }
}

/// Live upload quota snapshot fetched from the user endpoint (#76).
///
/// The server counts the slots an account has left, so the client reads that
/// number instead of reconstructing it from pending posts.
class UploadQuotaStatus {
  const UploadQuotaStatus({
    required this.uploadSlots,
    required this.canUploadFree,
  });

  /// Slots the server reports free; `null` for an unrestricted account or an
  /// instance that omits the field.
  final int? uploadSlots;

  /// Whether uploads do not use a slot: `upload_karma_free`,
  /// `can_upload_free` or `can_approve_posts`.
  final bool canUploadFree;

  int? get remaining => uploadSlots;

  bool get isExhausted => remaining != null && remaining! <= 0;
}

/// Fetches the signed-in user's upload quota (#76).
///
/// Reads one endpoint, `/users/me.json` (`/users/<username>.json` when
/// [username] is given), for `upload_slots`, `upload_karma_free`,
/// `can_upload_free` and `can_approve_posts`.
///
/// Returns `null` when unavailable so the upload form remains usable offline
/// or on instances that omit these fields. Cancellation is not a failed
/// lookup: a cancelled request is rethrown for the caller to handle.
Future<UploadQuotaStatus?> fetchUploadQuotaStatus(
  Dio dio, {
  String? username,
  CancelToken? cancelToken,
}) async {
  try {
    final Response<dynamic> response = await dio.get<dynamic>(
      '/users/${username ?? 'me'}.json',
      cancelToken: cancelToken,
    );
    final Object? data = response.data;
    if (data is! Map) return null;
    return UploadQuotaStatus(
      uploadSlots: _toInt(data['upload_slots']),
      canUploadFree:
          data['upload_karma_free'] == true ||
          data['can_upload_free'] == true ||
          data['can_approve_posts'] == true,
    );
  } on Object catch (e, s) {
    if (e is DioException && CancelToken.isCancel(e)) rethrow;
    _logger.warn('Failed to fetch upload quota', null, e, s);
    return null;
  }
}

int? _toInt(Object? raw) {
  if (raw is int) return raw;
  if (raw == null) return null;
  return int.tryParse(raw.toString());
}

/// Returns true when a server rejection indicates the upload limit was hit.
///
/// e621 answers every upload rejection with 412 (duplicates and bad files
/// included), so the status alone cannot tell the limit apart. The limit is
/// the rejection whose message says so ("Uploader have reached your upload
/// limit", hourly variant included), carried in `message` or `error`
/// depending on the endpoint's error shape.
bool isUploadLimitError(DioException e) {
  if (e.response?.statusCode != 412) return false;
  final Object? data = e.response?.data;
  if (data is! Map) return false;
  bool mentionsLimit(Object? field) =>
      field?.toString().toLowerCase().contains('upload limit') ?? false;
  return mentionsLimit(data['message']) || mentionsLimit(data['error']);
}

/// Strips what an upload's tag string must not carry (#68): negations
/// (`-tag`), search metatags (`rating:e`, `pool:123`) and duplicates.
/// Category prefixes (`artist:name`) stay, the server files those.
///
/// Returns the cleaned string and the tokens that were removed, so the form
/// can say what it dropped: the server would drop them without a word.
({String cleaned, List<String> removed}) sanitizeUploadTags(String raw) {
  final Set<String> seen = {};
  final List<String> kept = [];
  final List<String> removed = [];
  for (final String token in raw.split(RegExp(r'\s+'))) {
    final String tag = token.trim().toLowerCase();
    if (tag.isEmpty) continue;
    final int colon = tag.indexOf(':');
    final bool metatag =
        colon > 0 && metatagNames.contains(tag.substring(0, colon));
    if (tag.startsWith('-') || metatag || !seen.add(tag)) {
      removed.add(tag);
    } else {
      kept.add(tag);
    }
  }
  return (cleaned: kept.join(' '), removed: removed);
}

/// A validation failure: the error names the problem and the optional
/// detail carries the offending value (the extension, the rating code).
typedef PostUploadIssue = ({PostUploadError error, String? detail});

/// Request payload for uploading a local image or video to `POST /uploads.json`.
class PostUploadRequest {
  const PostUploadRequest({
    required this.filePath,
    required this.tagString,
    required this.rating,
    this.sources = const [],
    this.description,
    this.parentId,
    // Off by default: the server queues unprivileged uploaders' posts
    // anyway, and asking for it would push a privileged uploader's post
    // into the mod queue.
    this.asPending = false,
  });

  final String filePath;
  final String tagString;
  final String rating;
  final List<String> sources;
  final String? description;
  final int? parentId;
  final bool asPending;

  /// Validates local fields before opening a network request.
  /// Returns the failure when invalid, or `null` when ready.
  PostUploadIssue? validate({int maxBytes = defaultMaxUploadBytes}) {
    final trimmedPath = filePath.trim();
    if (trimmedPath.isEmpty) {
      return (error: PostUploadError.noFile, detail: null);
    }
    final file = File(trimmedPath);
    if (!file.existsSync()) {
      return (error: PostUploadError.fileMissing, detail: null);
    }
    final int size = file.lengthSync();
    if (size <= 0) {
      return (error: PostUploadError.fileEmpty, detail: null);
    }
    if (size > maxBytes) {
      return (error: PostUploadError.fileTooLarge, detail: null);
    }
    final String ext = p
        .extension(trimmedPath)
        .replaceFirst('.', '')
        .toLowerCase();
    if (!allowedUploadExtensions.contains(ext)) {
      return (error: PostUploadError.badExtension, detail: ext);
    }
    if (tagString.trim().isEmpty) {
      return (error: PostUploadError.noTags, detail: null);
    }
    if (!allowedUploadRatings.contains(rating)) {
      return (error: PostUploadError.badRating, detail: rating);
    }
    if (parentId != null && parentId! <= 0) {
      return (error: PostUploadError.badParentId, detail: null);
    }
    return null;
  }

  /// Runs both blocking validations and non-blocking e621 guideline checks (#76).
  ///
  /// With [checkFile] off, [validate] is skipped: the live preview runs this
  /// on every build and must not touch the disk each time. Only the real
  /// submit checks the file.
  PostUploadPrecheckResult precheck({
    int maxBytes = defaultMaxUploadBytes,
    int minRecommendedTags = recommendedMinUploadTags,
    bool checkFile = true,
  }) {
    final List<PostUploadCheckItem> items = [];
    if (checkFile) {
      final PostUploadIssue? blocker = validate(maxBytes: maxBytes);
      if (blocker != null) {
        items.add(
          PostUploadCheckItem.blocker(blocker.error, detail: blocker.detail),
        );
      }
    }
    // Count what the server will file: deduplicated, without negations and
    // metatags, which it drops without a word.
    final List<String> tokens = sanitizeUploadTags(
      tagString,
    ).cleaned.split(' ').where((e) => e.isNotEmpty).toList();
    if (tokens.isNotEmpty && tokens.length < minRecommendedTags) {
      items.add(
        PostUploadCheckItem.warning(
          PostUploadWarning.lowTagCount,
          detail: '${tokens.length}/$minRecommendedTags',
        ),
      );
    }
    final bool hasSource = sources.any((e) => e.trim().isNotEmpty);
    if (!hasSource) {
      items.add(
        const PostUploadCheckItem.warning(PostUploadWarning.missingSource),
      );
    }
    final List<String> dnpHits = tokens
        .where((t) => dnpUploadHintTags.contains(t))
        .toList();
    if (dnpHits.isNotEmpty) {
      items.add(
        PostUploadCheckItem.warning(
          PostUploadWarning.dnpTag,
          detail: dnpHits.join(', '),
        ),
      );
    }
    return PostUploadPrecheckResult(items: items, tagCount: tokens.length);
  }

  /// Builds the multipart [FormData] expected by e621 `POST /uploads.json`.
  Future<FormData> toFormData() async {
    final String normalizedSources = sources
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join('\n');
    final String trimmedDescription = (description ?? '').trim();
    return FormData.fromMap({
      'upload[file]': await MultipartFile.fromFile(
        filePath,
        filename: p.basename(filePath),
      ),
      'upload[tag_string]': tagString.trim(),
      'upload[rating]': rating,
      if (normalizedSources.isNotEmpty) 'upload[source]': normalizedSources,
      if (trimmedDescription.isNotEmpty)
        'upload[description]': trimmedDescription,
      if (parentId != null) 'upload[parent_id]': parentId.toString(),
      if (asPending) 'upload[as_pending]': '1',
    });
  }
}

/// Parsed response returned by `POST /uploads.json`.
///
/// e621 answers in two shapes: images usually process synchronously and
/// carry [postId], while videos and large files are queued and carry
/// [uploadId] with [location] pointing at the processing status page.
class PostUploadResult {
  const PostUploadResult({this.postId, this.uploadId, this.location});

  factory PostUploadResult.fromJson(Object? json) {
    if (json is! Map) {
      _logger.warn('Upload response carried no post or upload id');
      return const PostUploadResult();
    }
    final rawPostId = json['post_id'];
    final int? postId = rawPostId is int
        ? rawPostId
        : (rawPostId == null ? null : int.tryParse(rawPostId.toString()));
    final rawUploadId = json['upload_id'];
    final int? uploadId = rawUploadId is int
        ? rawUploadId
        : (rawUploadId == null ? null : int.tryParse(rawUploadId.toString()));
    if (postId == null && uploadId == null) {
      // The upload page then stays on "processing" with nothing to point
      // at; the field names say which shape the server answered with.
      // (Not named "keys": the redactor treats that attribute as a secret.)
      _logger.warn('Upload response carried no post or upload id', {
        'fields': json.keys.join(','),
      });
    }
    return PostUploadResult(
      postId: postId,
      uploadId: uploadId,
      location: json['location']?.toString(),
    );
  }

  final int? postId;
  final int? uploadId;
  final String? location;
}

/// Uploads a local image or video using an authenticated [dio] API client.
Future<PostUploadResult> uploadPost(
  Dio dio,
  PostUploadRequest request, {
  CancelToken? cancelToken,
  ProgressCallback? onSendProgress,
  int maxBytes = defaultMaxUploadBytes,
}) async {
  final PostUploadIssue? validationError = request.validate(maxBytes: maxBytes);
  if (validationError != null) {
    throw ArgumentError(validationError.error.name, 'upload');
  }
  final FormData formData = await request.toFormData();
  final Response<dynamic> response = await dio.post<dynamic>(
    '/uploads.json',
    data: formData,
    cancelToken: cancelToken,
    onSendProgress: onSendProgress,
  );
  return PostUploadResult.fromJson(response.data);
}
