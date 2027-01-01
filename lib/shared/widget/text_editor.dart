import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

final Logger _logger = Logger('TextEditor');

typedef TextEditorSubmit = FutureOr<String?> Function(String value);
typedef TextEditorBuilder =
    Widget Function(BuildContext context, TextEditingController controller);

/// Asks the user to confirm discarding unsaved editor changes.
///
/// Returns whether the changes may be discarded. Every other exit from
/// the dialog, like declining or dismissing it, keeps the editor open.
Future<bool> confirmDiscardText(BuildContext context) => showDialog<bool>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(AppLocalizations.of(context).editorDiscardTitle),
    content: Text(AppLocalizations.of(context).editorDiscardBody),
    actions: [
      TextButton(
        onPressed: () => popDialog(context, false),
        child: Text(AppLocalizations.of(context).editorContinueEditing),
      ),
      TextButton(
        onPressed: () => popDialog(context, true),
        child: Text(AppLocalizations.of(context).editorDiscardConfirm),
      ),
    ],
  ),
).then((value) => value ?? false);

class TextEditor extends StatelessWidget {
  const TextEditor({
    super.key,
    this.content,
    required this.onSubmitted,
    this.onClosed,
    this.title,
    this.actions,
    this.preview,
    this.toolbar,
    this.draftKey,
  });

  final String? content;
  final TextEditorSubmit onSubmitted;
  final VoidCallback? onClosed;

  final Widget? title;
  final List<Widget>? actions;
  final TextEditorBuilder? preview;
  final TextEditorBuilder? toolbar;

  /// Groups the drafts kept for this editor (for example `post_123`);
  /// null disables the draft list.
  final String? draftKey;

  static const String _contentKey = 'content';

  @override
  Widget build(BuildContext context) {
    return MultiTextEditor(
      content: [TextEditorContent(key: _contentKey, value: content)],
      onSubmitted: (values) => onSubmitted.call(values.first.value!),
      onClosed: onClosed,
      title: title,
      actions: actions,
      draftKey: draftKey,
      preview: preview != null
          ? (context, controllers) =>
                preview!.call(context, controllers[_contentKey]!)
          : null,
      toolbar: toolbar != null
          ? (context, controllers) =>
                toolbar!.call(context, controllers[_contentKey]!)
          : null,
    );
  }
}

class TextEditorContent {
  const TextEditorContent({required this.key, this.title, this.value});

  final String key;
  final String? title;
  final String? value;
}

typedef MultiTextEditorSubmit =
    FutureOr<String?> Function(List<TextEditorContent> values);
typedef MultiTextEditorBuilder =
    Widget Function(
      BuildContext context,
      Map<String, TextEditingController> controllers,
    );

/// An editor page for one or more texts.
///
/// The editors keep their texts in page-local controllers, which closing
/// the page drops. Changes that no successful submit carried home are
/// confirmed first, through the close button or the system back button.
class MultiTextEditor extends StatefulWidget {
  const MultiTextEditor({
    super.key,
    required this.content,
    required this.onSubmitted,
    this.onClosed,
    this.title,
    this.actions,
    this.preview,
    this.toolbar,
    this.draftKey,
  });

  final List<TextEditorContent> content;
  final MultiTextEditorSubmit onSubmitted;
  final VoidCallback? onClosed;

  final Widget? title;
  final List<Widget>? actions;
  final MultiTextEditorBuilder? preview;
  final MultiTextEditorBuilder? toolbar;

  /// Groups the drafts kept for this editor (for example `post_123`);
  /// null disables the draft list. Only the first text field is drafted.
  final String? draftKey;

  @override
  State<MultiTextEditor> createState() => _MultiTextEditorState();
}

class _MultiTextEditorState extends State<MultiTextEditor> {
  late Map<TextEditorContent, TextEditingController> textControllers = {
    for (final content in widget.content)
      content: TextEditingController(text: content.value),
  };
  Map<String, TextEditingController> get textControllerMap {
    return {
      for (final content in textControllers.keys)
        content.key: textControllers[content]!,
    };
  }

  /// The texts the editors started out with, by content key.
  ///
  /// Closing an editor drops whatever it holds, so texts that no longer
  /// equal these are confirmed before they are lost.
  late final Map<String, String> _initialTexts = {
    for (final content in widget.content) content.key: content.value ?? '',
  };

