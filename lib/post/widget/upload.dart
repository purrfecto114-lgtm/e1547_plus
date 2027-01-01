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

/// MVP page for uploading a local image or video to `POST /uploads.json`
/// (issue #12).
class PostUploadPage extends StatefulWidget {
  const PostUploadPage({super.key});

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
  double? _progress;
  String? _error;
  CancelToken? _cancelToken;

  @override
  void dispose() {
    _cancelToken?.cancel();
    _tagsController.dispose();
    _sourcesController.dispose();
    _parentController.dispose();
    _descriptionController.dispose();
    super.dispose();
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

  Future<void> _submit(Client client, AppLocalizations l10n) async {
    final String cleanedTags = _applyTagSanitization(l10n);
    final String rawParent = _parentController.text.trim();
    final int? parentId = rawParent.isEmpty ? null : int.tryParse(rawParent);
    if (rawParent.isNotEmpty && (parentId == null || parentId <= 0)) {
      setState(() => _error = l10n.uploadErrorBadParentId);
      return;
    }

    final request = PostUploadRequest(
      filePath: _filePath ?? '',
      tagString: cleanedTags,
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

    final PostUploadIssue? validationError = request.validate();
    if (validationError != null) {
      setState(() => _error = _issueText(l10n, validationError));
      return;
    }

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

    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.uploadPageTitle)),
      body: LimitedWidthLayout(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null) ...[
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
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
                color: Theme.of(context).colorScheme.secondary,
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.uploadAsPending),
              value: _asPending,
              onChanged: _uploading
                  ? null
                  : (value) => setState(() => _asPending = value),
            ),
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
