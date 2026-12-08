import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter/material.dart';

class DenylistTagDisplay extends StatelessWidget {
  const DenylistTagDisplay({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<PostFilter?>();
    final deniers = filter?.entriesFor(post) ?? [];
    if (deniers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Text(
            AppLocalizations.of(context).detailBlacklisted,
            style: const TextStyle(fontSize: 16),
          ),
        ),
        ...deniers.map(
          (e) => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      leading: const Icon(Icons.block),
                      title: Wrap(
                        children: [
                          // A group entry like "-( a b )" is one token
                          // to the denylist grammar; a bare split
                          // tears it into "-(", "a", "b", ")" cards,
                          // each colored by the prefix it no longer
                          // carries. TagMap keeps the grammar's view.
                          ...TagMap(e).tags.map(DenyListTagCard.new),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(),
      ],
    );
  }
}
