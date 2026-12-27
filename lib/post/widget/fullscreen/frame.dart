import 'dart:async';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sub/flutter_sub.dart';

/// Notifies ancestor fullscreen galleries whether video anti-misclick lock is active.
class FullscreenLockNotification extends Notification {
  const FullscreenLockNotification(this.locked);

  final bool locked;
}

class PostFullscreenFrame extends StatefulWidget {
  const PostFullscreenFrame({
    super.key,
    required this.child,
    required this.post,
    this.drawer,
    this.endDrawer,
    this.floatingActionButton,
  });

  final Post post;
  final Widget child;
  final Widget? drawer;
  final Widget? endDrawer;
  final Widget? floatingActionButton;

  @override
  State<PostFullscreenFrame> createState() => _PostFullscreenFrameState();
}

class _PostFullscreenFrameState extends State<PostFullscreenFrame> {
  bool _locked = false;
  bool _lockIconVisible = false;
  Timer? _hideLockTimer;

  @override
  void dispose() {
    _hideLockTimer?.cancel();
    super.dispose();
  }

  void _scheduleHideLockIcon() {
    _hideLockTimer?.cancel();
    _hideLockTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && _locked) {
        setState(() => _lockIconVisible = false);
      }
    });
  }

  void _setLocked(BuildContext innerContext, bool locked, VideoPlayer? player) {
    final ScaffoldFrameController frame = ScaffoldFrame.of(innerContext);
    _hideLockTimer?.cancel();
    setState(() {
      _locked = locked;
      _lockIconVisible = true;
    });
    FullscreenLockNotification(locked).dispatch(innerContext);
    if (locked) {
      frame.toggleFrame(shown: false);
      _scheduleHideLockIcon();
    } else {
      frame.toggleFrame(shown: true);
      if (player?.state.playing ?? false) {
        frame.hideFrame(duration: const Duration(seconds: 2));
      }
    }
  }

  void _handleScreenTap(BuildContext innerContext, VideoPlayer? player) {
    if (_locked) {
      // a locked tap summons the lock icon together with the chrome:
      // playback controls stay reachable while swiping stays frozen
      final bool next = !_lockIconVisible;
      setState(() => _lockIconVisible = next);
      final ScaffoldFrameController controller = ScaffoldFrame.of(innerContext);
      if (next) {
        controller.toggleFrame(shown: true);
        if (player?.state.playing ?? false) {
          controller.hideFrame(duration: const Duration(seconds: 2));
        }
        _scheduleHideLockIcon();
      } else {
        _hideLockTimer?.cancel();
        controller.toggleFrame(shown: false);
      }
      return;
    }
    final ScaffoldFrameController controller = ScaffoldFrame.of(innerContext);
    controller.toggleFrame();
    if ((player?.state.playing ?? false) && controller.visible) {
      controller.hideFrame(duration: const Duration(seconds: 2));
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        appBarTheme: theme.appBarTheme.copyWith(
          systemOverlayStyle: theme.appBarTheme.systemOverlayStyle!.copyWith(
            statusBarIconBrightness: Brightness.light,
            statusBarColor: Colors.black26,
          ),
        ),
      ),
      child: ScaffoldFrame(
        controller: ScaffoldFrame.maybeOf(context),
        child: _SuppressBubbleWhileFrameHidden(
          child: ScaffoldFrameSystemUI(
            child: Builder(
              builder: (context) {
                VideoPlayer? player = widget.post.getVideo(context);
                final ScaffoldFrameController frame = ScaffoldFrame.of(context);
                return AdaptiveScaffold(
                  backgroundColor: Colors.transparent,
                  extendBodyBehindAppBar: true,
                  extendBody: true,
                  appBar: _locked
                      ? null
                      : ScaffoldFrameAppBar(
                          child: PostFullscreenAppBar(post: widget.post),
                        ),
                  drawer: _locked ? null : widget.drawer,
                  endDrawer: _locked ? null : widget.endDrawer,
                  bottomNavigationBar: player != null
                      ? DismissFade(
                          child: VideoBar(player: player, post: widget.post),
                        )
                      : null,
                  body: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTap: () => _handleScreenTap(context, player),
                    child: Stack(
                      fit: StackFit.passthrough,
                      alignment: Alignment.center,
                      children: [
                        Positioned.fill(
                          child: DismissFade(
                            child: ColoredBox(
                              color: Theme.of(context).scaffoldBackgroundColor,
                            ),
                          ),
                        ),
                        if (player != null)
                          SystemGestureScroll(
                            claimEdges: true,
                            child: DragToDismiss(
                              child: Stack(
                                fit: StackFit.passthrough,
                                alignment: Alignment.center,
                                children: [
                                  widget.child,
                                  DismissFade(
                                    child: VideoButton(player: player),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          widget.child,
                        if (player != null)
                          Positioned(
                            left: 16,
                            top: 16,
                            child: SafeArea(
                              child: SubListener(
                                listenable: frame,
                                builder: (context) {
                                  final bool showLock = _locked
                                      ? _lockIconVisible
                                      : frame.visible;
                                  return _LockToggleButton(
                                    locked: _locked,
                                    visible: showLock,
                                    onPressed: () =>
                                        _setLocked(context, !_locked, player),
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LockToggleButton extends StatelessWidget {
  const _LockToggleButton({
    required this.locked,
    required this.visible,
    required this.onPressed,
  });

  final bool locked;
  final bool visible;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 180),
        child: Material(
          color: const Color(0x99000000),
          shape: const CircleBorder(),
          child: IconButton(
            tooltip: locked ? l10n.videoUnlockTooltip : l10n.videoLockTooltip,
            color: Colors.white,
            icon: Icon(locked ? Icons.lock_rounded : Icons.lock_open_rounded),
            onPressed: onPressed,
          ),
        ),
      ),
    );
  }
}

class _SuppressBubbleWhileFrameHidden extends StatefulWidget {
  const _SuppressBubbleWhileFrameHidden({required this.child});

  final Widget child;

  @override
  State<_SuppressBubbleWhileFrameHidden> createState() =>
      _SuppressBubbleWhileFrameHiddenState();
}

class _SuppressBubbleWhileFrameHiddenState
    extends State<_SuppressBubbleWhileFrameHidden> {
  TasksController? _tasks;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tasks = context.read<TasksController?>();
  }

  @override
  void dispose() {
    final TasksController? tasks = _tasks;
    if (tasks != null && tasks.suppressBubble.value) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => tasks.suppressBubble.value = false,
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ScaffoldFrameController frame = ScaffoldFrame.of(context);
    return SubListener(
      listenable: frame,
      listener: () {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _tasks?.suppressBubble.value = !frame.visible;
        });
      },
      builder: (context) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _tasks?.suppressBubble.value = !frame.visible;
        });
        return widget.child;
      },
    );
  }
}
