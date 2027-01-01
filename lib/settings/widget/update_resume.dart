import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Updater');

/// Notices a verified update whose install never finished.
///
/// The system installer is its own surface: a stray back press or a
/// reboot dismisses it mid-install, and the app cannot see which of
/// the two happened. The pending record survives both; on startup and
/// on every return to the foreground the record speaks — a build that
/// already runs the update clears it, a missing file clears it, and a
/// file that is still there offers the install again, no download
/// asked.
class UpdateResumeNotice extends StatefulWidget {
  const UpdateResumeNotice({super.key, required this.child});

  final Widget child;

  @override
  State<UpdateResumeNotice> createState() => _UpdateResumeNoticeState();
}

class _UpdateResumeNoticeState extends State<UpdateResumeNotice> {
  AppLifecycleListener? _lifecycle;
  UpdateInstaller? _installer;

  @override
  void initState() {
    super.initState();
    // The reminder reads the messenger, which needs a mounted frame:
    // the startup check rides the first frame, the resume one rides
    // the lifecycle as it always did.
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    _lifecycle = AppLifecycleListener(onShow: _check);
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _installer?.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final Settings settings = context.read<Settings>();
    final PendingInstall? pending = PendingInstall.decode(
      settings.pendingInstall.value,
    );
    if (pending == null) return;
    // The update that already runs clears its own record: the build
    // number moved past the one that downloaded the file.
    if (int.parse(AppInfo.instance.buildNumber) >= pending.build) {
      settings.pendingInstall.value = null;
      return;
    }
    // The record names bytes the file must still prove — the same
    // proof a fresh download carries. A file that drifted since
    // (edited, swapped, truncated) clears the record instead of
    // installing, and a gone file is only the plainest way to drift.
    final installer = _installer ??= UpdateInstaller();
    if (!await installer.verifiesRecord(pending)) {
      settings.pendingInstall.value = null;
      return;
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.updaterPendingTitle),
        duration: const Duration(seconds: 10),
        action: SnackBarAction(
          label: l10n.updaterPendingAction,
          onPressed: () async {
            try {
              await installer.install(pending.path);
            } on Object catch (e, s) {
              // The platform refused; the record stays, so the next
              // reminder offers the install again.
              _logger.warn(
                'Update install failed',
                {'asset': pending.asset, 'build': pending.build},
                e,
                s,
              );
              if (!mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              messenger.clearSnackBars();
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.updaterErrorInstall)),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
