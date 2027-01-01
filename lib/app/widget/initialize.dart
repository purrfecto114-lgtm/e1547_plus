import 'dart:async';

import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sub/flutter_sub.dart';

final Logger _logger = Logger('AppInit');

typedef _AppInitData = ({
  Logs logs,
  AppStorage storage,
  Future<void> Function() dispose,
});

class AppInit extends StatefulWidget {
  const AppInit({super.key, required this.child});

  final Widget child;

  static AppInitState of(BuildContext context) =>
      context.findAncestorStateOfType<AppInitState>()!;
  static AppInitState? maybeOf(BuildContext context) =>
      context.findAncestorStateOfType<AppInitState>();

  @override
  State<AppInit> createState() => AppInitState();
}

class AppInitState extends State<AppInit> with WidgetsBindingObserver {
  Key _key = UniqueKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // ios only applies the backup exclusion to files that exist when the
    // flag is set, so a database sidecar written or an import swapped in
    // since the last sweep is covered the next time the app comes back.
    if (state == AppLifecycleState.resumed) {
      unawaited(excludeDatabaseFromBackup());
      unawaited(excludePreferencesFromBackup());
    }
  }

  void reinitialize() => setState(() => _key = UniqueKey());

  Future<_AppInitData> _init() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await DateFormatting.ensureInitialized();
    await initializeAppInfo();
    final logs = await initializeLogger();
    // From here on a failure is reported through the logger that just
    // opened, naming the step that failed; the error screen only says that
    // initialization failed. The error is rethrown so that screen still
    // appears.
    String step = 'proxy';
    try {
      // The first client picks its http adapter from the android system
      // proxy, so it is resolved here, before the provider tree builds.
      await resolveSystemProxy();
      step = 'storage';
      final storage = await initializeAppStorage();
      step = 'onboarding';
      await backfillOnboardingSeen(storage);
      step = 'backup';
      // Re-applied on every launch and on every return to the foreground,
      // so a database imported, renamed, or given a new sidecar after the
      // last check is covered too; the preferences plist (the pin hash)
      // joins it for the same reason.
      await excludeDatabaseFromBackup();
      await excludePreferencesFromBackup();
      step = 'video';
      unawaited(initializeBackgroundTasks());
      VideoService.ensureInitialized();
      return (
        logs: logs,
        storage: storage,
        // Both closes start whatever the other one does, as they did before
        // this callback could fail; the first failure is what gets reported.
        dispose: () => Future.wait<void>([logs.close(), storage.close()]),
      );
    } on Object catch (e, s) {
      _logger.warn('App initialization failed', {'step': step}, e, s);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SubFuture<_AppInitData>(
      create: _init,
      keys: [_key],
      dispose: (future) => future.then((data) async {
        try {
          await data.dispose();
        } on Object catch (e, s) {
          _logger.error('Closing app resources failed', null, e, s);
        }
      }).ignore(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return MaterialApp(
            key: const Key('loading'),
            theme: AppTheme.dark.data,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AppIcon(radius: 64),
                        if (snapshot.error != null) ...[
                          const SizedBox(height: 16),
                          Text(AppLocalizations.of(context).failedToInitialize),
                          if (kDebugMode) ...[
                            const SizedBox(height: 8),
                            Text(snapshot.error.toString()),
                          ],
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: reinitialize,
                            icon: const Icon(Icons.refresh),
                            label: Text(
                              AppLocalizations.of(context).actionTryAgain,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        final (:logs, :storage, dispose: _) = snapshot.data!;
        return MultiProvider(
          providers: [
            Provider.value(value: logs),
            Provider.value(value: storage),
            ChangeNotifierProvider(create: (context) => LogErrors(logs)),
          ],
          child: widget.child,
        );
      },
    );
  }
}
