import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every site gets the full client treatment', () {
    final ClientFactory factory = ClientFactory();
    for (final Site site in knownSites) {
      final Identity identity = Identity(
        id: 1,
        host: site.url,
        username: null,
        headers: null,
      );
      expect(factory.registrationUrl(site.url), isNotNull, reason: site.url);
      expect(factory.apiKeysUrl(site.url), isNotNull, reason: site.url);
      expect(
        factory.createDefaultTraits(identity).denylist,
        isNotEmpty,
        reason: site.url,
      );
      expect(
        factory.createDefaultTraits(identity).homeTags,
        isNotEmpty,
        reason: site.url,
      );
    }
  });

  test('an unknown host gets no site defaults', () {
    final ClientFactory factory = ClientFactory();
    const Identity identity = Identity(
      id: 1,
      host: 'https://example.com',
      username: null,
      headers: null,
    );
    expect(factory.createDefaultTraits(identity).denylist, isEmpty);
    expect(factory.registrationUrl(identity.host), isNull);
    expect(factory.apiKeysUrl(identity.host), isNull);
    expect(factory.unsafeHostUrl(identity.host), isNull);
  });

  test('site urls are in normalizeHostUrl form', () {
    // The table's urls are compared against normalized hosts everywhere;
    // an entry with a trailing slash or a missing scheme would silently
    // fail every one of those comparisons.
    for (final Site site in knownSites) {
      expect(normalizeHostUrl(site.url), site.url, reason: site.url);
    }
  });

  test('the default identity lands on the all-ages mirror', () {
    expect(ClientFactory().createDefaultIdentity().host, e926Site.url);
  });

  test('only the all-ages mirror points at an adult counterpart', () {
    final ClientFactory factory = ClientFactory();
    for (final Site site in knownSites) {
      expect(factory.unsafeHostUrl(site.url), site.unsafeUrl, reason: site.url);
    }
    expect(factory.unsafeHostUrl('e926.net'), e621Site.url);
  });

  test('site links route in-app with or without the www label', () {
    for (final Site site in knownSites) {
      final String host = Uri.parse(site.url).host;
      expect(isSiteHost(host), isTrue, reason: host);
      expect(isSiteHost('www.$host'), isTrue, reason: 'www.$host');
    }
  });

  test('lookalikes and static file hosts stay external', () {
    expect(isSiteHost(null), isFalse);
    expect(isSiteHost(''), isFalse);
    expect(isSiteHost('static1.e621.net'), isFalse);
    expect(isSiteHost('e621.net.example.com'), isFalse);
    expect(isSiteHost('note621.net'), isFalse);
  });
}
