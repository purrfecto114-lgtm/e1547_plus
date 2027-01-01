import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('PostNote');

/// Displays a small note indicator badge on post tiles that carry a local note.
class PostNoteBadge extends StatelessWidget {
  const PostNoteBadge({super.key, required this.postId});

  final int postId;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings?>();
    if (settings == null) return const SizedBox.shrink();
    final store = PostNoteStore.forPreferences(settings.preferences);
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final note = store.noteFor(postId);
        if (note == null || note.isEmpty) return const SizedBox.shrink();
        return Tooltip(
          message: note,
          child: const ColoredBox(
            color: Colors.black45,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Icon(
                Icons.sticky_note_2,
                color: Colors.tealAccent,
                size: 18,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Shows a dialog to create, edit, or delete the local note for [postId].
Future<void> showPostNoteDialog(BuildContext context, int postId) async {
  final settings = context.read<Settings?>();
  if (settings == null) return;
  final store = PostNoteStore.forPreferences(settings.preferences);
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.maybeOf(context);

  final result = await showDialog<String?>(
    context: context,
    builder: (dialogContext) => _PostNoteDialog(
      initialText: store.noteFor(postId) ?? '',
      hasExisting: store.hasNote(postId),
    ),
  );
  if (result == null) return;
  final bool hadExisting = store.hasNote(postId);
  // The store applies the note in memory before it saves; the snackbars
  // below report that in-memory change, so only the persisted copy is lost
  // when the save fails, and it reverts on the next start.
  try {
    await store.setNote(postId, result);
  } on Object catch (e, s) {
    _logger.warn('Post note failed to persist', {'post_id': postId}, e, s);
  }
  // An empty result clears the note; only claim a save when something was
  // actually written, and say "deleted" when an existing note was removed.
  if (result.trim().isEmpty) {
    if (!hadExisting) return;
    messenger?.showSnackBar(
      SnackBar(
        duration: shortSnackBarDuration,
        content: Text(l10n.postNoteDeleted),
      ),
    );
    return;
  }
  messenger?.showSnackBar(
    SnackBar(
      duration: shortSnackBarDuration,
      content: Text(l10n.postNoteSaved),
    ),
  );
}

class _PostNoteDialog extends StatefulWidget {
  const _PostNoteDialog({required this.initialText, required this.hasExisting});

  final String initialText;
  final bool hasExisting;

  @override
  State<_PostNoteDialog> createState() => _PostNoteDialogState();
}

class _PostNoteDialogState extends State<_PostNoteDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.postNoteTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        minLines: 2,
        decoration: InputDecoration(
          hintText: l10n.postNoteHint,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        if (widget.hasExisting)
          TextButton(
            onPressed: () => Navigator.of(context).pop(''),
            child: Text(l10n.postNoteDelete),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.postNoteSave),
        ),
      ],
    );
  }
}

/// Displays the post's local note card on the post detail page.
class PostNoteDisplay extends StatelessWidget {
  const PostNoteDisplay({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings?>();
    if (settings == null) return const SizedBox.shrink();
    final store = PostNoteStore.forPreferences(settings.preferences);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final note = store.noteFor(post.id);
        if (note == null || note.isEmpty) return const SizedBox.shrink();
        return Column(
          children: [
            Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Icons.sticky_note_2_outlined),
                title: Text(l10n.postNoteTitle),
                subtitle: Text(note),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => showPostNoteDialog(context, post.id),
                ),
                onTap: () => showPostNoteDialog(context, post.id),
              ),
            ),
            const Divider(),
          ],
        );
      },
    );
  }
}
