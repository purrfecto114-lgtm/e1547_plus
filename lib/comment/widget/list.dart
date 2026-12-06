import 'dart:async';

import 'package:e1547/comment/comment.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

/// Registers the bodies of the loaded comments with the controller.
///
/// The comments arrive through the query builder, so the bodies are
/// registered where they load. Registering sends nothing: the engine is
/// only called once the user turns the translation on in the settings,
/// or flips the page's own toggle. A comment list under a page scope —
/// a post detail page, for example — registers with that scope, so
/// its texts follow the page's own switch; one on its own route — a
/// comments page pushed from elsewhere — registers with the global
/// controller alone.
void _registerBodies(
  BuildContext context,
  InfiniteQueryStatus<List<Comment>, int> state,
) {
  final List<Comment> comments =
      state.data?.pages.expand((page) => page).toList() ?? const <Comment>[];
  final page = TranslationPageScope.read(context);
  if (page != null) {
    unawaited(page.addTexts(comments.map((comment) => comment.body)));
    return;
  }
  final TranslationController? controller = TranslationScope.read(context);
  if (controller != null) {
    unawaited(controller.addTexts(comments.map((comment) => comment.body)));
  }
}

class CommentList extends StatelessWidget {
  const CommentList({super.key});

  @override
  Widget build(BuildContext context) => CommentPageQueryBuilder(
    builder: (context, state, query) {
      _registerBodies(context, state);
      return PullToRefresh(
        onRefresh: query.invalidate,
        child: CustomScrollView(
          primary: true,
          slivers: [
            SliverPadding(
              padding: defaultActionListPadding,
              sliver: const SliverCommentList(),
            ),
          ],
        ),
      );
    },
  );
}

class SliverCommentList extends StatelessWidget {
  const SliverCommentList({super.key});

  @override
  Widget build(BuildContext context) => CommentPageQueryBuilder(
    builder: (context, state, query) {
      _registerBodies(context, state);
      return SliverSkeletonPaging<Comment>(
        state: state.paging,
        fetchNextPage: query.getNextPage,
        ghost: CommentGhost.new,
        builder: (context, paging, fetchNextPage) =>
            PagedSliverList<int, Comment>(
              state: paging,
              fetchNextPage: fetchNextPage,
              builderDelegate: defaultPagedChildBuilderDelegate(
                onRetry: query.getNextPage,
                itemBuilder: (context, item, index) =>
                    CommentTile(comment: item),
                onEmpty: const Text('No comments'),
                onError: const Text('Failed to load comments'),
              ),
            ),
      );
    },
  );
}
