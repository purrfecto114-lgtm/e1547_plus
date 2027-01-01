import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Traits');

class DenyListPage extends StatefulWidget {
  const DenyListPage({super.key});

  @override
  State<DenyListPage> createState() => _DenyListPageState();
}

class _DenyListPageState extends State<DenyListPage> {
  String filter = '';

  @override
  Widget build(BuildContext context) {
    return PromptActions(
      child: LimitedWidthLayout(
        child: Consumer<Client>(
          builder: (context, client, child) => ValueListenableBuilder(
            valueListenable: client.traits,
            builder: (context, traits, child) {
              List<String> denylist = traits.denylist.toList();
              // The filter narrows what the list shows, not what the
              // actions touch: every tile keeps its index in the full
              // denylist, so edit and delete operate on the entry the
              // user sees no matter what the filter is hiding.
              final String query = filter.trim().toLowerCase();
              final List<(int, String)> visible = [
                for (int i = 0; i < denylist.length; i++)
                  if (query.isEmpty ||
                      denylist[i].toLowerCase().contains(query))
                    (i, denylist[i]),
              ];
              final insets = LimitedWidthLayout.of(context).padding;
              return AdaptiveScaffold(
                appBar: DefaultAppBar(
                  title: Text(AppLocalizations.of(context).settingsBlacklist),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.person_off),
                      tooltip: AppLocalizations.of(context).artistTagBlockTitle,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const ArtistTagBlockPage(),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.smart_toy),
                      tooltip: AppLocalizations.of(context).denylistPresetAi,
                      onPressed: () => _addAiDenylist(client, traits),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const DenyListEditor(),
                        ),
                      ),
                    ),
                  ],
                ),
                floatingActionButton: PromptFab(
                  builder: (context) => buildEditTextField(
                    context,
                    title: AppLocalizations.of(context).blacklistAddTag,
                    submit: (value) async {
                      // Resolved up front, the context must not cross async
                      // gaps.
                      final l10n = AppLocalizations.of(context);
                      value = value.trim();
                      if (value.isEmpty) return;
                      try {
                        await client.accounts.push(
                          traits: traits.copyWith(
                            denylist: denylist..add(value),
                          ),
                        );
                      } on ClientException catch (e, s) {
                        _logDenylistFailure('add', 1, e, s);
                        throw ActionControllerException(
                          message: l10n.blacklistUpdateFailed,
                        );
                      } on Object catch (e, s) {
                        _logDenylistFailure('add', 1, e, s);
                        rethrow;
                      }
                    },
                  ),
                  icon: const Icon(Icons.add),
                ),
                body: denylist.isEmpty
                    ? PullToRefresh(
                        onRefresh: () async {
                          try {
                            await client.accounts.pull();
                          } on ClientException catch (e, s) {
                            // the pull failed; the next refresh retries.
                            _logger.warn('Denylist refresh failed', null, e, s);
                          }
                          return null;
                        },
                        child: Center(
                          child: IconMessage(
                            icon: const Icon(Icons.check),
                            title: Text(
                              AppLocalizations.of(context).blacklistEmpty,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          ValueListenableBuilder<bool>(
                            valueListenable: context
                                .watch<Settings>()
                                .denylistEnabled,
                            builder: (context, enabled, child) =>
                                SwitchListTile(
                                  title: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).blacklistEnable,
                                  ),
                                  subtitle: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).blacklistEnableHint,
                                  ),
                                  value: enabled,
                                  onChanged: (value) =>
                                      context
                                              .read<Settings>()
                                              .denylistEnabled
                                              .value =
                                          value,
                                ),
                          ),
                          Padding(
                            padding: insets.add(
                              const EdgeInsets.fromLTRB(16, 8, 16, 8),
                            ),
                            child: TextField(
                              onChanged: (value) =>
                                  setState(() => filter = value),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: filter.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: const Icon(Icons.close),
                                        onPressed: () =>
                                            setState(() => filter = ''),
                                      ),
                                border: const OutlineInputBorder(),
                                labelText: AppLocalizations.of(
                                  context,
                                ).blacklistFilterHint,
                              ),
                              // The field survives the rebuilds the
                              // filter triggers; it owns its text.
                            ),
                          ),
                          Expanded(
                            child: visible.isEmpty
                                ? Center(
                                    child: IconMessage(
                                      icon: const Icon(Icons.search_off),
                                      title: Text(
                                        AppLocalizations.of(
                                          context,
                                        ).blacklistNoMatch,
                                      ),
                                    ),
                                  )
                                : PullToRefresh(
                                    onRefresh: () async {
                                      try {
                                        await client.accounts.pull();
                                      } on ClientException catch (e, s) {
                                        // the pull failed; retry on the next refresh.
                                        _logger.warn(
                                          'Denylist refresh failed',
                                          null,
                                          e,
                                          s,
                                        );
                                      }
                                      return null;
                                    },
                                    child: ListView.builder(
                                      primary: true,
                                      padding: defaultActionListPadding.add(
                                        insets,
                                      ),
                                      itemCount: visible.length,
                                      itemBuilder: (context, index) => DenylistTile(
                                        tag: visible[index].$2,
                                        onEdit: () {
                                          String tag = visible[index].$2;
                                          PromptActions.of(context).show(
                                            context,
                                            buildEditTextField(
                                              context,
                                              value: tag,
                                              title: AppLocalizations.of(
                                                context,
                                              ).blacklistEditTag,
                                              submit: (value) async {
                                                // Resolved up front, the
                                                // context must not cross
                                                // async gaps.
                                                final l10n =
                                                    AppLocalizations.of(
                                                      context,
                                                    );
                                                value = value.trim();
                                                try {
                                                  if (value.isEmpty) {
                                                    await client.accounts.push(
                                                      traits: traits.copyWith(
                                                        denylist: List.of(
                                                          denylist,
                                                        )..remove(tag),
                                                      ),
                                                    );
                                                  } else {
                                                    await client.accounts.push(
                                                      traits: traits.copyWith(
                                                        denylist:
                                                            List.of(denylist)
                                                              ..[denylist
                                                                      .indexOf(
                                                                        tag,
                                                                      )] =
                                                                  value,
                                                      ),
                                                    );
                                                  }
                                                } on ClientException catch (
                                                  e,
                                                  s
                                                ) {
                                                  _logDenylistFailure(
                                                    'edit',
                                                    1,
                                                    e,
                                                    s,
                                                  );
                                                  throw ActionControllerException(
                                                    message: l10n
                                                        .blacklistUpdateFailed,
                                                  );
                                                } on Object catch (e, s) {
                                                  _logDenylistFailure(
                                                    'edit',
                                                    1,
                                                    e,
                                                    s,
                                                  );
                                                  rethrow;
                                                }
                                              },
                                            ),
                                          );
                                        },
                                        onDelete: () => _deleteDenylistEntry(
                                          client,
                                          traits,
                                          visible[index].$1,
                                          visible[index].$2,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Adds the AI preset tags the denylist is missing. The entries are
  /// the site's canonical AI markers — blocking the plain word "ai"
  /// matches nothing because no post carries it as a tag.
  Future<void> _addAiDenylist(Client client, Traits traits) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    const List<String> aiTags = ['ai_generated', 'ai_assisted'];
    final List<String> missing = aiTags
        .where((tag) => !traits.denylist.contains(tag))
        .toList();
    if (missing.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.denylistPresetAiExisting)),
      );
      return;
    }
    try {
      await client.accounts.push(
        traits: traits.copyWith(
          denylist: List.of(traits.denylist)..addAll(missing),
        ),
      );
    } on ClientException catch (e, s) {
      _logDenylistFailure('preset', missing.length, e, s);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.blacklistUpdateFailed)),
      );
      return;
    } on Object catch (e, s) {
      _logDenylistFailure('preset', missing.length, e, s);
      rethrow;
    }
    messenger.showSnackBar(SnackBar(content: Text(l10n.denylistPresetAiAdded)));
  }

  /// Deletes the denylist entry at [position]. Every other change the
  /// push could need is already in [traits]; a failed push answers with
  /// the same snackbar the add and edit paths use.
  Future<void> _deleteDenylistEntry(
    Client client,
    Traits traits,
    int position,
    String tag,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await client.accounts.push(
        traits: traits.copyWith(
          denylist: List.of(traits.denylist)..removeAt(position),
        ),
      );
    } on ClientException catch (e, s) {
      _logDenylistFailure('delete', 1, e, s);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.blacklistUpdateFailed)),
      );
      return;
    } on Object catch (e, s) {
      _logDenylistFailure('delete', 1, e, s);
      rethrow;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.denylistEntryDeleted),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () => _restoreDenylistEntry(client, tag, position),
        ),
      ),
    );
  }

  /// Puts [tag] back where a deletion removed it. Reads the current
  /// traits: other deletions since the snackbar was shown must not be
  /// rolled back.
  Future<void> _restoreDenylistEntry(
    Client client,
    String tag,
    int position,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final current = client.traits.value;
    if (current.denylist.contains(tag)) return;
    try {
      await client.accounts.push(
        traits: current.copyWith(
          denylist: List.of(current.denylist)
            ..insert(position.clamp(0, current.denylist.length), tag),
        ),
      );
    } on ClientException catch (e, s) {
      _logDenylistFailure('undo', 1, e, s);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.blacklistUpdateFailed)),
      );
    } on Object catch (e, s) {
      _logDenylistFailure('undo', 1, e, s);
      rethrow;
    }
  }

  /// Reports a failed denylist action. The entries stay out of the log;
  /// [count] is how many of them the action wrote.
  void _logDenylistFailure(String action, int count, Object e, StackTrace s) =>
      _logger.warn(
        'Denylist {action} failed',
        {'action': action, 'count': count},
        e,
        s,
      );

  Widget buildEditTextField(
    BuildContext context, {
    required String title,
    required SubmitString submit,
    String? value,
  }) => Material(
    child: ControlledTextWrapper(
      textController: TextEditingController(text: value),
      submit: submit,
      builder: (context, controller, submit) => TagInput(
        controller: controller,
        decoration: const InputDecoration(suffix: PromptTextFieldSuffix()),
        textInputAction: TextInputAction.done,
        direction: VerticalDirection.up,
        labelText: title,
        submit: submit,
        readOnly: PromptActions.of(context).isLoading,
      ),
    ),
  );
}

