import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/traits/traits.dart';
import 'package:flutter/foundation.dart';

class ClientConfig {
  ClientConfig({
    required this.identity,
    required this.traits,
    required this.storage,
  });

  final Identity identity;
  final ValueNotifier<Traits> traits;
  final AppStorage storage;
}

/// Per-site defaults and affordances.
///
/// Every host check reads the site table in shared, so a fact about a
/// site — a new one, a moved one — changes in one place and reaches
/// every consumer at once.
class ClientFactory {
  Client create(ClientConfig config, {({String host, int port})? proxy}) =>
      Client(
        identity: config.identity,
        traits: config.traits,
        storage: config.storage,
        // The factory hands out the streamed traits notifier created for
        // this client; the client is its owner and frees it on dispose.
        ownsTraitsNotifier: true,
        proxy: proxy,
      );

  IdentityRequest createDefaultIdentity() {
    return IdentityRequest(host: e926Site.url);
  }

  TraitsRequest createDefaultTraits(Identity identity) {
    if (!knownSiteUrls.contains(normalizeHostUrl(identity.host))) {
      return TraitsRequest(identity: identity.id);
    }
    return TraitsRequest(
      identity: identity.id,
      denylist: ['young -rating:s', 'gore', 'scat', 'watersports'],
      homeTags: 'score:>=20',
    );
  }

  String? registrationUrl(String host) {
    return knownSiteUrls.contains(normalizeHostUrl(host))
        ? '$host/users/new'
        : null;
  }

  String? apiKeysUrl(String host) {
    return knownSiteUrls.contains(normalizeHostUrl(host))
        ? '$host/api_keys'
        : null;
  }

  String? unsafeHostUrl(String host) {
    final String normalized = normalizeHostUrl(host);
    for (final Site site in knownSites) {
      if (site.unsafeUrl != null && site.url == normalized) {
        return site.unsafeUrl;
      }
    }
    return null;
  }
}
