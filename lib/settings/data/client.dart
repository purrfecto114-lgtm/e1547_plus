import 'dart:convert';
import 'dart:io';

import 'package:deep_pick/deep_pick.dart';
import 'package:dio/dio.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:xml/xml.dart';

final Logger _logger = Logger('Updater');

class AppInfoClient {
  AppInfoClient({required this.queryCache, Dio? dio, ProxyConfig? proxy})
    : _externalDio = dio,
      _proxy = proxy {
    _dio.httpClientAdapter = proxyAwareAdapter(_proxy);
    _dio.interceptors.add(LoggingDioInterceptor());
    _dio.interceptors.add(ClientExceptionInterceptor());
  }

  /// A dio instance which is used instead of the default one when set.
  ///
  /// Exists so tests can provide a mock transport.
  final Dio? _externalDio;

  /// The proxy the http adapter honours, resolved by the provider.
  final ProxyConfig? _proxy;

  /// Closes the app-owned transport. An externally supplied dio stays
  /// open: its owner decides its lifetime.
  void dispose() {
    // the update check runs through the cronet-backed adapter too;
    // shutdown cancels a still-running check before the engine closes
    if (_externalDio == null) _dio.shutdown();
  }

  final AppInfo info = AppInfo.instance;
  final CachedQuery queryCache;
  late final Dio _dio =
      _externalDio ??
      Dio(
        BaseOptions(
          headers: {HttpHeaders.userAgentHeader: info.userAgent},
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      );

  /// The transport the updater talks through; exposed for tests to
  /// assert the proxy wiring.
  Dio get transport => _dio;

  /// Returns all versions released on GitHub.
  ///
  /// Does nothing in debug mode, unless [beta] is set, which lets
  /// developers exercise the updater from debug builds.
  Future<List<AppVersion>> getVersions({
    bool beta = false,
    bool force = false,
  }) async {
    // The passive entry check stays quiet in debug builds: the local
    // version never matches releases, and development needs no prompts.
    // An explicit re-check — the pull, the tile tap — asked for its
    // verdict, so it goes out regardless.
    if (kDebugMode && !beta && !force) {
      return []; // Do not check for updates in debug mode
    }
    return fetchVersions();
  }

  /// Returns all versions released on GitHub.
  ///
  /// Requests the GitHub API first, falling back to the releases Atom feed
  /// when the API is unavailable.
  ///
  /// Anonymous API requests are rate limited per IP address, which strands
  /// users behind shared addresses (like carrier grade NAT) with a permanently
  /// failing update check. The Atom feed is served by the website itself and
  /// is not subject to API rate limits.
  @visibleForTesting
  Future<List<AppVersion>> fetchVersions() async {
    try {
      return await _getVersionsFromApi();
    } on DioException {
      return _getVersionsFromAtom();
    }
  }

  Future<List<AppVersion>> _getVersionsFromApi() {
    return _dio
        .get('https://api.github.com/repos/${info.github}/releases')
        .then((response) {
          try {
            // A repository tag is not guaranteed to be a semver version
            // ("nightly", "v2"...), and Version.parse throws a plain
            // FormatException outside the picker's own exception type.
            // Unparseable entries are skipped one by one, like the atom
            // fallback below does, instead of failing the whole check.
            final List<AppVersion> versions = [];
            final List<dynamic> releases = pick(
              response.data,
            ).asListOrEmpty((e) => e.value);
            for (final entry in releases) {
              try {
                versions.add(
                  pick(entry).letOrThrow(
                    (e) => AppVersion(
                      version: Version.parse(e('tag_name').asStringOrThrow()),
                      name: e('name').asStringOrThrow(),
                      description: e('body').asStringOrThrow(),
                      date: e('published_at').asDateTimeOrThrow(),
                      binaries: e('assets').asListOrEmpty(
                        (e) => e('name').asStringOrThrow().split('.').last,
                      ),
                      // An asset without a download url or size (an
                      // old API response, a handcrafted fixture) is
                      // still listed; it just never becomes an in-app
                      // download, whose gate needs the digest anyway.
                      assets: e('assets').asListOrEmpty(
                        (e) => AppAsset(
                          name: e('name').asStringOrThrow(),
                          url: e('browser_download_url').asStringOrNull() ?? '',
                          size: e('size').asIntOrNull() ?? 0,
                          // GitHub's own digest of the uploaded file,
                          // computed at upload time and immutable since.
                          // "sha256:<hex>" or null for assets that
                          // predate the field.
                          digest: e(
                            'digest',
                          ).asStringOrNull()?.replaceFirst('sha256:', ''),
                        ),
                      ),
                    ),
                  ),
                );
              } on FormatException {
                continue;
              }
            }
            return versions;
          } on PickException catch (e, s) {
            _logger.warn(
              'Update check response unparsable',
              {'source': 'api'},
              e,
              s,
            );
            throw AppUpdaterException(
              requestOptions: response.requestOptions,
              response: response,
              error: e,
            );
          }
        });
  }

  Future<List<AppVersion>> _getVersionsFromAtom() {
    return _dio
        .get<String>(
          'https://github.com/${info.github}/releases.atom',
          options: Options(responseType: ResponseType.plain),
        )
        .then((response) {
          try {
            const atomNamespace = 'http://www.w3.org/2005/Atom';
            XmlDocument document = XmlDocument.parse(response.data!);
            List<AppVersion> versions = [];
            // getElement does not resolve default namespaces, so
            // children are matched by their local names instead.
            String? childText(XmlElement parent, String name) {
              for (final XmlElement child in parent.childElements) {
                if (child.name.local == name) return child.innerText;
              }
              return null;
            }

            for (final XmlElement entry in document.findAllElements(
              'entry',
              namespace: atomNamespace,
            )) {
              String? id = childText(entry, 'id');
              if (id == null) continue;
              String tag = id.substring(id.lastIndexOf('/') + 1);
              Version version;
              try {
                version = Version.parse(tag);
              } on FormatException {
                continue;
              }
              versions.add(
                AppVersion(
                  version: version,
                  name: childText(entry, 'title'),
                  description: childText(entry, 'content'),
                  date: DateTime.tryParse(childText(entry, 'updated') ?? ''),
                ),
              );
            }
            return versions;
          } on XmlException catch (e, s) {
            _logger.warn(
              'Update check response unparsable',
              {'source': 'atom'},
              e,
              s,
            );
            throw AppUpdaterException(
              requestOptions: response.requestOptions,
              response: response,
              error: e,
            );
          }
        });
  }

  /// Retrieves versions which are newer than the currently installed one.
  ///
  /// If the app was installed via a store,
  /// versions newer than 7 days will be ignored.
  ///
  /// This is because we give the store a chance to automatically update the app.
  Future<List<AppVersion>> getNewVersions({
    bool beta = false,
    bool force = false,
  }) async {
    List<AppVersion> versions = await getVersions(beta: beta, force: force);
    final rawVersion = '${info.version}+${info.buildNumber}';
    final AppVersion current;
    try {
      current = AppVersion(version: Version.parse(rawVersion));
    } on FormatException catch (e) {
      // The check cannot compare against an unparseable own version; the
      // failure reaches the caller as a failed check, with the raw value
      // named for the log reader.
      _logger.warn('Update check version invalid', {'version': rawVersion}, e);
      rethrow;
    }

    // Remove prior versions
    versions.removeWhere(
      (e) =>
          e.version.compareTo(current.version) < 1 ||
          (!beta && Version.prioritize(e.version, current.version) < 1),
    );

    String? binary;
    if (Platform.isAndroid) {
      binary = 'apk';
    } else if (Platform.isIOS) {
      binary = 'ipa';
    } else if (Platform.isWindows) {
      binary = 'exe';
    } else if (Platform.isLinux) {
      // Asset names resolve by their last extension, so the deb
      // stands for the linux channel and tar.gz archives stay out
      // of the comparison.
      binary = 'deb';
    }

    return filterNewVersions(
      versions,
      current: current.version,
      binary: binary,
      beta: beta,
      fromStore: info.source.isFromStore,
      ios14Line: isIOS14Line,
    );
  }

  /// Whether this build belongs to the iOS 14 support line.
  ///
  /// The main line never does: the support line ships under its own tags
  /// (an -ios14 version segment) and its IPA is the only one which
  /// installs on iOS 14.
  bool get isIOS14Line => info.version.contains('-ios14');

  /// Removes versions which should not be offered to a user.
  ///
  /// * removes prior versions, and prereleases unless [beta] is set
  /// * removes versions without the desired [binary] in their assets,
  ///   keeping versions with unknown assets
  /// * for store installs, removes versions younger than 7 days,
  ///   giving the store a chance to deliver its own update
  /// * for iOS builds, keeps the releases of the build's own line only:
  ///   the support line's IPA installs on iOS 14 and the main line's does
  ///   not, so the other line's releases are of no use to this build
  @visibleForTesting
  static List<AppVersion> filterNewVersions(
    List<AppVersion> versions, {
    required Version current,
    bool beta = false,
    String? binary,
    bool fromStore = false,
    bool ios14Line = false,
    DateTime? now,
  }) {
    final DateTime checkTime = now ?? DateTime.now();
    return versions.where((e) {
      if (e.version.compareTo(current) < 1) return false;
      if (!beta && Version.prioritize(e.version, current) < 1) {
        return false;
      }
      // A release whose binaries are known must ship this platform's
      // package. One whose asset list is unknown (the Atom fallback
      // carries none) is kept instead of dropped: dropping it made the
      // tile claim "up to date" while a newer version existed — the
      // download button already falls back to the release page when
      // it cannot find a matching asset.
      if (binary != null &&
          e.binaries != null &&
          !e.binaries!.contains(binary)) {
        return false;
      }
      if (fromStore &&
          (e.date?.isAfter(checkTime.subtract(const Duration(days: 7))) ??
              false)) {
        return false;
      }
      // The two lines ship under different version segments, so a
      // release of the other line never carries a package this build
      // can install: the support line's IPA runs on iOS 14, the main
      // line's needs iOS 15.
      if (binary == 'ipa') {
        final isIOS14Release = e.version.preRelease.contains('ios14');
        if (isIOS14Release != ios14Line) return false;
      }
      return true;
    }).toList();
  }

  /// Returns the releases page URL.
  ///
  /// The releases list is used instead of /releases/latest so prereleases,
  /// which beta users update to, stay reachable.
  String latestReleaseUrl() =>
      'https://github.com/${AppInfo.instance.github!}/releases';

  /// Returns donors bundled statically with the app.
  ///
  /// These can be used as a fallback in case the GitHub API is not available.
  Future<List<Donor>> getBundledDonors() async {
    String raw = await rootBundle.loadString('assets/static/donations.json');
    return (json.decode(raw) as List<dynamic>)
        .map((e) => Donor.fromJson(e))
        .toList();
  }

  /// Returns donors from the GitHub repository.
  Future<List<Donor>> getDonors() async {
    List<dynamic> donors = await _dio
        .get(
          'https://raw.githubusercontent.com/${AppInfo.instance.github}/master/assets/static/donations.json',
        )
        .then((e) => jsonDecode(e.data));
    return donors.map((e) => Donor.fromJson(e)).toList();
  }
}

/// The character count at which an update dialog truncates a release's
/// changelog and hands the rest to a link on the release page.
const int changelogPreviewLimit = 1000;

/// The changelog text the update dialog shows for a release.
///
/// Cumulative release bodies scroll the dialog through hundreds of
/// lines; past [changelogPreviewLimit] the text cuts back to a word
/// boundary and the caller shows a trailing ellipsis that opens the
/// release page, which carries the full text. Returns the preview text
/// and whether it was cut.
(String, bool) changelogPreview(String? description) {
  if (description == null || description.length <= changelogPreviewLimit) {
    return (description ?? '', false);
  }
  var preview = description.substring(0, changelogPreviewLimit);
  // do not cut a word in half; keep the hard cut when the tail has no
  // space to recover to
  final int space = preview.lastIndexOf(' ');
  if (space > changelogPreviewLimit * 3 ~/ 4) {
    preview = preview.substring(0, space);
  }
  return (preview, true);
}

class AppVersion {
  /// Represents an App version with name, description and version number.
  AppVersion({
    required this.version,
    this.name,
    this.description,
    this.date,
    this.binaries,
    this.assets,
  });

