import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Pools');

Future<void> showPoolPrompt({
  required BuildContext context,
  required Pool pool,
}) => showPrompt<void>(
  context,
  dialogWidth: 800,
  pinnedHeader: true,
  header: (context) => PromptHeader(
    title: TranslatableText(
      tagToName(pool.name),
      style: Theme.of(context).textTheme.titleLarge,
      softWrap: true,
    ),
    actions: PoolActions(pool: pool),
  ),
  body: Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: pool.description.isNotEmpty
            ? DText(pool.description)
            : Text(
                AppLocalizations.of(context).historyNoDescription,
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
      ),
      const Divider(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: PoolInfo(pool: pool),
      ),
    ],
  ),
);

class PoolActions extends StatelessWidget {
  const PoolActions({super.key, required this.pool});

  final Pool pool;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      primary: false,
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ActionButton(
            icon: const Icon(Icons.share),
            label: Text(AppLocalizations.of(context).menuShare),
            onTap: () async =>
                Share.text(context, context.read<Client>().withHost(pool.link)),
          ),
          ValueListenableBuilder(
            valueListenable: context.watch<Client>().traits,
            builder: (context, traits, child) {
              final token = 'pool:${pool.id}';
              final blocked = traits.denylist.any(
                (e) => e.trim().toLowerCase() == token,
              );
              return ActionButton(
                icon: Icon(blocked ? Icons.check_circle_outline : Icons.block),
                label: Text(
                  blocked
                      ? AppLocalizations.of(context).actionUnblock
                      : AppLocalizations.of(context).actionBlock,
                ),
                onTap: () async {
                  final client = context.read<Client>();
                  final current = client.traits.value;
                  final nextDenylist = blocked
                      ? current.denylist
                            .where((e) => e.trim().toLowerCase() != token)
                            .toList()
                      : [...current.denylist, token];
                  try {
                    await client.accounts.push(
                      traits: current.copyWith(denylist: nextDenylist),
                    );
                  } on Object catch (e, s) {
                    // The account client rolls the denylist back before it
                    // rethrows, so the button reverts on its own; the error
                    // itself must not escape the action unhandled.
                    _logger.warn(
                      'Pool block toggle failed',
                      {'pool': pool.id, 'blocked': !blocked},
                      e,
                      s,
                    );
                  }
                },
              );
            },
          ),
          TagListActions(tag: 'pool:${pool.id}'),
        ],
      ),
    );
  }
}
