import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/task/task.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

final Logger _logger = Logger('PostUpload');

/// Page for uploading a local image or video to `POST /uploads.json`
/// (issues #12, #68, #76).
class PostUploadPage extends StatefulWidget {
  const PostUploadPage({super.key, this.initialDraft});

  final PostUploadDraft? initialDraft;

  @override
  State<PostUploadPage> createState() => _PostUploadPageState();
}

class _PostUploadPageState extends State<PostUploadPage> {
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _sourcesController = TextEditingController();
  final TextEditingController _parentController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String? _filePath;
  String _rating = 'q';
  bool _asPending = false;
  bool _uploading = false;
  bool _processing = false;
  String? _tagNotice;
  String? _draftNotice;
  String? _activeDraftId;
  int _draftCount = 0;
  UploadQuotaStatus? _quota;
  bool _quotaLoaded = false;
  double? _progress;
  String? _error;
  CancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    final PostUploadDraft? draft = widget.initialDraft;
    if (draft != null) {
      _applyDraft(draft);
    }
    _refreshDraftCount();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshQuota());
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    _tagsController.dispose();
    _sourcesController.dispose();
    _parentController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _applyDraft(PostUploadDraft draft) {
    _activeDraftId = draft.id;
    _filePath = draft.filePath.trim().isEmpty ? null : draft.filePath;
    _rating = allowedUploadRatings.contains(draft.rating) ? draft.rating : 'q';
    _asPending = draft.asPending;
    _tagsController.text = draft.tagString;
    _sourcesController.text = draft.sources.join('\n');
    _parentController.text = draft.parentId?.toString() ?? '';
    _descriptionController.text = draft.description;
    _error = null;
    _processing = false;
    _draftNotice = null;
  }

  Future<void> _refreshDraftCount() async {
    final List<PostUploadDraft> drafts = await UploadDraftStore.list();
    if (!mounted) return;
    setState(() => _draftCount = drafts.length);
  }

  /// Fetches the upload quota once per page; [force] asks again because
  /// the submit gate just read an exhausted quota that may be stale.
  Future<void> _refreshQuota({bool force = false}) async {
    if ((_quotaLoaded && !force) || !mounted) return;
    final Client client = context.read<Client>();
    final String? username = client.identity.username;
    if (username == null) return;
    _quotaLoaded = true;
    final UploadQuotaStatus? status = await fetchUploadQuotaStatus(
      client.dio,
      username: username,
    );
    if (!mounted) return;
    setState(() => _quota = status);
  }

  PostUploadRequest _buildRequest({required String tagString}) {
    final String rawParent = _parentController.text.trim();
    final int? parentId = rawParent.isEmpty ? null : int.tryParse(rawParent);
    return PostUploadRequest(
      filePath: _filePath ?? '',
      tagString: tagString,
      rating: _rating,
      sources: _sourcesController.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      description: _descriptionController.text,
      parentId: parentId,
      asPending: _asPending,
    );
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: allowedUploadExtensions.toList(),
    );
    final String? path = result?.files.single.path;
    if (path == null || !mounted) return;
    setState(() {
      _filePath = path;
      _processing = false;
      _error = null;
    });
  }

  Future<void> _openDrafts() async {
    final PostUploadDraft? selected = await Navigator.of(context)
        .push<PostUploadDraft>(
          MaterialPageRoute(builder: (context) => const UploadDraftsPage()),
        );
    await _refreshDraftCount();
    if (selected == null || !mounted) return;
    setState(() => _applyDraft(selected));
  }

  Future<void> _openPendingPosts() async {
    final Client client = context.read<Client>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PostsPage(
          params: PostParams(
            tags: pendingUploadsQuery(client.identity.username!),
          ),
        ),
      ),
    );
    // Approving or replacing uploads there changes the quota: read it again.
    if (!mounted) return;
    _quotaLoaded = false;
    await _refreshQuota();
  }

  Future<void> _saveDraft(
    AppLocalizations l10n, {
    UploadDraftReason reason = UploadDraftReason.manual,
    String? customNotice,
  }) async {
    final String cleanedTags = _applyTagSanitization(l10n);
    final PostUploadRequest request = _buildRequest(tagString: cleanedTags);
    final PostUploadDraft saved = await UploadDraftStore.save(
      request,
      existingId: _activeDraftId,
      reason: reason,
    );
    if (!mounted) return;
    _activeDraftId = saved.id;
    await _refreshDraftCount();
    if (!mounted) return;
    setState(() {
      _draftNotice = customNotice ?? l10n.uploadDraftSavedNotice;
    });
  }

  String _issueText(AppLocalizations l10n, PostUploadIssue issue) {
    switch (issue.error) {
      case PostUploadError.noFile:
        return l10n.uploadErrorNoFile;
      case PostUploadError.fileMissing:
        return l10n.uploadErrorFileMissing;
      case PostUploadError.fileEmpty:
        return l10n.uploadErrorFileEmpty;
      case PostUploadError.fileTooLarge:
        return l10n.uploadErrorFileTooLarge;
      case PostUploadError.badExtension:
        return l10n.uploadErrorBadExtension(issue.detail ?? '');
      case PostUploadError.noTags:
        return l10n.uploadErrorNoTags;
      case PostUploadError.badRating:
        return l10n.uploadErrorBadRating(issue.detail ?? '');
      case PostUploadError.badParentId:
        return l10n.uploadErrorBadParentId;
    }
  }

  /// The low tag count warning is worded from the whole result: the count
  /// of tags sent is what the reader needs, not the warning's own detail.
  String _warningText(
    AppLocalizations l10n,
    PostUploadPrecheckResult precheck,
    PostUploadCheckItem item,
  ) {
    switch (item.warning!) {
      case PostUploadWarning.lowTagCount:
        return l10n.uploadWarningLowTags(
          precheck.tagCount,
          recommendedMinUploadTags,
        );
      case PostUploadWarning.missingSource:
        return l10n.uploadWarningMissingSource;
      case PostUploadWarning.dnpTag:
        return l10n.uploadWarningDnpTag(item.detail ?? '');
    }
  }

  /// A file vanishing between validation and sending makes uploadPost
  /// re-validate and throw; map that back to the localized text.
  String _argumentErrorText(AppLocalizations l10n, ArgumentError e) {
    for (final code in PostUploadError.values) {
      if (e.message == code.name) {
        return _issueText(l10n, (error: code, detail: null));
      }
    }
    return e.toString();
  }

  /// Cleans the tag field and reports what was dropped; returns the text
  /// the upload will carry.
  String _applyTagSanitization(AppLocalizations l10n) {
    final ({String cleaned, List<String> removed}) result = sanitizeUploadTags(
      _tagsController.text,
    );
    if (result.cleaned != _tagsController.text.trim()) {
      _tagsController.text = result.cleaned;
      _tagsController.selection = TextSelection.collapsed(
        offset: _tagsController.text.length,
      );
    }
    if (mounted) {
      setState(() {
        _tagNotice = result.removed.isEmpty
            ? null
            : l10n.uploadTagsSanitized(result.removed.join(', '));
      });
    }
    return result.cleaned;
  }

  Future<void> _showPrecheckPreview(
    Client client,
    AppLocalizations l10n,
    PostUploadRequest request,
    PostUploadPrecheckResult precheck,
  ) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.uploadSimulateTitle,
                    style: Theme.of(sheetContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.uploadSimulateSubtitle,
                    style: Theme.of(sheetContext).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final PostUploadCheckItem item in precheck.items) ...[
                    ColoredCard(
                      icon: item.severity == PostUploadCheckSeverity.blocker
                          ? Icons.error_outline
                          : Icons.warning_amber_outlined,
                      color: item.severity == PostUploadCheckSeverity.blocker
                          ? scheme.error
                          : scheme.tertiary,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          item.severity == PostUploadCheckSeverity.blocker
                              ? _issueText(l10n, (
                                  error: item.error!,
                                  detail: item.detail,
                                ))
                              : _warningText(l10n, precheck, item),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (precheck.items.isEmpty) ...[
                    ColoredCard(
                      icon: Icons.check_circle_outline,
                      color: scheme.primary,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(l10n.uploadPrecheckPassed),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const Divider(),
                  _PreviewRow(
                    label: l10n.uploadSelectFile,
                    value: request.filePath.trim().isEmpty
                        ? l10n.uploadErrorNoFile
                        : p.basename(request.filePath),
                  ),
                  _PreviewRow(
                    label: l10n.uploadTagsLabel,
                    value: request.tagString.trim().isEmpty
                        ? '-'
                        : '${precheck.tagCount} · ${request.tagString}',
                  ),
                  _PreviewRow(
                    label: l10n.uploadSourcesLabel,
                    value: request.sources.isEmpty
                        ? '-'
                        : request.sources.join('\n'),
                  ),
                  _PreviewRow(
                    label: l10n.uploadAsPending,
                    value: request.asPending ? l10n.enabled : l10n.disabled,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _saveDraft(
                            l10n,
                            reason: precheck.hasBlockers
                                ? UploadDraftReason.precheck
                                : UploadDraftReason.manual,
                          );
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: Text(l10n.uploadSaveDraftAction),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(sheetContext).pop(),
                        child: Text(l10n.uploadBackToEditAction),
                      ),
                      FilledButton.icon(
                        onPressed: precheck.hasBlockers
                            ? null
                            : () {
                                Navigator.of(sheetContext).pop();
                                _confirmSubmit(client, l10n, request);
                              },
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: Text(l10n.uploadSubmitAction),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit(Client client, AppLocalizations l10n) async {
    final String cleanedTags = _applyTagSanitization(l10n);
    final String rawParent = _parentController.text.trim();
    final int? parentId = rawParent.isEmpty ? null : int.tryParse(rawParent);
    if (rawParent.isNotEmpty && (parentId == null || parentId <= 0)) {
      setState(() => _error = l10n.uploadErrorBadParentId);
      return;
    }

    final PostUploadRequest request = _buildRequest(tagString: cleanedTags);
    final PostUploadPrecheckResult precheck = request.precheck();
    if (precheck.hasBlockers) {
      setState(
        () => _error = _issueText(l10n, (
          error: precheck.blockers.first.error!,
          detail: precheck.blockers.first.detail,
        )),
      );
      await _showPrecheckPreview(client, l10n, request, precheck);
      return;
    }

    await _confirmSubmit(client, l10n, request);
  }

  /// The one gate both submit buttons share. An exhausted quota is read
  /// again first (the page's copy may be stale); if it still is, the
  /// upload becomes a draft instead of a request the server would reject.
  Future<void> _confirmSubmit(
    Client client,
    AppLocalizations l10n,
    PostUploadRequest request,
  ) async {
    if (_quota?.isExhausted == true) {
      await _refreshQuota(force: true);
      if (!mounted) return;
    }
    if (_quota?.isExhausted == true) {
      await _saveDraft(
        l10n,
        reason: UploadDraftReason.quota,
        customNotice: l10n.uploadQuotaAutoDraftNotice,
      );
      return;
    }
    await _executeUpload(client, l10n, request);
  }

  Future<void> _executeUpload(
    Client client,
    AppLocalizations l10n,
    PostUploadRequest request,
  ) async {
    // Snapshotted: the draft this upload replaces, not whatever the field
    // holds by the time the server answers.
    final String? draftId = _activeDraftId;
    final token = CancelToken();
    setState(() {
      _uploading = true;
      _processing = false;
      _progress = 0;
      _error = null;
      _cancelToken = token;
    });

    try {
      final result = await uploadPost(
        client.dio,
        request,
        cancelToken: token,
        onSendProgress: (sent, total) {
          if (!mounted) return;
          setState(() {
            _progress = total > 0 ? (sent / total).clamp(0.0, 1.0) : null;
          });
        },
      );
      if (draftId != null) {
        // Best effort: a draft that fails to delete must not keep the
        // user from reaching the new post.
        try {
          await UploadDraftStore.remove(draftId);
          _activeDraftId = null;
        } on Object catch (e, s) {
          _logger.warn('Failed to remove uploaded draft', null, e, s);
        }
        await _refreshDraftCount();
      }
      if (!mounted) return;
      final int? postId = result.postId;
      if (postId != null) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => PostLoadingPage(postId)),
        );
      } else {
        // Videos and large files are processed asynchronously: the
        // server answers with an upload id instead of a post. Closing
        // silently would read as if nothing happened while the upload
        // keeps processing, so stay and say what became of it.
        setState(() => _processing = true);
      }
    } on DioException catch (e) {
      if (!mounted) return;
      if (isUploadLimitError(e)) {
        await _saveDraft(
          l10n,
          reason: UploadDraftReason.quota,
          customNotice: l10n.uploadQuotaAutoDraftNotice,
        );
        if (!mounted) return;
      }
      setState(() {
        _error = CancelToken.isCancel(e)
            ? l10n.uploadCanceled
            // The server's own rejection — a duplicate, a missing
            // tag — rides the response body, not the status line.
            : (LoggingDioInterceptor.describeReason(e.response?.data) ??
                  e.message ??
                  e.toString());
      });
    } on Object catch (e, s) {
      // Not a transport failure (those are DioExceptions above): a file
      // that vanished, a request that failed to build, a decoder that
      // choked on the answer. The page shows the text; the log keeps the
      // trace.
      _logger.warn(
        'Post upload failed',
        {'ext': p.extension(request.filePath), 'rating': request.rating},
        e,
        s,
      );
      if (!mounted) return;
      setState(
        () => _error = e is ArgumentError
            ? _argumentErrorText(l10n, e)
            : e.toString(),
      );
    } finally {
      if (mounted) {
        setState(() {
          _uploading = false;
          _progress = null;
          _cancelToken = null;
        });
      }
    }
  }

  Widget _buildQuotaBanner(BuildContext context, AppLocalizations l10n) {
    final UploadQuotaStatus? quota = _quota;
    if (quota == null) return const SizedBox.shrink();
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool exhausted = quota.isExhausted;
    // The server reports slots left, not pending posts: the limit itself
    // is not known, so the banner names the slots.
    final String text = quota.canUploadFree
        ? l10n.uploadQuotaUnlimited
        : '${l10n.userUploadSlots}: ${quota.remaining ?? 0}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ColoredCard(
        icon: exhausted ? Icons.block_outlined : Icons.verified_user_outlined,
        color: exhausted ? scheme.error : scheme.primary,
        trailing: TextButton(
          onPressed: _openPendingPosts,
          child: Text(l10n.uploadPendingViewAction),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool loggedIn = client.identity.username != null;

    if (!loggedIn) {
      return Scaffold(
        appBar: DefaultAppBar(title: Text(l10n.uploadPageTitle)),
        body: IconMessage(
          icon: const Icon(Icons.lock_outline),
          title: Text(l10n.uploadSignInRequired),
        ),
      );
    }

    final File? selectedFile = _filePath != null ? File(_filePath!) : null;
    final bool fileExists = selectedFile?.existsSync() ?? false;
    final PostUploadRequest previewRequest = _buildRequest(
      tagString: _tagsController.text,
    );
    // The live preview runs on every keystroke: a file check would hit the
    // disk each time, and the inline card only lists guidelines anyway.
    final PostUploadPrecheckResult precheck = previewRequest.precheck(
      checkFile: false,
    );
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: DefaultAppBar(
        title: Text(l10n.uploadPageTitle),
        actions: [
          IconButton(
            tooltip: l10n.uploadPendingShortcutTitle,
            icon: const Icon(Icons.pending_actions_outlined),
            onPressed: _openPendingPosts,
          ),
          IconButton(
            tooltip: l10n.uploadDraftsTitle,
            icon: Badge(
              isLabelVisible: _draftCount > 0,
              label: Text('$_draftCount'),
              child: const Icon(Icons.inventory_2_outlined),
            ),
            onPressed: _uploading ? null : _openDrafts,
          ),
        ],
      ),
      body: LimitedWidthLayout(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildQuotaBanner(context, l10n),
            if (_draftNotice != null) ...[
              ColoredCard(
                icon: Icons.inventory_2_outlined,
                color: scheme.secondary,
                trailing: TextButton(
                  onPressed: _uploading ? null : _openDrafts,
                  child: Text(l10n.uploadDraftsTitle),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    _draftNotice!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null) ...[
              Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.upload_file),
              title: Text(
                selectedFile == null
                    ? l10n.uploadSelectFile
                    : p.basename(selectedFile.path),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: fileExists
                  ? Text(formatTransferBytes(selectedFile!.lengthSync()))
                  : null,
              trailing: selectedFile != null
                  ? IconButton(
                      tooltip: l10n.uploadClearFile,
                      icon: const Icon(Icons.close),
                      onPressed: _uploading
                          ? null
                          : () => setState(() => _filePath = null),
                    )
                  : null,
              onTap: _uploading ? null : _pickFile,
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 's', label: Text(l10n.uploadRatingSafe)),
                ButtonSegment(
                  value: 'q',
                  label: Text(l10n.uploadRatingQuestionable),
                ),
                ButtonSegment(
                  value: 'e',
                  label: Text(l10n.uploadRatingExplicit),
                ),
              ],
              selected: {_rating},
              onSelectionChanged: _uploading
                  ? null
                  : (values) => setState(() => _rating = values.first),
            ),
            const SizedBox(height: 12),
            // Suggestions are plain tags only: a search metatag has no
            // place in an upload and is stripped on submit.
            TagInput(
              controller: _tagsController,
              autofocus: false,
              maxLines: 4,
              readOnly: _uploading,
              decoration: InputDecoration(
                labelText: l10n.uploadTagsLabel,
                border: const OutlineInputBorder(),
              ),
              submit: (_) => _applyTagSanitization(l10n),
            ),
            if (_tagNotice != null) ...[
              const SizedBox(height: 6),
              ColoredCard(
                icon: Icons.info_outline,
                color: scheme.secondary,
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _tagNotice = null),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    _tagNotice!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _sourcesController,
              enabled: !_uploading,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.uploadSourcesLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _parentController,
              enabled: !_uploading,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.uploadParentIdLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              enabled: !_uploading,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.uploadDescriptionLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            // The server forces every other account's uploads to pending, so
            // the choice only exists for upload-free users (e621 does the same).
            if (_quota?.canUploadFree == true)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.uploadAsPending),
                value: _asPending,
                onChanged: _uploading
                    ? null
                    : (value) => setState(() => _asPending = value),
              ),
            // Without a file the card would only say "no source": noise
            // for a page that has not been filled in yet.
            if (_filePath != null && precheck.hasWarnings) ...[
              ColoredCard(
                icon: Icons.warning_amber_outlined,
                color: scheme.tertiary,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    precheck.warnings
                        .map((item) => _warningText(l10n, precheck, item))
                        .join('\n'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (_processing) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.uploadProcessing)),
                    ],
                  ),
                ),
              ),
            ] else if (_uploading) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _cancelToken?.cancel(),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.uploadCancelAction),
              ),
            ] else ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _saveDraft(l10n),
                      icon: const Icon(Icons.save_outlined),
                      label: Text(l10n.uploadSaveDraftAction),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final String cleaned = _applyTagSanitization(l10n);
                        final PostUploadRequest req = _buildRequest(
                          tagString: cleaned,
                        );
                        _showPrecheckPreview(client, l10n, req, req.precheck());
                      },
                      icon: const Icon(Icons.preview_outlined),
                      label: Text(l10n.uploadSimulateAction),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _submit(client, l10n),
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(l10n.uploadSubmitAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