  /// The GitHub release page for this version.
  ///
  /// The tag is the parsed version itself: pub_semver keeps the
  /// prerelease and build segments, so the string round-trips to the
  /// original tag.
  String releaseUrl() =>
      'https://github.com/${AppInfo.instance.github!}/releases/tag/$version';

  /// Name of this version.
  final String? name;

  /// Description of this version.
  final String? description;

  /// The version. Should follow pub.dev semver standards.
  final Version version;

  /// Date of the release.
  final DateTime? date;

  /// List of file extensions of available binaries.
  final List<String>? binaries;

  /// The release's downloadable assets, with their digests.
  ///
  /// Only the GitHub API path fills this; the Atom fallback carries no
  /// asset list at all, which is why [binaries] null means the whole
  /// release is unverifiable and never offered as an update.
  final List<AppAsset>? assets;
}

typedef AppUpdaterException = DioException;

/// One downloadable file of a release.
class AppAsset {
  const AppAsset({
    required this.name,
    required this.url,
    required this.size,
    this.digest,
  });

  /// The asset's file name, e.g. `e1547-arm64.apk`.
  final String name;

  /// The browser download url GitHub serves the asset from.
  final String url;

  /// The asset's size in bytes.
  final int size;

  /// The asset's sha256 hex digest, as GitHub computed it at upload
  /// time. Null for assets uploaded before the field existed — those
  /// cannot be verified against their origin and are not downloaded
  /// by the in-app updater.
  final String? digest;
}
