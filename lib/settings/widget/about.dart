import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show DioException, DioExceptionType;
import 'package:e1547/app/app.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/topic/topic.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

final Logger _logger = Logger('Updater');

/// The leading icon of an about row.
///
/// Brand glyphs (GitHub, Discord, Google Play) and solid ones (the
/// envelope) visually outweigh the regular set and fill their box
/// unevenly, so every icon sits centered in the same fixed column and
/// the brands step down a notch — the icon column then reads as one
/// straight line, and every row's title starts at the same x.
Widget aboutIcon(FaIconData icon, {bool compact = false}) => SizedBox(
  width: 24,
  child: Center(child: FaIcon(icon, size: compact ? 20 : 22)),
);

/// Re-runs the about page's own queries and reports their outcomes:
/// a null return tells the header nothing, so an offline refresh
/// completed as if it had succeeded. The queries' own outcomes are the
/// refresh's outcome.
Future<bool> _revalidateAll({
  Query<List<AppVersion>>? versions,
  Query<List<Donor>>? bundledDonors,
  Query<List<Donor>>? donors,
}) async {
  final results = await Future.wait([
    ?versions?.revalidate(),
    ?bundledDonors?.revalidate(),
    ?donors?.revalidate(),
  ]);
  return results.every((success) => success);
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final client = context.watch<AppInfoClient?>();
    final beta = context.watch<Settings>().updaterBeta.value;
    final versions = client?.useNewVersions(beta: beta);
    final bundledDonors = client?.useBundledDonors();
    final donors = client?.useDonors();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const TransparentAppBar(child: DefaultAppBar()),
      body: LimitedWidthLayout.builder(
        builder: (context) => PullToRefresh(
          onRefresh: () async {
            // The pull is an explicit ask: the debug guard's silent
            // skip must not read as a completed check.
            explicitVersionCheck.value = true;
            try {
              return await _revalidateAll(
                versions: versions,
                bundledDonors: bundledDonors,
                donors: donors,
              );
            } finally {
              explicitVersionCheck.value = false;
            }
          },
          child: ListView(
            padding: LimitedWidthLayout.of(context).padding,
            children: [
              const SizedBox(height: 100),
              const DevOptionEnabler(child: AboutLogo()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Card(
                  child: Column(
                    children: [
                      if (PlatformCapabilities.isExperimental)
                        const AboutExperimental(),
                      AboutVersion(newVersions: versions),
                      const AboutLinks(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Card(
                  child: AboutDonations(
                    bundledDonors: bundledDonors,
                    donors: donors,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class DevOptionEnabler extends StatefulWidget {
  const DevOptionEnabler({super.key, required this.child});

  final Widget child;

  @override
  State<DevOptionEnabler> createState() => _DevOptionEnablerState();
}

class _DevOptionEnablerState extends State<DevOptionEnabler> {
  int taps = 0;
  Timer? reset;

  @override
  void dispose() {
    reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final messenger = ScaffoldMessenger.of(context);
        reset?.cancel();
        setState(() => taps++);
        if (taps == 7) {
          messenger.clearSnackBars();
          messenger.showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(AppLocalizations.of(context).developerUnlocked),
            ),
          );
          context.read<Settings>().showDev.value = true;
          taps = 0;
        }
        reset = Timer(const Duration(seconds: 2), () {
          if (!mounted) return;
          setState(() => taps = 0);
        });
      },
      child: widget.child,
    );
  }
}

class AboutLogo extends StatelessWidget {
  const AboutLogo({super.key});

  @override
  Widget build(BuildContext context) {
    AppInfo appInfo = AppInfo.instance;
    return SizedBox(
      height: 300,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppIcon(radius: 64),
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 12),
              child: Text(
                appInfo.appName,
                style: const TextStyle(fontSize: 22),
              ),
            ),
            // Tapping the version opens a diagnostics page with system and
            // app parameters for bug reports, plus a quick copy button.
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const DiagnosticsPage(),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Balance the trailing chevron (4 + 18) so the version
                    // label stays optically centered beneath the app name.
                    const SizedBox(width: 22),
                    Text(appInfo.version, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 4),
                    const Icon(Icons.chevron_right, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AboutExperimental extends StatelessWidget {
  const AboutExperimental({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: FaIcon(
            FontAwesomeIcons.triangleExclamation,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(AppLocalizations.of(context).aboutExperimentalPlatform),
          subtitle: Text(AppLocalizations.of(context).aboutExperimentalBody),
        ),
        const Divider(),
      ],
    );
  }
}

class AboutVersion extends StatefulWidget {
  const AboutVersion({super.key, required this.newVersions});

  final Query<List<AppVersion>>? newVersions;

  @override
  State<AboutVersion> createState() => _AboutVersionState();
}

class _AboutVersionState extends State<AboutVersion> {
  void openGithub() {
    AppInfoClient? updater = context.read<AppInfoClient?>();
    if (updater == null) return;
    launch(updater.latestReleaseUrl());
  }

  @override
  Widget build(BuildContext context) {
    Widget changesDialog(
      BuildContext dialogContext,
      List<AppVersion> versions,
    ) {
      // Every callback below uses the dialog's own context: capturing the
      // page context here left [popDialog] looking at the settings route,
      // whose [ModalRoute.isCurrent] is false while the dialog is open,
      // which silently swallowed the cancel press.
      return AlertDialog(
        title: Text(AppInfo.instance.appName),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 400),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(dialogContext).updaterNewerHeader,
                  style: TextStyle(color: dimTextColor(dialogContext, 0.5)),
                ),
                ...versions
                    .map(
                      (release) => [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '${release.name} (${release.version})',
                            style: Theme.of(dialogContext).textTheme.titleLarge,
                          ),
                        ),
                        ..._changelogEntries(dialogContext, release),
                      ],
                    )
                    .reduce((a, b) => [...a, ...b]),
                // The package's size names what the download button
                // costs: the universal apk is twice the arm64 one, and
                // a reader on a metered connection deserves to know
                // before the button starts spending it.
                Builder(
                  builder: (context) {
                    final installer = UpdateInstaller();
                    final asset = installer.pickAsset(versions.first.assets);
                    installer.dispose();
                    if (asset == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        AppLocalizations.of(
                          dialogContext,
                        ).updaterDownloadSize(formatByteSize(asset.size)),
                        style: TextStyle(
                          color: dimTextColor(dialogContext, 0.5),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => popDialog(dialogContext),
            child: Text(AppLocalizations.of(dialogContext).actionCancel),
          ),
          TextButton(
            onPressed: () {
              final installer = UpdateInstaller();
              final asset = installer.pickAsset(versions.first.assets);
              if (!installer.canInstallInApp ||
                  asset == null ||
                  asset.digest?.isNotEmpty != true ||
                  asset.url.isEmpty ||
                  asset.size <= 0) {
                installer.dispose();
                openGithub();
                return;
              }
              // The page's context outlives this dialog; the dialog's
              // own context dies with the pop below, and opening the
              // next dialog through it races the route's teardown.
              final pageContext = context;
              popDialog(dialogContext);
              showDialog(
                context: pageContext,
                barrierDismissible: false,
                builder: (_) =>
                    UpdateFlowDialog(installer: installer, asset: asset),
              );
            },
            child: Text(AppLocalizations.of(dialogContext).actionDownload),
          ),
        ],
      );
    }

    Widget tile(QueryState<List<AppVersion>>? state) {
      final List<AppVersion>? data = state?.data;
      String message;
      Widget icon;
      VoidCallback? onTap;
      if (data == null && (state?.isLoading ?? true)) {
        message = AppLocalizations.of(context).updaterFetching;
        icon = aboutIcon(FontAwesomeIcons.clockRotateLeft);
      } else if (data == null) {
        // A failed check stays on its own tile: the reader taps again
        // to retry, and only the tile's own subtitle explains the
        // failure — jumping straight to the browser hides whether the
        // next attempt would have worked.
        message = AppLocalizations.of(context).updaterCheckFailed;
        onTap = () async {
          explicitVersionCheck.value = true;
          try {
            await widget.newVersions?.revalidate();
          } finally {
            explicitVersionCheck.value = false;
          }
        };
        icon = aboutIcon(FontAwesomeIcons.circleExclamation);
      } else if (data.isEmpty) {
        message = AppLocalizations.of(context).updaterNewest;
        onTap = () async {
          explicitVersionCheck.value = true;
          try {
            await widget.newVersions?.revalidate();
          } finally {
            explicitVersionCheck.value = false;
          }
        };
        icon = aboutIcon(FontAwesomeIcons.clockRotateLeft);
      } else {
        message = AppLocalizations.of(
          context,
        ).updaterNewer(data.first.version.toString());
        onTap = () => showDialog(
          context: context,
          builder: (dialogContext) => changesDialog(dialogContext, data),
        );
        icon = aboutIcon(FontAwesomeIcons.download);
      }

      return Column(
        children: [
          Stack(
            fit: StackFit.passthrough,
            children: [
              ListTile(
                leading: icon,
                title: Text(AppLocalizations.of(context).aboutVersion),
                subtitle: Text(message),
                onTap: onTap,
              ),
              if (data?.isNotEmpty ?? false)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
          const Divider(),
        ],
      );
    }

    final query = widget.newVersions;
    if (query == null) return tile(null);
    return QueryBuilder(query: query, builder: (context, state) => tile(state));
  }
}

class AboutLinks extends StatelessWidget {
  const AboutLinks({super.key});

  @override
  Widget build(BuildContext context) {
    AppInfo appInfo = AppInfo.instance;

    Widget linkListTile({
      Widget? leading,
      required Widget title,
      required String link,
      String? extra,
      Widget? subtitle,
    }) {
      return ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle ?? Text(extra ?? link),
        onTap: () => launch(link + (extra ?? '')),
      );
    }

    return Column(
      children: [
        linkListTile(
          leading: aboutIcon(FontAwesomeIcons.github, compact: true),
          title: Text(AppLocalizations.of(context).aboutGitHub),
          link: 'https://github.com/',
          extra: appInfo.github,
        ),
        linkListTile(
          leading: aboutIcon(FontAwesomeIcons.bug),
          title: Text(AppLocalizations.of(context).aboutIssues),
          link: 'https://github.com/',
          extra: '${appInfo.github}/issues',
        ),
        linkListTile(
          leading: aboutIcon(FontAwesomeIcons.codeFork),
          title: Text(AppLocalizations.of(context).aboutUpstream),
          subtitle: Text(AppLocalizations.of(context).aboutUpstreamBody),
          link: 'https://github.com/',
          extra: 'clragon/e1547',
        ),
        linkListTile(
          leading: aboutIcon(FontAwesomeIcons.discord, compact: true),
          title: Text(AppLocalizations.of(context).aboutDiscord),
          link: 'https://discord.gg/',
          extra: appInfo.discord,
        ),
        if (appInfo.forumTopicId != null)
          ListTile(
            leading: aboutIcon(FontAwesomeIcons.comments),
            title: Text(AppLocalizations.of(context).aboutForum),
            subtitle: Text(
              AppLocalizations.of(
                context,
              ).aboutForumTopic(appInfo.forumTopicId!),
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => TopicLoadingPage(appInfo.forumTopicId!),
              ),
            ),
          ),
        if (appInfo.website != null)
          linkListTile(
            leading: aboutIcon(FontAwesomeIcons.house),
            title: Text(AppLocalizations.of(context).aboutWebsite),
            link: 'https://',
            extra: appInfo.website,
          ),
        if (appInfo.kofi != null &&
            ![
              Source.IS_INSTALLED_FROM_PLAY_STORE,
              Source.IS_INSTALLED_FROM_APP_STORE,
            ].contains(appInfo.source))
          linkListTile(
            leading: aboutIcon(FontAwesomeIcons.mugSaucer),
            title: Text(AppLocalizations.of(context).aboutKofi),
            link: 'https://ko-fi.com/',
            extra: appInfo.kofi,
          ),
        if (appInfo.email != null)
          linkListTile(
            leading: aboutIcon(FontAwesomeIcons.solidEnvelope, compact: true),
            title: Text(AppLocalizations.of(context).aboutEmail),
            link: 'mailto:',
            extra: appInfo.email,
          ),
        const Divider(),
        linkListTile(
          leading: aboutIcon(FontAwesomeIcons.googlePlay, compact: true),
          title: Text(AppLocalizations.of(context).aboutPlaystore),
          link: Platform.isAndroid
              ? 'https://play.google.com/store/apps/details?id='
              : 'https://play.google.com/store/search?q=',
          extra: AppInfo.instance.packageName,
        ),
      ],
    );
  }
}

class AboutDonations extends StatelessWidget {
  const AboutDonations({super.key, this.bundledDonors, this.donors});

  final Query<List<Donor>>? bundledDonors;
  final Query<List<Donor>>? donors;

  @override
  Widget build(BuildContext context) {
    Widget section(
      QueryState<List<Donor>>? assetDonations,
      QueryState<List<Donor>>? githubDonations,
    ) {
      List<Donor>? donors = githubDonations?.data ?? assetDonations?.data;

      if ((githubDonations?.isError ?? false) &&
          (assetDonations?.isError ?? false)) {
        return IconMessage(
          icon: const Icon(Icons.warning_amber),
          title: Text(AppLocalizations.of(context).aboutDonorsFailed),
        );
      }

      if (donors?.isEmpty ?? false) {
        return const SizedBox();
      }

      return Column(
        children: [
          ListTile(
            title: Text(AppLocalizations.of(context).aboutDonors),
            leading: aboutIcon(FontAwesomeIcons.handHoldingHeart),
            subtitle: Text(AppLocalizations.of(context).aboutDonorsThanks),
          ),
          const Divider(),
          const SizedBox(height: 8),
          if (donors == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: HexagonalLoadingIndicator(),
              ),
            )
          else if (donors.isEmpty)
            // I dont like whining about no donors
            ListTile(
              title: Text(AppLocalizations.of(context).aboutNoDonors),
              leading: aboutIcon(FontAwesomeIcons.heartCrack),
            )
          else
            Donors(donors: donors),
        ],
      );
    }

    final bundled = bundledDonors;
    final remote = donors;
    if (bundled == null || remote == null) return section(null, null);
    return QueryBuilder(
      query: bundled,
      builder: (context, assetDonations) => QueryBuilder(
        query: remote,
        builder: (context, githubDonations) =>
            section(assetDonations, githubDonations),
      ),
    );
  }
}

class DrawerUpdateIcon extends StatelessWidget {
  const DrawerUpdateIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final beta = context.watch<Settings>().updaterBeta.value;
    final query = context.watch<AppInfoClient?>()?.useNewVersions(beta: beta);
    if (query == null) return const Icon(Icons.info);
    return QueryBuilder(
      query: query,
      builder: (context, state) {
        if (state.data?.isNotEmpty ?? false) {
          return Stack(
            children: [
              const Icon(Icons.update),
              Positioned(
                bottom: 0,
                left: 0,
                child: Container(
                  height: 10,
                  width: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            ],
          );
        } else {
          return const Icon(Icons.info);
        }
      },
    );
  }
}

/// The changelog entries a release shows in the update dialog.
///
/// Long release bodies stop at [changelogPreviewLimit]; the trailing
/// ellipsis opens the release page, which carries the full text.
List<Widget> _changelogEntries(BuildContext context, AppVersion release) {
  final (String preview, bool truncated) = changelogPreview(
    release.description,
  );
  return [
    Text(preview),
    if (truncated)
      GestureDetector(
        onTap: () => launch(release.releaseUrl()),
        child: Text(
          '…',
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
      ),
  ];
}

/// Names the cause of a failed update download for the log.
///
/// The download exceptions carry their cause in prose, the same way the
/// flow dialog's `_describeError` tells a digest mismatch apart; the
/// installer folds file system errors into them, keeping only the
/// platform's message.
String _failureReason(Object error) {
  if (error is UpdateDownloadException) {
    final message = error.message;
    if (message.contains('digest')) return 'digest';
    if (message.contains('size') ||
        message.contains('larger') ||
        message.contains('incomplete')) {
      return 'size';
    }
    return 'disk';
  }
  if (error is DioException) return 'network';
  return 'other';
}

/// Walks an in-app update from download to install.
///
/// Shows the download progress, reports a failed or tampered download
/// (the sha256 never matches what GitHub served), and hands the
/// verified file to the platform install flow when the user presses
/// install. iOS and store installs never reach this dialog — their
/// update button keeps opening the browser or the store page.
class UpdateFlowDialog extends StatefulWidget {
  const UpdateFlowDialog({
    super.key,
    required this.installer,
    required this.asset,
  });

  final UpdateInstaller installer;
  final AppAsset asset;

  @override
  State<UpdateFlowDialog> createState() => _UpdateFlowDialogState();
}

class _UpdateFlowDialogState extends State<UpdateFlowDialog> {
  double? _progress;
  int _received = 0;
  int _speed = 0;
  String? _error;
  String? _errorDetail;
  String? _downloaded;
  bool _installing = false;

  /// Whether the error on screen came from the install step, not the
  /// download: the downloaded file survives an install failure, so
  /// that state offers a retry of the install itself alongside the
  /// plain re-download, whose first act is deleting the file.
  bool _installFailed = false;

  @override
  void initState() {
    super.initState();
    _download();
  }

  @override
  void dispose() {
    // The dialog owns its installer: the dio it holds must not
    // outlive the route it was built for.
    widget.installer.dispose();
    super.dispose();
  }

  /// Maps an exception of the download or install path onto a message
  /// a reader can act on, with the technical detail kept for the
  /// tooltip.
  ///
  /// The raw errors name their cause in English developer terms
  /// ("the asset digest does not match"); the interface speaks the
  /// reader's language and says what to do about it.
  (String, String?) _describeError(Object error) {
    final l10n = AppLocalizations.of(context);
    switch (error) {
      case UpdateDownloadException _:
        if (error.message.contains('digest')) {
          return (l10n.updaterErrorDigest, null);
        }
        return (l10n.updaterErrorDownload, error.message);
      case InstallException _:
        final detail = error.cause?.toString();
        // The android channel's codes name what the platform refused;
        // the platform's own exception carries them.
        if (detail?.contains('signature_mismatch') ?? false) {
          return (l10n.updaterErrorSignature, null);
        }
        if (detail?.contains('no_installer') ?? false) {
          return (l10n.updaterErrorNoInstaller, null);
        }
        if (detail?.contains('file_missing') ?? false) {
          return (l10n.updaterErrorFileMissing, null);
        }
        return (l10n.updaterErrorInstall, detail ?? error.message);
      default:
        return (l10n.updaterErrorNetwork, error.toString());
    }
  }

  Future<void> _download() async {
    setState(() {
      _error = null;
      _errorDetail = null;
      _downloaded = null;
      _progress = null;
      _received = 0;
      _speed = 0;
    });
    var windowStart = DateTime.now();
    var windowReceived = 0;
    try {
      // The install may have died half-done last time and left the
      // verified file on disk. When its bytes still prove themselves,
      // the expensive part — the download — is already paid for.
      final reused = await widget.installer.reuseExisting(widget.asset);
      if (reused != null) {
        if (mounted) setState(() => _downloaded = reused);
        return;
      }
      final path = await widget.installer.download(widget.asset, (
        received,
        total,
      ) {
        if (!mounted || total <= 0) return;
        // The speed rides a one-second window: a per-chunk division
        // jumps with every packet, and a whole-download average says
        // nothing about a connection that just recovered.
        final now = DateTime.now();
        if (now.difference(windowStart).inMilliseconds >= 1000) {
          setState(() {
            _speed =
                ((received - windowReceived) *
                        1000 /
                        now.difference(windowStart).inMilliseconds)
                    .round();
          });
          windowStart = now;
          windowReceived = received;
        }
        setState(() {
          // Show completion only after the installer has verified the file.
          _progress = (received / total).clamp(0.0, 0.99);
          _received = received;
        });
      });
      if (mounted) setState(() => _downloaded = path);
    } on Object catch (e, s) {
      // A dismissed dialog cancels its own download; that is no failure.
      final cancelled = e is DioException && e.type == DioExceptionType.cancel;
      if (!cancelled) {
        final reason = _failureReason(e);
        final attributes = {'asset': widget.asset.name, 'reason': reason};
        // A digest mismatch means the bytes that arrived are not the
        // bytes GitHub served: tampering or a broken mirror, not a flaky
        // connection, and worth more than a warning.
        if (reason == 'digest') {
          _logger.error('Update download failed', attributes, e, s);
        } else {
          _logger.warn('Update download failed', attributes, e, s);
        }
      }
      if (mounted) {
        final (message, detail) = _describeError(e);
        setState(() {
          _error = message;
          _errorDetail = detail;
        });
      }
    }
  }

  Future<void> _install() async {
    // A build number that is not a number (a packaging mistake) cannot
    // order the pending record against the next build; the install
    // itself is not affected, so no record is kept for it.
    final rawBuild = AppInfo.instance.buildNumber;
    final build = int.tryParse(rawBuild);
    if (build == null) {
      _logger.warn('Update build number invalid', {'build': rawBuild});
    }
    setState(() {
      _installFailed = false;
      _installing = true;
    });
    try {
      // The install handoff is where an update can die half-done: the
      // system installer is its own surface the user can dismiss. The
      // record is what lets the app notice, remind and offer the
      // install again without touching the network.
      context.read<Settings>().pendingInstall.value = build == null
          ? null
          : PendingInstall(
              path: _downloaded!,
              build: build,
              digest: widget.asset.digest,
              size: widget.asset.size,
            ).encode();
      await widget.installer.install(_downloaded!);
      // The platform flow took over: android shows its own package
      // installer, the desktop its own handler. The dialog says so
      // and closes on its own — a dialog that sits silent while the
      // system installer waits behind it reads as if nothing happened.
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        final l10n = AppLocalizations.of(context);
        popDialog(context);
        messenger.clearSnackBars();
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.updaterInstallHandedOver)),
        );
      }
    } on Object catch (e, s) {
      _logger.warn(
        'Update install failed',
        {'asset': widget.asset.name, 'build': rawBuild},
        e,
        s,
      );
      if (mounted) {
        // The platform refused the file: a record left behind would
        // re-offer the same refusal on every resume. The dialog's own
        // error state offers its retry, which re-proves the download.
        context.read<Settings>().pendingInstall.value = null;
        final (message, detail) = _describeError(e);
        setState(() {
          _installing = false;
          _installFailed = true;
          _error = message;
          _errorDetail = detail;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.updaterDownloadTitle),
      content: SingleChildScrollView(
        // A network error's technical detail can run lines long; the
        // dialog scrolls instead of stretching past the screen.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              if (_errorDetail != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _errorDetail!,
                    style: TextStyle(
                      color: dimTextColor(context, 0.5),
                      fontSize: 12,
                    ),
                  ),
                ),
            ] else if (_installing) ...[
              // The installer hands over to the system flow, which the
              // app cannot observe: an indeterminate line is the honest
              // signal that the app is doing its part and the rest is
              // out of its hands.
              Text(l10n.updaterInstalling),
              const SizedBox(height: 12),
              const LinearProgressIndicator(minHeight: 6, color: primarySwatch),
            ] else if (_downloaded != null) ...[
              Text(l10n.updaterDownloadDone),
            ] else ...[
              Text(l10n.updaterDownloading),
              const SizedBox(height: 12),
              // The bar wears the brand amber on a track the theme's
              // own surface keeps visible: on the dark themes the
              // material default paired the amber with a track so
              // close to the dialog behind it that the line read as
              // one grey smear, and a reader on a metered connection
              // could not tell 30% from 80%.
              LinearProgressIndicator(
                value: _progress,
                minHeight: 6,
                color: primarySwatch,
                backgroundColor: dimTextColor(context, 0.2),
              ),
              const SizedBox(height: 8),
              // A bare percentage hides what it costs: the received
              // count against the asset's size, and the speed the
              // connection is actually giving, tell a reader whether
              // the bar is minutes or seconds from done. The count and
              // the speed sit on their own lines: one long run wraps
              // at the widest word on a scaled font and pushed the
              // cancel row far below the bar, which read as the dialog
              // coming apart.
              if (_progress == null)
                Text(
                  l10n.updaterDownloadConnecting,
                  style: TextStyle(color: dimTextColor(context, 0.5)),
                )
              else ...[
                // The count line rides the count-only key: a single
                // run holding bytes, total and percent wrapped at the
                // widest word on a scaled font and pushed the cancel
                // row far below the bar, which read as the dialog
                // coming apart. The speed sits on its own short line
                // under it.
                Text(
                  l10n.updaterDownloadCount(
                    formatByteSize(_received),
                    formatByteSize(widget.asset.size),
                    '${(_progress! * 100).floor()}%',
                  ),
                  style: TextStyle(color: dimTextColor(context, 0.5)),
                ),
                Text(
                  '${_speed > 0 ? formatByteSize(_speed) : '—'}/s',
                  style: TextStyle(color: dimTextColor(context, 0.5)),
                ),
              ],
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _installing ? null : () => popDialog(context),
          child: Text(l10n.actionCancel),
        ),
        if (_error != null && !_installFailed)
          TextButton(
            onPressed: _installing ? null : _download,
            child: Text(l10n.updaterDownloadRetry),
          ),
        // An install failure keeps the file: the install itself can be
        // retried where it failed, and the re-download that throws the
        // bytes away sits next to it as the second choice.
        if (_error != null && _installFailed) ...[
          TextButton(
            onPressed: _installing ? null : _install,
            child: Text(l10n.updaterInstallRetry),
          ),
          TextButton(
            onPressed: _installing ? null : _download,
            child: Text(l10n.updaterDownloadRetry),
          ),
        ],
        if (_downloaded != null && _error == null)
          TextButton(
            onPressed: _installing ? null : _install,
            child: Text(l10n.updaterInstallAction),
          ),
      ],
    );
  }
}