  late LoadingDialogActionController actionController =
      LoadingDialogActionController();

  /// Whether any editor holds text that closing would lose.
  bool get _isDirty {
    for (final content in textControllers.keys) {
      if (textControllers[content]!.text != _initialTexts[content.key]) {
        return true;
      }
    }
    return false;
  }

  /// Treats the current texts as saved.
  ///
  /// A successful submit carried them home, so closing afterwards needs
  /// no confirmation.
  void _markClean() {
    for (final content in textControllers.keys) {
      _initialTexts[content.key] = textControllers[content]!.text;
    }
  }

  /// Whether a discard confirmation is already on screen.
  ///
  /// The close button and the back gesture both route through [close];
  /// without the guard a rapid double-tap stacks two dialogs, and
  /// confirming the top one pops the other dialog instead of the editor,
  /// which looks like the discard did nothing.
  bool _confirmingDiscard = false;

  /// Closes the editor, confirming first when edits would be lost.
  ///
  /// The close button and the system back button both route through here.
  /// A clean editor closes right away.
  Future<void> close() async {
    if (_confirmingDiscard) return;
    if (_isDirty) {
      _confirmingDiscard = true;
      try {
        if (!await confirmDiscardText(context)) {
          return;
        }
      } finally {
        _confirmingDiscard = false;
      }
    }
    if (!mounted) {
      return;
    }
    // The pop goes straight to the navigator instead of through maybePop:
    // the pop scope blocks maybePop while edits look pending, and a
    // successful submit clears that state without a rebuild, which would
    // leave a maybePop spinning in the scope's handler.
    Navigator.of(context).pop();
  }

  Future<void> submit() async {
    String? error = await widget.onSubmitted([
      for (final content in textControllers.keys)
        TextEditorContent(
          key: content.key,
          title: content.title,
          value: textControllers[content]!.text.trim(),
        ),
    ]);
    if (error != null) {
      throw ActionControllerException(message: error);
    }
  }

