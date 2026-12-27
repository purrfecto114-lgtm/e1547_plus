import 'dart:async';

import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

class RelationshipDisplay extends StatelessWidget {
  const RelationshipDisplay({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final int? parentId = post.relationships.parentId;
    final List<int> children = (post.relationships.hasActiveChildren ?? true)
        ? post.relationships.children
        : const [];
    if (parentId == null && children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (parentId != null) _ParentSection(parentId: parentId),
        if (children.isNotEmpty)
          _ChildrenSection(parentId: post.id, children: children),
      ],
    );
  }
}

/// The parent row, gone entirely when the denylist hides the parent.
///
/// The tile's preview already collapses for a denied parent, but the
/// row around it kept announcing the parent's id. The section carries
/// the verdict instead, so nothing remains to render (issue #51).
class _ParentSection extends StatelessWidget {
  const _ParentSection({required this.parentId});

  final int parentId;

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final FilterController<Post>? filter = context
        .watch<FilterController<Post>?>();
    return QueryBuilder(
      query: client.posts.useGet(id: parentId),
      builder: (context, state) {
        final Post? post = state.data;
        final bool denied =
            post != null && filter != null && !filter.filter(post);
        if (denied) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RelationHeader(title: AppLocalizations.of(context).filterParent),
            PostRelationTile(id: parentId),
            const Divider(),
          ],
        );
      },
    );
  }
}

/// The children strip, judged as a section instead of tile by tile.
///
/// A denied child used to collapse its own tile while the header, the
/// strip and the divider stayed behind — a post whose every child the
/// denylist (or the site itself) removed kept a blank band on the
/// page, and the count kept naming the children that were hidden
/// (issue #51). The section now resolves the whole family in one bulk
/// query and shows only the children that pass the filter: the count
/// names what is on screen, and a family with nothing left to show
/// leaves nothing behind. A family that already sits in the post
/// cache skips the placeholders without waiting on the network.
///
/// The section also listens to the per-post queries its unresolved
/// children run themselves: a family whose bulk query failed falls
/// back to those queries, and a child that resolves under a verdict
/// the strip already shows must be counted the moment it lands —
/// waiting for an unrelated rebuild kept the header naming a child
/// the strip had already dropped (issue #53).
class _ChildrenSection extends StatefulWidget {
  const _ChildrenSection({required this.parentId, required this.children});

  final int parentId;
  final List<int> children;

  @override
  State<_ChildrenSection> createState() => _ChildrenSectionState();
}

class _ChildrenSectionState extends State<_ChildrenSection> {
  // The children's own queries, held so the subscriptions can come
  // off without looking anything up on a tree that is being torn
  // down.
  final Map<int, StreamSubscription<QueryStatus<Post>>> _subscriptions = {};

  @override
  void dispose() {
    for (final subscription in _subscriptions.values) {
      subscription.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }

  /// Wakes the section when one of its children's own queries answers.
  ///
  /// The tiles' queries exist whatever the section does — the fallback
  /// branch renders them — so listening adds no request of its own.
  void _listenTo(Client client, List<int> ids) {
    for (final int id in ids) {
      if (_subscriptions.containsKey(id)) continue;
      _subscriptions[id] = client.posts.useGet(id: id).stream.listen((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final FilterController<Post>? filter = context
        .watch<FilterController<Post>?>();
    final List<int> children = widget.children;
    return QueryBuilder(
      query: client.posts.useByIds(ids: children),
      builder: (context, state) {
        final List<Post> visible = [
          for (final int id in children)
            if (client.posts.postCache.get(id) case final Post post
                when filter?.filter(post) ?? true)
              post,
        ];
        // The children the cache has not judged yet. The bulk query
        // answers for them; until it does, a pending family holds a
        // blank card for each, and a family whose bulk query failed
        // lets every one of them carry its own error state and retry.
        final Set<int> visibleIds = visible.map((e) => e.id).toSet();
        final List<int> entries = [
          for (final int id in children)
            if (visibleIds.contains(id) ||
                client.posts.postCache.get(id) == null)
              id,
        ];
        // The failed fallback's tiles answer one query each; their
        // answers must reach this section's count, not only the
        // tiles' own rendering. A family still resolving renders
        // query-less placeholders — subscribing there would be the
        // first to fire the per-post requests nothing else would run.
        if (state.isError && state.data == null) {
          _listenTo(client, [
            for (final int id in entries)
              if (client.posts.postCache.get(id) == null) id,
          ]);
        }
        if (state.data != null) {
          // The bulk query answered: every child is either resolved or
          // gone from the site, and the strip shows what survived. A
          // family with nothing left to show leaves nothing behind.
          //
          // The visible children's per-id queries are watched here too:
          // a verdict that flips after the bulk answer — a child route
          // wrote fresher data into the cache, a denylist edit re-judged
          // it — collapses that child's tile below, and the header's
          // count must follow it. The tiles subscribe to the same
          // queries already, so this adds a listener, not a request.
          _listenTo(client, visibleIds.toList());
          if (visible.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationHeader(
                title: AppLocalizations.of(context).detailChildren,
                count: visible.length,
              ),
              _ChildrenStrip(
                parentId: widget.parentId,
                ids: visible.map((e) => e.id),
              ),
              const Divider(),
            ],
          );
        }
        // A family still resolving — or one whose bulk query cannot
        // reach the site — renders what it already knows: the children
        // the cache judged allowed, plus a card for each child still
        // without a verdict. A child the cache already judged denied
        // is gone on the spot, in every branch, so even a failed bulk
        // query cannot bring the blank band back.
        if (entries.isEmpty) return const SizedBox.shrink();
        final Set<int> unresolved = {
          for (final int id in entries)
            if (client.posts.postCache.get(id) == null) id,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RelationHeader(
              title: AppLocalizations.of(context).detailChildren,
              count: entries.length,
            ),
            _ChildrenStrip(
              parentId: widget.parentId,
              ids: entries,
              resolving: state.isError ? const {} : unresolved,
            ),
            const Divider(),
          ],
        );
      },
    );
  }
}

/// The horizontal strip of child previews.
class _ChildrenStrip extends StatelessWidget {
  const _ChildrenStrip({
    required this.parentId,
    required this.ids,
    this.resolving = const {},
  });

  final int parentId;
  final Iterable<int> ids;

  /// The ids whose verdict has not landed yet — they render blank
  /// placeholder cards, visually the tile's own loading state,
  /// without a query per card.
  final Set<int> resolving;

  @override
  Widget build(BuildContext context) {
    final List<int> ids = this.ids.toList();
    return SizedBox(
      height: postRelationPreviewSize,
      child: ScrollEdgeFade(
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: ids.length,
          itemBuilder: (context, index) {
            final int id = ids[index];
            void openTile() => pushPostGallery(
              context,
              params: PostParams(tags: 'parent:$parentId order:id'),
              initialPostId: id,
            );
            if (resolving.contains(id)) {
              return RelationPreviewCard(onTap: openTile);
            }
            return PostRelationPreview(id: id, onTap: openTile);
          },
        ),
      ),
    );
  }
}
