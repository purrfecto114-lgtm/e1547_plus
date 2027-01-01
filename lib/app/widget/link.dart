import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

final Logger _logger = Logger('DeepLinks');

class AppLinkHandler extends StatefulWidget {
  const AppLinkHandler({
    super.key,
    required this.child,
    required this.navigatorKey,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<AppLinkHandler> createState() => _AppLinkHandlerState();
}

class _AppLinkHandlerState extends State<AppLinkHandler>
    with WidgetsBindingObserver {
  late AppLinks appLinks;
  StreamSubscription<Uri>? linkListener;
  final LinkDeduplicator deduplicator = LinkDeduplicator();
  String? _lastClipboardLink;
  bool _checkingClipboard = false;

  /// Handles a link from any entry point exactly once.
  ///
  /// The cold start link arrives through both the initial-link getter and
  /// the first stream subscription on Android; the deduplicator collapses
  /// that into one handling. [coldStart] links replace the route stack,
  /// hot links push onto it.
  Future<void> _dispatch(Uri? url, {bool coldStart = false}) async {
    if (url == null) return;
    // The lock covers the app; a link arriving under it must open
    // nothing behind it, and the browser must not open above it. The
    // link is dropped, not queued: whatever sent it can send it again
    // once the owner unlocks.
    if (appLocked.value) return;
    // Reserving before any await collapses duplicate deliveries of one
    // link into a single handling. The reservation is only committed
    // once the link was actually opened; a dispatch that fails rolls
    // it back, so the link is not swallowed for the rest of the
    // window.
    if (!deduplicator.check(url)) return;
    bool handled = false;
    try {
      // A link can arrive before the first frame attached the
      // navigator; its context only exists once built. Waiting for it
      // keeps a cold start link from being dropped when the first
      // frame was not enough.
      while (widget.navigatorKey.currentContext == null) {
        if (!mounted) return;
        await WidgetsBinding.instance.endOfFrame;
      }
      if (coldStart) {
        // The first route stays rooted, so backing out of the linked
        // page returns somewhere instead of leaving the app.
        widget.navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
      if (!const E621LinkParser().open(
        widget.navigatorKey.currentContext!,
        url.toString(),
      )) {
        await launch(url.toString());
      }
      handled = true;
    } finally {
      if (handled) {
        deduplicator.consume(url);
      } else {
        deduplicator.release(url);
      }
    }
  }

  Future<void> _checkClipboard() async {
    if (_checkingClipboard || !mounted || appLocked.value) return;
    _checkingClipboard = true;
    try {
      final navContext = widget.navigatorKey.currentContext;
      if (navContext == null || !navContext.mounted) return;
      final settings = navContext.read<Settings?>();
      if (settings != null && !settings.clipboardLinkDetection.value) return;
      // Reading the clipboard raises the iOS paste banner even when
      // nothing could come of it: without an account no link opens.
      if (navContext.read<Client?>() == null) return;

      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text != null && data!.text == lastAppCopiedText) return;
      final link = extractSupportedLink(data?.text);
      if (link == null || link == _lastClipboardLink || !mounted) return;
      _lastClipboardLink = link;

      final currentContext = widget.navigatorKey.currentContext;
      if (currentContext == null || !currentContext.mounted) return;
      if (currentContext.read<Client?>() == null) return;
      final l10n = AppLocalizations.of(currentContext);
      ScaffoldMessenger.maybeOf(currentContext)?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 6),
          content: Text(
            l10n.clipboardLinkDetected(link),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          action: SnackBarAction(
            label: l10n.actionOpen,
            onPressed: () {
              final ctx = widget.navigatorKey.currentContext;
              if (ctx != null && ctx.mounted) {
                const E621LinkParser().open(ctx, link);
              }
            },
          ),
        ),
      );
    } on Object {
      // Clipboard access can fail on restricted platforms; ignore quietly.
    } finally {
      _checkingClipboard = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkClipboard());
    }
  }

  /// Reports a link that no entry point could handle.
  ///
  /// Both the initial-link future and the stream listener route their
  /// failures here; the link itself is not logged, only the failure,
  /// and the listener stays subscribed for the next link.
  void _logLinkFailure(Object e, StackTrace s) {
    _logger.warn('Handling a deep link failed', null, e, s);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (PlatformCapabilities.hasDeepLinks) {
      appLinks = AppLinks();
      appLinks
          .getInitialLink()
          .then((url) => _dispatch(url, coldStart: true))
          .catchError(_logLinkFailure);
      linkListener = appLinks.uriLinkStream.listen(
        (url) => _dispatch(url).catchError(_logLinkFailure),
        onError: _logLinkFailure,
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkClipboard());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    linkListener?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