  @override
  void dispose() {
    // The editors own one controller per content block; without this
    // override every opened editor page leaked them all, together with
    // the submit action controller.
    for (final TextEditingController controller in textControllers.values) {
      controller.dispose();
    }
    actionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // The pop scope has to follow the editors' dirty state, which only
      // their controllers know about.
      listenable: Listenable.merge(textControllers.values.toList()),
      builder: (context, child) => PopScope(
        canPop: !_isDirty,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            close();
          }
        },
        child: child!,
      ),
      child: ListenableBuilder(
        listenable: actionController,
        builder: (context, child) {
          Widget scrollView(Widget child) {
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: defaultActionListPadding.add(
                    const EdgeInsets.all(8),
                  ),
                  sliver: SliverFillRemaining(
                    hasScrollBody: false,
                    child: child,
                  ),
                ),
              ],
            );
          }

          Widget editor() {
            return scrollView(
              Column(
                children: [
                  for (final content in textControllers.keys)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (content.title != null)
                          Text(
                            content.title!,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        TextField(
                          controller: textControllers[content],
                          keyboardType: TextInputType.multiline,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: AppLocalizations.of(
                              context,
                            ).editorTypeHere,
                          ),
                          maxLines: null,
                          enabled: !actionController.isLoading,
                          enableIMEPersonalizedLearning: !PrivateTextFields.of(
                            context,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          }

          Widget fab() {
            return Builder(
              builder: (context) => FloatingActionButton(
                backgroundColor: Theme.of(context).cardColor,
                onPressed: actionController.isLoading
                    ? null
                    : () async {
                        await actionController.showAndAction(context, submit);
                        if (widget.draftKey case final draftKey?) {
                          final first = textControllers.values.firstOrNull;
                          if (first != null && first.text.trim().isNotEmpty) {
                            // A failed submit keeps the text as a draft; a
                            // later successful submit retires it again.
                            unawaited(
                              actionController.isError
                                  ? TextEditorDraftStore.save(
                                      key: draftKey,
                                      text: first.text,
                                    )
                                  : TextEditorDraftStore.removeWhere(
                                      key: draftKey,
                                      text: first.text,
                                    ),
                            );
                          }
                        }
                        if (!actionController.isError) {
                          _markClean();
                          widget.onClosed?.call();
                        }
                      },
                child: Icon(
                  Icons.check,
                  color: Theme.of(context).iconTheme.color,
                ),
              ),
            );
          }

          Map<Widget, Widget>? tabs = {
            Tab(text: AppLocalizations.of(context).editorWrite): editor(),
            if (widget.preview case final preview?)
              Tab(text: AppLocalizations.of(context).editorPreview): scrollView(
                preview(context, textControllerMap),
              ),
          };

          return DefaultTabController(
            length: tabs.length,
            child: Builder(
              builder: (context) {
                TabController tabController = DefaultTabController.of(context);
                return ListenableBuilder(
                  listenable: tabController,
                  builder: (context, child) => Scaffold(
                    floatingActionButtonLocation: Handedness.of(
                      context,
                    ).floatingActionButtonLocation,
                    floatingActionButton: fab(),
                    bottomSheet: tabController.index == 0
                        ? widget.toolbar?.call(context, textControllerMap)
                        : null,
                    body: NestedScrollView(
                      headerSliverBuilder: (context, innerBoxIsScrolled) => [
                        SliverOverlapAbsorber(
                          handle:
                              NestedScrollView.sliverOverlapAbsorberHandleFor(
                                context,
                              ),
                          sliver: DefaultSliverAppBar(
                            pinned: true,
                            leading: ModalRoute.of(context)!.canPop
                                ? CloseButton(onPressed: close)
                                : null,
                            title: widget.title,
                            actions: [
                              if (widget.draftKey != null)
                                IconButton(
                                  icon: const Icon(Icons.history),
                                  tooltip: AppLocalizations.of(context)
                                      .editorDraftsTooltip(
                                        TextEditorDraftStore.maxDrafts,
                                      ),
                                  onPressed: () => _openDraftSheet(context),
                                ),
                              ...?widget.actions,
                            ],
                            bottom: tabs.length > 1
                                ? TabBar(
                                    tabs: tabs.keys.toList(),
                                    labelColor: Theme.of(
                                      context,
                                    ).iconTheme.color,
                                    indicatorColor: Theme.of(
                                      context,
                                    ).iconTheme.color,
                                  )
                                : null,
                          ),
                        ),
                      ],
                      body: TabBarView(children: tabs.values.toList()),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _openDraftSheet(BuildContext context) async {
    final draftKey = widget.draftKey;
    final firstController = textControllers.values.firstOrNull;
    if (draftKey == null || firstController == null) return;
    // One future per sheet rebuild: a fresh list() on every build would show
    // the empty state for a frame before the file is read.
    Future<List<TextEditorDraft>> drafts = TextEditorDraftStore.list();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) =>
            FutureBuilder<List<TextEditorDraft>>(
              future: drafts,
              builder: (sheetContext, snapshot) {
                final list = snapshot.data ?? const <TextEditorDraft>[];
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              AppLocalizations.of(
                                sheetContext,
                              ).editorDraftsTitle(
                                list.length,
                                TextEditorDraftStore.maxDrafts,
                              ),
                              style: Theme.of(
                                sheetContext,
                              ).textTheme.titleMedium,
                            ),
                            const Spacer(),
                            if (firstController.text.trim().isNotEmpty)
                              TextButton.icon(
                                onPressed: () async {
                                  await TextEditorDraftStore.save(
                                    key: draftKey,
                                    text: firstController.text,
                                  );
                                  drafts = TextEditorDraftStore.list();
                                  setSheetState(() {});
                                },
                                icon: const Icon(Icons.save_outlined, size: 18),
                                label: Text(
                                  AppLocalizations.of(
                                    sheetContext,
                                  ).editorDraftsSaveCurrent,
                                ),
                              ),
                          ],
                        ),
                        const Divider(),
                        if (snapshot.hasData && list.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                AppLocalizations.of(
                                  sheetContext,
                                ).editorDraftsEmpty,
                              ),
                            ),
                          )
                        else if (snapshot.hasData)
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: list.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final draft = list[index];
                                final preview = draft.text
                                    .replaceAll(RegExp(r'\s+'), ' ')
                                    .trim();
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    preview,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  subtitle: Text(
                                    localizedDateTime(
                                      sheetContext,
                                      draft.savedAt,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    tooltip: AppLocalizations.of(
                                      sheetContext,
                                    ).menuDelete,
                                    onPressed: () async {
                                      await TextEditorDraftStore.remove(
                                        draft.id,
                                      );
                                      drafts = TextEditorDraftStore.list();
                                      setSheetState(() {});
                                    },
                                  ),
                                  onTap: () async {
                                    // A draft replaces what is in the editor, so
                                    // text that is not saved anywhere asks first.
                                    if (firstController.text
                                            .trim()
                                            .isNotEmpty &&
                                        firstController.text != draft.text &&
                                        !await confirmDiscardText(
                                          sheetContext,
                                        )) {
                                      return;
                                    }
                                    firstController.text = draft.text;
                                    firstController.selection =
                                        TextSelection.collapsed(
                                          offset: draft.text.length,
                                        );
                                    if (sheetContext.mounted) {
                                      Navigator.of(sheetContext).pop();
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      ),
    );
  }
}

/// A single locally persisted editor draft (issue #74).
class TextEditorDraft {
  const TextEditorDraft({
    required this.id,
    required this.key,
    required this.text,
    required this.savedAtMs,
  });

  factory TextEditorDraft.fromJson(Map<String, dynamic> json) =>
      TextEditorDraft(
        id: json['id'] as String? ?? '${json['savedAtMs'] ?? 0}',
        key: json['key'] as String? ?? 'default',
        text: json['text'] as String? ?? '',
        savedAtMs: (json['savedAtMs'] as num?)?.toInt() ?? 0,
      );

  final String id;
  final String key;
  final String text;
  final int savedAtMs;

  DateTime get savedAt => DateTime.fromMillisecondsSinceEpoch(savedAtMs);

  Map<String, dynamic> toJson() => {
    'id': id,
    'key': key,
    'text': text,
    'savedAtMs': savedAtMs,
  };
}

/// File-backed draft store keeping up to [maxDrafts] recent entries.
///
/// Stored as a lazy-loaded JSON file under app support storage instead of
/// SharedPreferences so long drafts do not inflate startup RAM.
class TextEditorDraftStore {
  TextEditorDraftStore._();

  static const int maxDrafts = 20;
  static const String _fileName = 'text_editor_drafts.json';

  static Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<List<TextEditorDraft>> list() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return [];
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final drafts = decoded
          .whereType<Map<String, dynamic>>()
          .map(TextEditorDraft.fromJson)
          .where((e) => e.text.trim().isNotEmpty)
          .toList();
      drafts.sort((a, b) => b.savedAtMs.compareTo(a.savedAtMs));
      return drafts;
    } on Object catch (e, s) {
      _logger.warn('Reading the editor drafts failed', null, e, s);
      return [];
    }
  }

  static Future<void> _writeAll(List<TextEditorDraft> drafts) async {
    final file = await _file();
    final tmp = File('${file.path}.tmp');
    final trimmed = drafts.take(maxDrafts).toList();
    await tmp.writeAsString(
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
      flush: true,
    );
    await tmp.rename(file.path);
  }

  /// Keeps [text] as the newest draft for [key]; the same text for the same
  /// key is moved to the front instead of duplicated.
  static Future<void> save({required String key, required String text}) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    try {
      final drafts = await list();
      final now = DateTime.now().millisecondsSinceEpoch;
      drafts.removeWhere((d) => d.key == key && d.text.trim() == cleaned);
      drafts.insert(
        0,
        TextEditorDraft(
          id: '$now-${drafts.length}',
          key: key,
          text: text,
          savedAtMs: now,
        ),
      );
      await _writeAll(drafts);
    } on Object catch (e, s) {
      _logger.warn('Saving an editor draft failed', {'draft': key}, e, s);
    }
  }

  /// Retires the draft of [key] that carries exactly [text] (a submit that
  /// succeeded does not need it anymore).
  static Future<void> removeWhere({
    required String key,
    required String text,
  }) async {
    try {
      final drafts = await list();
      final cleaned = text.trim();
      final int before = drafts.length;
      drafts.removeWhere((d) => d.key == key && d.text.trim() == cleaned);
      if (drafts.length != before) await _writeAll(drafts);
    } on Object catch (e, s) {
      _logger.warn('Removing an editor draft failed', {'draft': key}, e, s);
    }
  }

  static Future<void> remove(String id) async {
    final drafts = await list();
    drafts.removeWhere((d) => d.id == id);
    await _writeAll(drafts);
  }
}