class ArtistTagBlockPage extends StatefulWidget {
  const ArtistTagBlockPage({super.key});

  @override
  State<ArtistTagBlockPage> createState() => _ArtistTagBlockPageState();
}

class _ArtistTagBlockPageState extends State<ArtistTagBlockPage> {
  final TextEditingController _tagController = TextEditingController();

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<Settings>();
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: DefaultAppBar(title: Text(l10n.artistTagBlockTitle)),
      body: LimitedWidthLayout(
        child: ListView(
          padding: defaultActionListPadding,
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: settings.artistTagBlockEnabled,
              builder: (context, enabled, child) => SwitchListTile(
                title: Text(l10n.artistTagBlockEnableTitle),
                subtitle: Text(l10n.artistTagBlockEnableSubtitle),
                value: enabled,
                onChanged: (v) => settings.artistTagBlockEnabled.value = v,
              ),
            ),
            const Divider(),
            ListTile(
              title: Text(l10n.artistTagBlockTriggersTitle),
              subtitle: Text(l10n.artistTagBlockTriggersSubtitle),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      decoration: InputDecoration(
                        labelText: l10n.artistTagBlockAddLabel,
                        hintText: l10n.artistTagBlockAddHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _addTrigger(settings),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _addTrigger(settings),
                    child: Text(l10n.actionAdd),
                  ),
                ],
              ),
            ),
            ValueListenableBuilder<List<String>>(
              valueListenable: settings.artistTagBlockTriggers,
              builder: (context, triggers, child) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final tag in triggers)
                      InputChip(
                        label: Text(tag),
                        onDeleted: () {
                          settings.artistTagBlockTriggers.value = triggers
                              .where((e) => e != tag)
                              .toList();
                        },
                      ),
                  ],
                ),
              ),
            ),
            const Divider(),
            ValueListenableBuilder<List<String>>(
              valueListenable: settings.artistTagBlockedArtists,
              builder: (context, artists, child) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title: Text(
                      l10n.artistTagBlockArtistsHeader(artists.length),
                    ),
                    trailing: artists.isEmpty
                        ? null
                        : TextButton(
                            onPressed: () =>
                                settings.artistTagBlockedArtists.value =
                                    const [],
                            child: Text(l10n.actionClear),
                          ),
                  ),
                  for (final artist in artists)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.person_off_outlined),
                      title: Text(artist),
                      trailing: IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          settings.artistTagBlockedArtists.value = artists
                              .where((e) => e != artist)
                              .toList();
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addTrigger(Settings settings) {
    final tag = _tagController.text.trim().toLowerCase();
    if (tag.isEmpty) return;
    final current = settings.artistTagBlockTriggers.value;
    if (!current.contains(tag)) {
      settings.artistTagBlockTriggers.value = [...current, tag];
    }
    _tagController.clear();
  }
}
