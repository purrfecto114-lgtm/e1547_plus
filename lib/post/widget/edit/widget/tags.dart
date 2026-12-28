import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:intl/intl.dart';

/// Maps a server category id back to its enum without assuming the id
/// is one this build knows — an unknown id must not throw mid-build.
TagCategory? _categoryFromId(int? id) =>
    id == null ? null : TagCategory.values.where((e) => e.id == id).firstOrNull;

const List<TagCategory> _editCategoryOrder = [
  TagCategory.artist,
  TagCategory.copyright,
  TagCategory.character,
  TagCategory.species,
  TagCategory.general,
  TagCategory.meta,
  TagCategory.lore,
  TagCategory.contributor,
  TagCategory.invalid,
];

class TagsEditDisplay extends StatefulWidget {
  const TagsEditDisplay({super.key, required this.controller, this.enabled});

  final TextEditingController controller;
  final bool? enabled;

  @override
  State<TagsEditDisplay> createState() => _TagsEditDisplayState();
}

class _TagsEditDisplayState extends State<TagsEditDisplay> {
  final Map<String, TagPreview> _tagCache = {};
  bool _isPreviewMode = true;
  final Logger _logger = Logger('TagPreview');

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTagsChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isPreviewMode) {
        _fetchTagPreview();
      }
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTagsChanged);
    super.dispose();
  }

  void _onTagsChanged() {
    // The raw editor reads the controller directly and needs no rebuild,
    // so only the preview reacts to changes.
    if (!mounted || !_isPreviewMode) return;
    // TagInput normalizes the shared controller while it builds; keep
    // the reactive update out of the build phase.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isPreviewMode) {
          setState(() {});
          _fetchTagPreview();
        }
      });
      return;
    }
    setState(() {});
    _fetchTagPreview();
  }

  List<String> get _tagsArray {
    return TagMap(widget.controller.text).tags;
  }

  void _addTags(String raw) {
    final incoming = TagMap(raw).tags;
    if (incoming.isEmpty) return;
    final current = _tagsArray;
    final merged = <String>[...current];
    for (final tag in incoming) {
      if (!merged.contains(tag)) {
        merged.add(tag);
      }
    }
    widget.controller.text = merged.join(' ');
  }

  void _removeTag(String tag) {
    final updated = _tagsArray.where((e) => e != tag).toList();
    widget.controller.text = updated.join(' ');
  }

  Future<void> _showAddTagDialog(
    BuildContext context, {
    TagCategory? category,
    String? title,
  }) async {
    final controller = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title ?? l10n.filterTags),
        content: TagInput(
          controller: controller,
          category: category?.id,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: l10n.editTagsHint,
          ),
          autofocus: true,
          cutoutForFab: false,
          maxLines: null,
          textInputAction: TextInputAction.done,
          submit: (value) => Navigator.of(dialogContext).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              MaterialLocalizations.of(dialogContext).cancelButtonLabel,
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(MaterialLocalizations.of(dialogContext).okButtonLabel),
          ),
        ],
      ),
    );
    // The dialog's editable text stays attached through its exit
    // animation, so the controller is left for the GC to collect.
    if (result != null && result.trim().isNotEmpty) {
      _addTags(result);
    }
  }

  List<TagPreview> get _tagRecords {
    final result = <TagPreview>[];
    final implications = <String, List<String>>{};

    for (final input in _tagsArray) {
      final tag = _tagCache[input];
      if (tag != null) {
        result.add(tag);
        if (tag.implies != null && tag.implies!.isNotEmpty) {
          for (final implication in tag.implies!) {
            implications.putIfAbsent(implication, () => []).add(tag.name);
          }
        }
      } else {
        result.add(TagPreview(id: -1, name: input));
      }
    }

    for (final entry in implications.entries) {
      final implication = entry.key;
      final existing = result
          .where((tag) => tag.name == implication)
          .firstOrNull;
      if (existing == null) {
        final implied = _tagCache[implication];
        if (implied != null) {
          result.add(implied);
        }
      }
    }

    return result;
  }

  Map<TagCategory, List<TagPreview>> get _groupedRecords {
    final Map<TagCategory, List<TagPreview>> groups = {
      for (final category in _editCategoryOrder) category: <TagPreview>[],
    };
    for (final tag in _tagRecords) {
      final TagCategory category =
          _categoryFromId(tag.category) ?? TagCategory.general;
      groups.putIfAbsent(category, () => <TagPreview>[]).add(tag);
    }
    return groups;
  }

  Future<void> _fetchTagPreview() async {
    final missing = _tagsArray
        .where((tag) => !_tagCache.containsKey(tag))
        .toList();
    if (missing.isEmpty) return;

    // Resolved up front, the context must not cross async gaps.
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final client = context.read<Client>().tags;
      final previews = await client.preview(tags: missing.join(' '));
      if (!mounted) return;

      setState(() {
        for (final preview in previews) {
          _tagCache[preview.name] = preview;
        }
      });
    } on Exception catch (e, stackTrace) {
      _logger.warn('Tag preview failed', null, e, stackTrace);
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.editTagPreviewFailed(e.toString()))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bool canEdit = widget.enabled != false;
    // Parsing the raw text is only worth it while the preview is up; the
    // raw editor reads the controller directly.
    final Set<String> explicitTags = _isPreviewMode
        ? _tagsArray.toSet()
        : const <String>{};
    final Map<TagCategory, List<TagPreview>> groups = _isPreviewMode
        ? _groupedRecords
        : const <TagCategory, List<TagPreview>>{};

    return Padding(
      padding: defaultFormPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.filterTags,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              if (_isPreviewMode && canEdit)
                IconButton(
                  onPressed: () => _showAddTagDialog(context),
                  icon: const Icon(Icons.add),
                  tooltip: l10n.editTagsHint,
                ),
              IconButton(
                onPressed: !canEdit
                    ? null
                    : () {
                        setState(() {
                          _isPreviewMode = !_isPreviewMode;
                        });
                        if (_isPreviewMode) {
                          _fetchTagPreview();
                        }
                      },
                icon: Icon(_isPreviewMode ? Icons.edit : Icons.visibility),
                tooltip: _isPreviewMode ? l10n.menuEdit : l10n.editorPreview,
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_isPreviewMode) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final category in _editCategoryOrder)
                    if (category == TagCategory.artist ||
                        (groups[category]?.isNotEmpty ?? false)) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              localizedTagCategoryName(context, category.name),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                          if (canEdit)
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: const Icon(Icons.add, size: 18),
                              tooltip: localizedTagCategoryName(
                                context,
                                category.name,
                              ),
                              onPressed: () => _showAddTagDialog(
                                context,
                                category: category,
                                title: localizedTagCategoryName(
                                  context,
                                  category.name,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (groups[category]?.isNotEmpty ?? false)
                        Wrap(
                          children: groups[category]!
                              .map(
                                (tag) => TagPreviewCard(
                                  tag: tag,
                                  onRemove:
                                      canEdit && explicitTags.contains(tag.name)
                                      ? () => _removeTag(tag.name)
                                      : null,
                                ),
                              )
                              .toList(),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            l10n.tagNoTags,
                            style: TextStyle(
                              color: dimTextColor(context),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      if (category != _editCategoryOrder.last)
                        const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          ] else ...[
            TagInput(
              controller: widget.controller,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                hintText: l10n.editTagsHint,
              ),
              readOnly: !canEdit,
              autofocus: false,
              cutoutForFab: false,
              maxLines: null,
              textInputAction: TextInputAction.newline,
            ),
          ],
        ],
      ),
    );
  }
}

