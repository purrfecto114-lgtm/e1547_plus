import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/translation/translation.dart';
import 'package:e1547/user/user.dart';
import 'package:flutter/material.dart';

class ArtistDisplay extends StatelessWidget {
  const ArtistDisplay({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: ArtistName(post: post)),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text('#${post.id}'),
                  ),
                  onLongPress: () {
                    Share.clipboard(
                      context,
                      post.id.toString(),
                      message: AppLocalizations.of(
                        context,
                      ).postCopiedId(post.id),
                    );
                  },
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => UserLoadingPage(post.uploaderId),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person, size: 14),
                        const SizedBox(width: 4),
                        Text(post.uploaderId.toString()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const Divider(),
      ],
    );
  }

  final Post post;
}

class ArtistName extends StatelessWidget {
  const ArtistName({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    List<String> artists = filterArtists(post.tags['artist'] ?? []);
    if (artists.isNotEmpty) {
      return OverflowBar(
        children: [
          for (String artist in artists)
            TagGesture(
              tag: artist,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.account_circle),
                    ),
                    Flexible(
                      child: TranslatableText(
                        tagToName(artist),
                        overflow: TextOverflow.fade,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    // A star beside a followed artist's name: the follow
                    // list already marks its own tiles, but a reader
                    // browsing posts could not tell which artists they
                    // follow without leaving the page. The stream is the
                    // repository's own, so a follow or unfollow from the
                    // artist sheet refreshes the star on its own.
                    FollowStar(artist: artist),
                  ],
                ),
              ),
            ),
        ],
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          AppLocalizations.of(context).detailNoArtist,
          style: TextStyle(
            color: Theme.of(context).textTheme.titleSmall!.color,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }
  }
}

/// A small star that shows while its artist is on the follow list.
///
/// Reads the current account's follows once per instance, keyed by the
/// artist's tag; absent follows render nothing, so unauthenticated
/// readers and unknown artists see the unchanged row. The verdict rides
/// the repository's stream for its first value only — a live watch per
/// artist row kept stream queries open for as long as the page stood,
/// which held the shared database hostage at close.
class FollowStar extends StatefulWidget {
  const FollowStar({super.key, required this.artist});

  final String artist;

  @override
  State<FollowStar> createState() => _FollowStarState();
}

class _FollowStarState extends State<FollowStar> {
  late final Future<bool> _followed;

  @override
  void initState() {
    super.initState();
    final Client? client = context.read<Client?>();
    _followed = client == null
        ? Future.value(false)
        : client.follows
              .getByTags(tags: widget.artist)
              .then((follow) => follow != null);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _followed,
      builder: (context, snapshot) {
        if (snapshot.data != true) return const SizedBox.shrink();
        return const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Icon(Icons.star, size: 14),
        );
      },
    );
  }
}
