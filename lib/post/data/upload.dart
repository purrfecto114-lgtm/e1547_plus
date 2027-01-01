import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/tag/tag.dart';
import 'package:path/path.dart' as p;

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

/// Valid post rating codes accepted by `POST /uploads.json`.
const Set<String> allowedUploadRatings = {'s', 'q', 'e'};

/// Default client-side upload size ceiling (100 MiB).
const int defaultMaxUploadBytes = 100 * 1024 * 1024;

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
