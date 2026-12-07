import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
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
            return Scaffold(
              appBar: const TransparentAppBar(child: DefaultAppBar()),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    AppLocalizations.of(context).postBlacklistedOverlay,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }
          return PostDetail(post: post);
        },
      ),
    );
    if (context.watch<PostFilter?>() != null) return page;
    return FilterControllerProvider(
      create: (_) => PostFilter(client),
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
