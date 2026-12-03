/// The sites this client speaks to.
///
/// Every place that needs to know which hosts are ours reads this table:
/// the client factory's per-site defaults, the import allowlist, the
/// connection probes, the link launcher's browser choice and the dtext
/// local-link check. A fact about a site changes here once instead of in
/// five independent lists — the november 2026 certificate rotation
/// showed how far one host changing while the other stood still reaches
/// through the app, and a future site must not have to be remembered in
/// five places to get the full treatment.
class Site {
  const Site({required this.url, this.unsafeUrl});

  /// The canonical API origin: https, no trailing slash — the form
  /// normalizeHostUrl produces, so table entries compare equal against
  /// any normalized host.
  final String url;

  /// The site's adult counterpart, when this one is the all-ages
  /// mirror. Only the mirror has one: the adult site is its own
  /// destination.
  final String? unsafeUrl;
}

/// The adult site every account ultimately belongs to.
const Site e621Site = Site(url: 'https://e621.net');

/// e621's all-ages mirror, and the default identity's home.
const Site e926Site = Site(
  url: 'https://e926.net',
  unsafeUrl: 'https://e621.net',
);

/// Every site the client knows, safe site first: the default identity
/// and the no-identity connection probe start from the top.
const List<Site> knownSites = [e926Site, e621Site];

/// Every host URL identities are expected to live on.
///
/// The import validation calls out accounts on any other host: a
/// crafted database could otherwise quietly point the app, and its
/// login form, at a server the user never chose.
final Set<String> knownSiteUrls = {
  for (final Site site in knownSites) site.url,
};

/// Whether a link host belongs to one of the sites.
///
/// The www label serves the same pages as the bare host, so a link
/// carrying it gets the same in-app treatment; a static file host or a
/// lookalike domain does not.
bool isSiteHost(String? host) {
  if (host == null || host.isEmpty) return false;
  final String name = host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  return knownSites.any((Site site) => Uri.parse(site.url).host == name);
}
