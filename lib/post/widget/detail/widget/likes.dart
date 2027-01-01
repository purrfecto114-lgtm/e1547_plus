import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:like_button/like_button.dart';

final Logger _logger = Logger('PostLikes');

class LikeDisplay extends StatelessWidget {
  const LikeDisplay({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MutationBuilder(
              mutation: client.posts.useVote(id: post.id),
              builder: (context, state, mutate) {
                final bool enabled = client.hasLogin && !state.isLoading;
                final failure = voteFailure(context);
                final l10n = AppLocalizations.of(context);
                return VoteDisplay(
                  vote: post.vote,
                  score: post.score,
                  // An anonymous reader's tap is not silence: the vote
                  // needs an account, and the reader learns so with a
                  // way to pick one instead of a button that does
                  // nothing.
                  onUpvote: enabled
                      ? (isLiked) async {
                          final state = await mutate((
                            upvote: true,
                            replace: !isLiked,
                          ));
                          if (state.isError) {
                            _logger.warn('Vote failed', {
                              'post_id': post.id,
                              'upvote': true,
                            }, state.error);
                            showVoteFailed(failure, post.id, upvote: true);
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
                  onDownvote: enabled
                      ? (isLiked) async {
                          final state = await mutate((
                            upvote: false,
                            replace: !isLiked,
                          ));
                          if (state.isError) {
                            _logger.warn('Vote failed', {
                              'post_id': post.id,
                              'upvote': false,
                            }, state.error);
                            showVoteFailed(failure, post.id, upvote: false);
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
                );
              },
            ),
            // The favorite keeps the tile layout: the heart is the
            // button and the count sits beside it, so the two never
            // read as two hearts.
            if (client.hasLogin)
              Row(
                children: [
                  FavoriteButton(post: post),
                  const SizedBox(width: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(post.favCount.toString()),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    // An anonymous reader still learns what the heart
                    // needs: the tap answers with the login hint the
                    // vote buttons give, not silence.
                    child: Tooltip(
                      message: AppLocalizations.of(context).taskActionFavorite,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: IconButton(
                          // The picture stays small, but the finger
                          // target carries Material's minimum.
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () => guardWithLogin(
                            context: context,
                            callback: () {},
                            error: AppLocalizations.of(
                              context,
                            ).loginRequiredFavorite,
                          ),
                          icon: Icon(
                            Icons.favorite,
                            color: post.isFavorited
                                ? Colors.pinkAccent
                                : IconTheme.of(context).color,
                          ),
                        ),
                      ),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(post.favCount.toString()),
                  ),
                ],
              ),
          ],
        ),
        const Divider(),
      ],
    );
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    final settings = context.read<Settings>();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);

    final addMutation = client.posts.useAddFavorite();
    final removeMutation = client.posts.useRemoveFavorite();
    return MutationBuilder(
      mutation: post.isFavorited ? removeMutation : addMutation,
      builder: (context, state, mutate) {
        return Tooltip(
          // Reuses the task action names, which match the action of
          // this button, since no dedicated tooltip key exists.
          message: post.isFavorited
              ? l10n.taskActionUnfavorite
              : l10n.taskActionFavorite,
          child: LikeButton(
            isLiked: post.isFavorited,
            circleColor: const CircleColor(start: Colors.pink, end: Colors.red),
            bubblesColor: const BubblesColor(
              dotPrimaryColor: Colors.pink,
              dotSecondaryColor: Colors.red,
            ),
            likeBuilder: (isLiked) => Icon(
              Icons.favorite,
              color: isLiked ? Colors.pinkAccent : IconTheme.of(context).color,
            ),
            onTap: state.isLoading
                ? null
                : (isLiked) async {
                    // cached_query swallows failures into the returned
                    // state, so the outcome has to be checked instead
                    // of caught.
                    final state = await mutate(post.id);
                    if (state.isError) {
                      _logger.warn('Favorite change failed', {
                        'post_id': post.id,
                        'add': !isLiked,
                      }, state.error);
                      messenger.showSnackBar(
                        SnackBar(
                          duration: shortSnackBarDuration,
                          content: Text(
                            isLiked
                                ? l10n.postRemoveFavoriteFailed(post.id)
                                : l10n.postAddFavoriteFailed(post.id),
                          ),
                        ),
                      );
                      return isLiked;
                    }
                    if (!isLiked && settings.upvoteFavs.value) {
                      // upvote is best-effort once the favorite
                      // succeeded, its failure stays silent by design
                      await client.posts.useVote(id: post.id).mutate((
                        upvote: true,
                        replace: true,
                      ));
                    }
                    return !isLiked;
                  },
          ),
        );
      },
    );
  }
}
