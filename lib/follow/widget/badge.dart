import 'package:e1547/client/client.dart';
import 'package:e1547/follow/follow.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Points at new follow content with a yellow dot.
///
/// While any follow still counts unseen posts, the dot rides on the
/// drawer button of the home page and on the subscriptions entry of
/// the drawer itself, telling the user where the new content collects
/// before they open either. The dot is yellow so it never reads as the
/// red one an available update wears: the two news sit side by side in
/// the drawer and the colors keep them apart at a glance.
class FollowUnseenDot extends StatelessWidget {
  const FollowUnseenDot({super.key, required this.child, this.color});

  final Widget child;

  /// The dot's color; defaults to the follows' yellow. The drawer
  /// button overrides it with the update's red when an update is the
  /// news that outranks the follows there.
  final Color? color;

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
                    color: color ?? Colors.amber,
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

/// The drawer button's menu icon wearing the combined news dot.
///
/// Two dots share this slot: an available update wears the red one the
/// about entry already wears, and the follows' unseen content wears the
/// yellow one the subscriptions entry wears. Red outranks yellow —
/// with both news at once the update, the rarer one, claims the
/// button, and the reader who checks the drawer finds both entries
/// dotted with their own colors.
class DrawerButtonNewsIcon extends StatelessWidget {
  const DrawerButtonNewsIcon({super.key});

  @override
  Widget build(BuildContext context) {
    // The nullable reads keep the button testable without the app's
    // own providers: outside a full app they answer null and the icon
    // falls back to the plain unseen dot.
    final beta = context.watch<Settings?>()?.updaterBeta.value ?? false;
    final query = context.watch<AppInfoClient?>()?.useNewVersions(beta: beta);
    if (query == null) {
      return const FollowUnseenDot(child: Icon(Icons.menu));
    }
    return QueryBuilder(
      query: query,
      builder: (context, state) => FollowUnseenDot(
        color: (state.data?.isNotEmpty ?? false)
            ? Theme.of(context).colorScheme.error
            : null,
        child: const Icon(Icons.menu),
      ),
    );
  }
}

/// The drawer button of the home page, wearing the news dot.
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
      icon: const DrawerButtonNewsIcon(),
      onPressed: () => Scaffold.of(context).openDrawer(),
    );
  }
}
