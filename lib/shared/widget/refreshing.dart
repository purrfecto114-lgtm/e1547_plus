import 'dart:async';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sub/flutter_sub.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

final Logger _logger = Logger('Shared');

class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    super.key,
    required this.child,
    required FutureOr<Object?> Function() this.onRefresh,
  }) : onNotedRefresh = null;

  const PullToRefresh.noted({
    super.key,
    required this.child,
    required Future<Widget?> Function() onRefresh,
  }) : onNotedRefresh = onRefresh,
       onRefresh = null;

  final Widget child;
  final FutureOr<Object?> Function()? onRefresh;
  final Future<Widget?> Function()? onNotedRefresh;

  @override
  Widget build(BuildContext context) {
    return SubValue<ValueNotifier<Widget?>>(
      create: () => ValueNotifier(null),
      dispose: (value) => value.dispose(),
      builder: (context, note) => SubValue(
        create: () => RefreshController(),
        dispose: (controller) => controller.dispose(),
        builder: (context, refreshController) => SubEffect(
          effect: () {
            bool handler(KeyEvent event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.f5) {
                // The navigator keeps the routes below the top mounted,
                // and their handlers stay registered: without the route
                // check one F5 refreshed every list under the page on
                // top — offscreen animations and duplicate requests for
                // lists nobody is looking at.
                if (ModalRoute.of(context)?.isCurrent != true) {
                  return false;
                }
                refreshController.requestRefresh(
                  duration: const Duration(milliseconds: 100),
                );
                return true;
              }
              return false;
            }

            HardwareKeyboard.instance.addHandler(handler);
            return () => HardwareKeyboard.instance.removeHandler(handler);
          },
          keys: const [],
          child: SmartRefresher(
            controller: refreshController,
            onRefresh: () async {
              bool succeeded = true;
              try {
                if (onNotedRefresh case final noted?) {
                  final Widget? result = await noted();
                  // The refresh may outlive this element; a disposed note
                  // must not be written to.
                  if (!context.mounted) return;
                  note.value = result;
                } else if (onRefresh case final refresh?) {
                  // A void callback gives no verdict; a bool one is the
                  // honest outcome of the refresh (the offline verdicts
                  // fix), and the header must report it either way.
                  // Captured here: the noted-refresh path never needs
                  // localizations and its trees may not provide them.
                  final AppLocalizations l10n = AppLocalizations.of(context);
                  final Object? result = await refresh();
                  // The refresh may outlive this element; only a mounted
                  // tree can still read the note.
                  if (!context.mounted) return;
                  if (result == false) {
                    succeeded = false;
                    note.value = Text(l10n.refreshFailed);
                  } else if (result == true) {
                    note.value = Text(l10n.refreshCompleted);
                  }
                }
                if (note.value != null) {
                  await WidgetsBinding.instance.endOfFrame;
                  if (!context.mounted) return;
                }
                if (succeeded) {
                  refreshController.refreshCompleted();
                } else {
                  refreshController.refreshFailed();
                }
              } on Object catch (e, s) {
                _logger.warn('Refresh failed', null, e, s);
                // The refresh may outlive this element; only a mounted
                // tree can still read the note.
                if (context.mounted) {
                  note.value = Text(AppLocalizations.of(context).refreshFailed);
                }
                await WidgetsBinding.instance.endOfFrame;
                if (!context.mounted) return;
                refreshController.refreshFailed();
              }
            },
            header: HexagonRefreshHeader(note: note),
            child: child,
          ),
        ),
      ),
    );
  }
}

const double _refreshExtent = 64;

class HexagonRefreshHeader extends StatefulWidget {
  const HexagonRefreshHeader({super.key, this.note});

  final ValueListenable<Widget?>? note;

  @override
  State<HexagonRefreshHeader> createState() => _HexagonRefreshHeaderState();
}

class _HexagonRefreshHeaderState extends State<HexagonRefreshHeader> {
  final ValueNotifier<double> pull = ValueNotifier(0);

  @override
  void dispose() {
    pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Widget?>(
    valueListenable: widget.note ?? const AlwaysStoppedAnimation(null),
    builder: (context, note, child) => CustomHeader(
      height: _refreshExtent,
      completeDuration: Duration(milliseconds: note == null ? 600 : 1400),
      onOffsetChange: (offset) => pull.value = offset,
      builder: (context, status) => SizedBox(
        height: _refreshExtent,
        child: Center(
          child: switch (status) {
            RefreshStatus.completed ||
            RefreshStatus.failed when note != null => note,
            _ => ValueListenableBuilder<double>(
              valueListenable: pull,
              builder: (context, offset, child) => HexagonalLoadingIndicator(
                state: switch (status) {
                  RefreshStatus.refreshing => HexagonState.loading,
                  RefreshStatus.canRefresh ||
                  RefreshStatus.completed ||
                  RefreshStatus.failed => HexagonState.armed,
                  _ => HexagonState.tracing,
                },
                progress: (offset / _refreshExtent).clamp(0, 1),
              ),
            ),
          },
        ),
      ),
    ),
  );
}

class RefreshNote extends StatelessWidget {
  const RefreshNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: TextStyle(fontSize: 14, color: dimTextColor(context)));
}
