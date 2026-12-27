import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

class PostLoadingPage extends StatelessWidget {
  const PostLoadingPage(this.id, {super.key, this.respectDenylist = false});

  final int id;
  final bool respectDenylist;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final query = client.posts.useGet(id: id);
    final Widget page = QueryBuilder(
      query: query,
      builder: (context, state) => LoadingPage(
        isLoading: state.isLoading,
        isError: state.isError,
        isEmpty: state.data == null,
        onError: Text(AppLocalizations.of(context).failedToLoadPost),
        onRetry: query.invalidate,
        onEmpty: Text(AppLocalizations.of(context).postNotFound),
        child: (context) {
          final post = state.data!;
          final filter = context.watch<PostFilter?>();
          if (respectDenylist && (filter?.denies(post) ?? false)) {
            // The denylisted post leaves nothing on screen, the same
            // verdict the search lists render: no placeholder, no icon,
            // just the empty scaffold of a page nobody should see.
            return const Scaffold(
              appBar: TransparentAppBar(child: DefaultAppBar()),
              body: SizedBox.shrink(),
            );
          }
          return PostDetail(post: post);
        },
      ),
    );
    if (context.watch<PostFilter?>() != null) return page;
    return FilterControllerProvider(
      create: (context) =>
          PostFilter(client, settings: context.read<Settings>()),
      keys: (_) => [client],
      child: page,
    );
  }
}

void pushPostLoadingPage(BuildContext context, int id) {
  final filter = context.read<PostFilter?>();
  Navigator.of(context).push(
    DismissRoute<void>(
      builder: (context) => PostRouteScope(
        params: null,
        filter: filter,
        child: PostLoadingPage(id),
      ),
    ),
  );
}
