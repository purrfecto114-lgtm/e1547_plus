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
class _ChildrenSection extends StatelessWidget {
  const _ChildrenSection({required this.parentId, required this.children});

  final int parentId;
  final List<int> children;

  @override
  Widget build(BuildContext context) {
    final Client client = context.watch<Client>();
    final FilterController<Post>? filter = context
        .watch<FilterController<Post>?>();
    return QueryBuilder(
      query: client.posts.useByIds(ids: children),
      builder: (context, state) {
        final List<Post> visible = [
          for (final int id in children)
            if (client.posts.postCache.get(id) case final Post post
                when filter?.filter(post) ?? true)
              post,
        ];
        if (state.data != null) {
          // The bulk query answered: every child is either resolved or
          // gone from the site, and the strip shows what survived. A
          // family with nothing left to show leaves nothing behind.
          if (visible.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationHeader(
                title: AppLocalizations.of(context).detailChildren,
                count: visible.length,
              ),
              _ChildrenStrip(parentId: parentId, ids: visible.map((e) => e.id)),
              const Divider(),
            ],
          );
        }
        // The family is still resolving: the children the cache
        // already judged render their tiles right away — a denied one
        // is gone on the spot — and every child without a verdict yet
        // holds a blank card until the bulk query names it.
        final Set<int> visibleIds = visible.map((e) => e.id).toSet();
        final List<int> entries = [
          for (final int id in children)
            if (client.posts.postCache.get(id) == null ||
                visibleIds.contains(id))
              id,
        ];
        final Set<int> unresolved = {
          for (final int id in entries)
            if (client.posts.postCache.get(id) == null) id,
        };
        if (state.isError) {
          // A bulk query that cannot reach the site falls back to the
          // per-tile strip, where every child carries its own error
          // state and its own retry.
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RelationHeader(
                title: AppLocalizations.of(context).detailChildren,
                count: children.length,
              ),
              _ChildrenStrip(parentId: parentId, ids: children),
              const Divider(),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RelationHeader(
              title: AppLocalizations.of(context).detailChildren,
              count: children.length,
            ),
            _ChildrenStrip(
              parentId: parentId,
              ids: entries,
              resolving: unresolved,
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
