import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';

class PostCommentsPage extends StatelessWidget {
  const PostCommentsPage({
    super.key,
    required this.postId,
    this.pageController,
  });

  final int postId;

  /// The post page's own translation controller.
  ///
  /// The comments route a detail page pushes follows the post page's
  /// translation verdict: its switch off covers the comments the
  /// reader opens from it, too. Null when the route stands on its own
  /// (no post page above), and the comments follow the global switch
  /// as before. The controller stays owned by the post page — the
  /// route sits above it in the stack, so it cannot outlive its owner.
  final TranslationPageController? pageController;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    Widget body = LinkPreviewProvider(
      // A comments page is one big pile of DTexts; hosting a single
      // link preview provider keeps them from creating one each.
      child: FilterControllerProvider(
        create: (context) =>
            CommentFilter(client, settings: context.read<Settings>()),
        keys: (_) => [client],
        child: ChangeNotifierProvider(
          create: (_) => CommentParamsController(
            CommentParams(
              postId: postId,
              groupBy: CommentGroupBy.comment,
              order: CommentOrder.oldest,
            ),
          ),
          builder: (context, _) => AdaptiveScaffold(
            appBar: DefaultAppBar(
              title: Text(AppLocalizations.of(context).commentsOfPost(postId)),
              actions: const [ContextDrawerButton()],
            ),
            floatingActionButton: client.hasLogin
                ? CommentCreateFab(postId: postId)
                : null,
            endDrawer: const CommentListDrawer(),
            body: const CommentList(),
          ),
        ),
      ),
    );
    if (pageController != null) {
      // The post page's verdict rides along: its scope wraps the route
      // the same way it wraps the post page itself, so its switch off
      // returns these comments to the original too.
      body = TranslationPageScope(controller: pageController!, child: body);
    }
    return body;
  }
}
