import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

class PostPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PostPageAppBar({super.key, this.actions});

  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<PostParamsController>();
    final map = TagMap(controller.value.tags);
    final showInfo =
        map.isNotEmpty &&
        map['order'] != 'rank' &&
        map['fav'] == null &&
        // A pure metatag query has no wiki to show: the recommended
        // order is this fork's own, and the info button would open a
        // lookup that comes back empty.
        !(map.length == 1 && map['order'] != null);

    return DefaultAppBar(
      title: const _PostPageTitle(),
      actions: [
        if (showInfo) const _PostPageInfoButton(),
        if (controller.canSearch) const PostsPageFilterButton(),
        ...?actions,
        const PostsContextDrawerButton(),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// The context drawer button of a posts page.
///
/// Lights up while the pages currently loaded in the search hold
/// blacklisted posts; the drawer it opens contains the denylist switch
/// that edits what gets hidden.
class PostsContextDrawerButton extends StatelessWidget {
  const PostsContextDrawerButton({super.key});

  @override
  Widget build(BuildContext context) {
    final blocked = context.watch<PostFilter?>()?.blockedCount ?? 0;
    return ContextDrawerButton(count: blocked > 0 ? blocked : null);
  }
}

class _PostPageInfoButton extends StatelessWidget {
  const _PostPageInfoButton();

  @override
  Widget build(BuildContext context) {
    final params = context.watch<PostParamsController>().value;
    final tags = params.tags ?? '';
    final poolId = params.poolId;

    Widget button({Pool? pool}) => IconButton(
      icon: const Icon(Icons.info_outline),
      tooltip: AppLocalizations.of(context).info,
      onPressed: () => pool != null
          ? showPoolPrompt(context: context, pool: pool)
          : showTagSearchPrompt(context: context, tag: tags),
    );

    if (poolId == null) return button();

    return QueryBuilder(
      query: context.watch<Client>().pools.useGet(id: poolId, vendored: true),
      builder: (context, state) => button(pool: state.data),
    );
  }
}

class _PostPageTitle extends StatelessWidget {
  const _PostPageTitle();

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final params = context.watch<PostParamsController>().value;
    final tags = params.tags ?? '';
    final map = TagMap(tags);

    if (map.isEmpty) {
      return Text(AppLocalizations.of(context).navSearch);
    }
    if (map['order'] == 'rank') {
      return Text(AppLocalizations.of(context).navHot);
    }
    if (map['order'] == 'recommended') {
      return Text(AppLocalizations.of(context).navRecommended);
    }
    final fav = map['fav'];
    if (fav != null) {
      return Text(
        fav == client.identity.username
            ? AppLocalizations.of(context).navFavorites
            : AppLocalizations.of(context).favoritesOf(fav),
      );
    }

    final uploader = map['user'];
    if (uploader != null) {
      return Text(
        uploader == client.identity.username
            ? AppLocalizations.of(context).userUploads
            : AppLocalizations.of(context).userUploadsOf(uploader),
      );
    }

    final fallback = tagToName(map.toString());

    final poolId = params.poolId;
    if (poolId != null) {
      return QueryBuilder(
        query: client.pools.useGet(id: poolId, vendored: true),
        builder: (context, state) =>
            Text(state.data != null ? tagToName(state.data!.name) : fallback),
      );
    }

    return SubFuture<Follow?>(
      keys: [tags, client],
      create: () => client.follows.getByTags(tags: tags),
      builder: (context, snapshot) => Text(snapshot.data?.name ?? fallback),
    );
  }
}