class TagPreviewCard extends StatelessWidget {
  const TagPreviewCard({super.key, required this.tag, this.onRemove});

  final TagPreview tag;
  final VoidCallback? onRemove;

  String _formatTagCount(int count) {
    return NumberFormat.compact().format(count).toLowerCase();
  }

  String _getDisplayName() {
    return tag.alias ?? tag.resolved ?? tag.name;
  }

  Widget? _getStatusText(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    if (tag.id == null) {
      return Text(
        l10n.editTagStatusNew,
        style: TextStyle(fontSize: 10, color: theme.colorScheme.primary),
      );
    } else if (tag.category == TagCategory.invalid.id) {
      return Text(
        l10n.editTagStatusInvalid,
        style: TextStyle(fontSize: 10, color: theme.colorScheme.error),
      );
    } else if (tag.postCount == 0) {
      return Text(
        l10n.editTagStatusEmpty,
        style: TextStyle(fontSize: 10, color: theme.colorScheme.tertiary),
      );
    } else if (tag.postCount == 1 && tag.category == TagCategory.general.id) {
      // Underused general tag
      return Text(
        l10n.editTagStatusUnderused,
        style: TextStyle(fontSize: 10, color: theme.colorScheme.secondary),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final statusText = _getStatusText(context);
    final bool isArtist = tag.category == TagCategory.artist.id;
    final List<Widget> trailingWidgets = [];

    if (statusText != null) {
      trailingWidgets.add(
        Flexible(
          child: Padding(padding: const EdgeInsets.all(4), child: statusText),
        ),
      );
    } else if (tag.postCount != null) {
      trailingWidgets.add(
        Flexible(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(_formatTagCount(tag.postCount!)),
          ),
        ),
      );
    }

    if (onRemove != null) {
      trailingWidgets.add(
        InkWell(
          onTap: onRemove,
          borderRadius: BorderRadius.circular(12),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Icon(Icons.close, size: 14),
          ),
        ),
      );
    }

    Widget? trailing;
    if (trailingWidgets.isNotEmpty) {
      trailing = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 2,
            height: 18,
            color: Theme.of(context).dividerColor,
          ),
          ...trailingWidgets,
        ],
      );
    }

    final String label = tagToTitle(_getDisplayName());
    return ColoredCard(
      color: tag.category == null
          ? Colors.grey
          : _categoryFromId(tag.category)?.color,
      onTap: () => showTagSearchPrompt(context: context, tag: tag.name),
      onLongPress: () => showTagSearchPrompt(context: context, tag: tag.name),
      onSecondaryTap: () =>
          showTagSearchPrompt(context: context, tag: tag.name),
      trailing: trailing,
      child: isArtist
          ? Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)
          : TranslatableText(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}
