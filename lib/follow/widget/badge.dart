import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/query/query.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Points at new follow content with a red dot.
///
/// While any follow still counts unseen posts, the dot rides on the
/// drawer button of the home page and on the subscriptions entry of
/// the drawer itself, telling the user where the new content collects
/// before they open either.
class FollowUnseenDot extends StatelessWidget {
  const FollowUnseenDot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final client = context.watch<Client>();
    return QueryBuilder(
      query: client.follows.useAll(),
      builder: (context, state) {
        final int unseen =
            state.data?.fold<int>(0, (a, b) => a + (b.unseen ?? 0)) ?? 0;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            if (unseen > 0)
              Positioned(
                top: -1,
                right: -1,
                child: Container(
                  key: const Key('FollowUnseenDot/Badge'),
                  height: 9,
                  width: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.error,
                    border: Border.fromBorderSide(
                      BorderSide(
                        color: Theme.of(context).scaffoldBackgroundColor,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The drawer button of the home page, wearing the unseen dot.
///
/// Replaces the automatic drawer button only where the drawer is the
/// path to the follows: the home section never shows a back button, so
/// the leading slot is the drawer's alone.
class FollowUnseenDrawerButton extends StatelessWidget {
  const FollowUnseenDrawerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
      icon: const FollowUnseenDot(child: Icon(Icons.menu)),
      onPressed: () => Scaffold.of(context).openDrawer(),
    );
  }
}
