import 'dart:io';

import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

/// The search listing [username]'s own still-pending uploads.
String pendingUploadsQuery(String username) => 'user:$username status:pending';

/// Standalone page listing locally saved upload drafts (#76), with a quick
/// entry to check the reader's own pending uploads.
class UploadDraftsPage extends StatefulWidget {
  const UploadDraftsPage({super.key});

  @override
  State<UploadDraftsPage> createState() => _UploadDraftsPageState();
}

class _UploadDraftsPageState extends State<UploadDraftsPage> {
  late Future<List<PostUploadDraft>> _draftsFuture;

  @override
  void initState() {
    super.initState();
    _draftsFuture = UploadDraftStore.list();
  }

  void _reload() {
    setState(() {
      _draftsFuture = UploadDraftStore.list();
    });
  }

  Future<void> _deleteDraft(PostUploadDraft draft) async {
    await UploadDraftStore.remove(draft.id);
    if (!mounted) return;
    _reload();
  }

  void _openPendingPosts() {
    final String? username = context.read<Client>().identity.username;
    if (username == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            PostsPage(params: PostParams(tags: pendingUploadsQuery(username))),
      ),
    );
  }

  String _reasonLabel(AppLocalizations l10n, UploadDraftReason reason) {
    switch (reason) {
      case UploadDraftReason.manual:
        return l10n.uploadDraftReasonManual;
      case UploadDraftReason.precheck:
        return l10n.uploadDraftReasonPrecheck;
      case UploadDraftReason.quota:
        return l10n.uploadDraftReasonQuota;
    }
  }

  Widget _buildThumbnail(BuildContext context, PostUploadDraft draft) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final String path = draft.filePath.trim();
    if (path.isEmpty) {
      return Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.insert_drive_file_outlined, color: scheme.outline),
      );
    }
    final File file = File(path);
    final bool exists = file.existsSync();
    if (!exists) {
      return Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          color: scheme.errorContainer.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(Icons.broken_image_outlined, color: scheme.error),
      );
    }
    final String ext = p.extension(path).replaceFirst('.', '').toLowerCase();
    if (previewableUploadImageExtensions.contains(ext)) {
      // Decoded at thumbnail size: a full-size decode per row would cost
      // more memory than the list is worth.
      final int cacheSize = (68 * MediaQuery.devicePixelRatioOf(context))
          .round();
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          file,
          width: 68,
          height: 68,
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          errorBuilder: (_, _, _) => Container(
            width: 68,
            height: 68,
            color: scheme.surfaceContainerHighest,
            child: Icon(Icons.broken_image_outlined, color: scheme.error),
          ),
        ),
      );
    }
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.movie_outlined, color: scheme.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.uploadDraftsTitle)),
      body: LimitedWidthLayout(
        child: FutureBuilder<List<PostUploadDraft>>(
          future: _draftsFuture,
          builder: (context, snapshot) {
            final List<PostUploadDraft> drafts = snapshot.data ?? const [];
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: Icon(
                      Icons.pending_actions_outlined,
                      color: scheme.primary,
                    ),
                    title: Text(l10n.uploadPendingShortcutTitle),
                    subtitle: Text(l10n.uploadPendingShortcutSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _openPendingPosts,
                  ),
                ),
                const SizedBox(height: 16),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (drafts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: IconMessage(
                      icon: const Icon(Icons.inventory_2_outlined),
                      title: Text(l10n.uploadDraftsEmpty),
                    ),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 4),
                    child: Text(
                      l10n.uploadDraftsCount(
                        drafts.length,
                        UploadDraftStore.maxDrafts,
                      ),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final PostUploadDraft draft in drafts) ...[
                    Builder(
                      builder: (context) {
                        final PostUploadPrecheckResult precheck = draft
                            .toRequest()
                            .precheck();
                        final String fileName = draft.filePath.trim().isEmpty
                            ? l10n.uploadErrorNoFile
                            : p.basename(draft.filePath);
                        final bool hasFileIssue = precheck.blockers.any(
                          (e) =>
                              e.error == PostUploadError.noFile ||
                              e.error == PostUploadError.fileMissing,
                        );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.of(context).pop(draft),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildThumbnail(context, draft),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              fileName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleSmall,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              localizedDateTime(
                                                context,
                                                draft.updatedAt,
                                              ),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
                                            ),
                                            const SizedBox(height: 6),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                _SmallBadge(
                                                  label: draft.rating
                                                      .toUpperCase(),
                                                  color:
                                                      scheme.primaryContainer,
                                                  textColor:
                                                      scheme.onPrimaryContainer,
                                                ),
                                                _SmallBadge(
                                                  label: _reasonLabel(
                                                    l10n,
                                                    draft.reason,
                                                  ),
                                                  color:
                                                      scheme.secondaryContainer,
                                                  textColor: scheme
                                                      .onSecondaryContainer,
                                                ),
                                                if (hasFileIssue)
                                                  _SmallBadge(
                                                    label: l10n
                                                        .uploadErrorFileMissing,
                                                    color:
                                                        scheme.errorContainer,
                                                    textColor:
                                                        scheme.onErrorContainer,
                                                  ),
                                                if (precheck.hasWarnings)
                                                  _SmallBadge(
                                                    label: l10n
                                                        .uploadPrecheckWarningCount(
                                                          precheck
                                                              .warnings
                                                              .length,
                                                        ),
                                                    color: scheme
                                                        .tertiaryContainer,
                                                    textColor: scheme
                                                        .onTertiaryContainer,
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => _deleteDraft(draft),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 18,
                                        ),
                                        label: Text(l10n.menuDelete),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton.tonalIcon(
                                        onPressed: () =>
                                            Navigator.of(context).pop(draft),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 18,
                                        ),
                                        label: Text(l10n.menuEdit),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: textColor),
      ),
    );
  }
}
