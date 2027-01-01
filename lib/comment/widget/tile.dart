import 'package:e1547/client/client.dart';
import 'package:e1547/comment/comment.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/ticket/ticket.dart';
import 'package:e1547/translation/translation.dart';
import 'package:e1547/user/user.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Comments');

class CommentTile extends StatelessWidget {
  const CommentTile({super.key, required this.comment, this.hasActions = true});

  final Comment comment;
  final bool hasActions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Hero(
            tag: comment.hero,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 4),
                  child: UserSummaryAvatar(
                    userId: comment.creatorId,
                    radius: 12,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            UserLoadingPage(comment.creatorId),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CommentHeader(comment: comment),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: DText(
                              comment.body,
                              translationCategory: TranslationCategory.comment,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            flightShuttleBuilder:
                (
                  flightContext,
                  animation,
                  flightDirection,
                  fromHeroContext,
                  toHeroContext,
                ) => Material(
                  type: MaterialType.transparency,
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: switch (flightDirection) {
                      HeroFlightDirection.push => fromHeroContext.widget,
                      HeroFlightDirection.pop => toHeroContext.widget,
                    },
                  ),
                ),
          ),
          if (hasActions)
            Padding(
              padding: const EdgeInsets.only(left: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CommentVotes(comment: comment),
                  const Spacer(),
                  CommentMenu(comment: comment),
                ],
              ),
            ),
          CommentWarnings(comment: comment),
          const Divider(),
        ],
      ),
    );
  }
}

class CommentHeader extends StatelessWidget {
  const CommentHeader({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Dimmed.interactive(
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => UserLoadingPage(comment.creatorId),
              ),
            ),
            child: TimedText(
              created: comment.createdAt,
              updated: comment.updatedAt,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Flexible(child: Text(comment.creatorName))],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        CommentVisibilityIndicator(comment: comment),
      ],
    );
  }
}

class CommentVotes extends StatelessWidget {
  const CommentVotes({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    return MutationBuilder(
      mutation: client.comments.useVote(id: comment.id),
      builder: (context, state, mutate) {
        final bool enabled = client.hasLogin && !state.isLoading;
        return Dimmed.interactive(
          child: VoteDisplay(
            padding: EdgeInsets.zero,
            score: comment.score,
            vote: comment.vote,
            onUpvote: enabled
                ? (isLiked) async {
                    // cached_query swallows failures into the returned state,
                    // so the outcome has to be checked instead of caught.
                    final state = await mutate((
                      upvote: true,
                      replace: !isLiked,
                    ));
                    if (state case MutationError(
                      :final error,
                      :final stackTrace,
                    )) {
                      _logger.warn(
                        'Comment vote failed',
                        {'comment': comment.id, 'upvote': true},
                        error,
                        stackTrace,
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          duration: shortSnackBarDuration,
                          content: Text(l10n.commentUpvoteFailed(comment.id)),
                        ),
                      );
                      return isLiked;
                    }
                    return !isLiked;
                  }
                : (isLiked) async {
                    // An anonymous reader's tap is not silence: the vote
                    // needs an account, and the reader learns so with a
                    // way to pick one instead of a button that does
                    // nothing.
                    guardWithLogin(
                      context: context,
                      callback: () {},
                      error: l10n.loginRequiredVote,
                    );
                    return isLiked;
                  },
            onDownvote: enabled
                ? (isLiked) async {
                    final state = await mutate((
                      upvote: false,
                      replace: !isLiked,
                    ));
                    if (state case MutationError(
                      :final error,
                      :final stackTrace,
                    )) {
                      _logger.warn(
                        'Comment vote failed',
                        {'comment': comment.id, 'upvote': false},
                        error,
                        stackTrace,
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          duration: shortSnackBarDuration,
                          content: Text(l10n.commentDownvoteFailed(comment.id)),
                        ),
                      );
                      return isLiked;
                    }
                    return !isLiked;
                  }
                : (isLiked) async {
                    guardWithLogin(
                      context: context,
                      callback: () {},
                      error: l10n.loginRequiredVote,
                    );
                    return isLiked;
                  },
          ),
        );
      },
    );
  }
}

class CommentVisibilityIndicator extends StatelessWidget {
  const CommentVisibilityIndicator({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    if (!comment.hidden) return const SizedBox();
    return Tooltip(
      message: AppLocalizations.of(context).commentHidden,
      child: Icon(
        Icons.visibility_off,
        size: smallIconSize(context),
        color: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

class CommentMenu extends StatelessWidget {
  const CommentMenu({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<VoidCallback>(
      icon: const Dimmed.interactive(child: Icon(Icons.more_vert)),
      onSelected: (value) => value(),
      itemBuilder: (context) => [
        if (client.identity.username == comment.creatorName)
          PopupMenuTile(
            title: l10n.menuEdit,
            icon: Icons.edit,
            value: () => guardWithLogin(
              context: context,
              callback: () => editComment(context: context, comment: comment),
              error: l10n.commentLoginRequiredEdit,
            ),
          ),
        PopupMenuTile(
          title: l10n.menuReply,
          icon: Icons.reply,
          value: () => guardWithLogin(
            context: context,
            callback: () => replyComment(context: context, comment: comment),
            error: l10n.commentLoginRequiredReply,
          ),
        ),
        PopupMenuTile(
          title: l10n.menuCopyId,
          icon: Icons.tag,
          value: () async {
            Share.clipboard(
              context,
              comment.id.toString(),
              message: l10n.commentCopiedId(comment.id),
            );
          },
        ),
        PopupMenuTile(
          title: l10n.menuReport,
          icon: Icons.report,
          value: () => guardWithLogin(
            context: context,
            callback: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CommentReportScreen(comment: comment),
              ),
            ),
            error: l10n.commentLoginRequiredReport,
          ),
        ),
      ],
    );
  }
}

class CommentWarnings extends StatelessWidget {
  const CommentWarnings({super.key, required this.comment});

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    WarningType? warning = comment.warning;
    if (warning == null) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(left: 24),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.warning_amber,
              size: smallIconSize(context),
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          Text(
            switch (warning) {
              WarningType.warning => AppLocalizations.of(
                context,
              ).warningUserWarned,
              WarningType.record => AppLocalizations.of(
                context,
              ).warningUserRecorded,
              WarningType.ban => AppLocalizations.of(context).warningUserBanned,
            },
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    );
  }
}
