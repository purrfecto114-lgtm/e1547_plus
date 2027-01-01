import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/pool/pool.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/reply/reply.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/topic/topic.dart';
import 'package:e1547/user/user.dart';
import 'package:e1547/wiki/wiki.dart';
import 'package:flutter/material.dart';
import 'package:flutter_custom_tabs/flutter_custom_tabs.dart' as tabs;
import 'package:path_to_regexp/path_to_regexp.dart';
import 'package:url_launcher/url_launcher.dart' as urls;

final Logger _logger = Logger('Links');

/// Opens [url] in a custom tab on mobile and in the system browser
/// everywhere else.
///
/// Post sources and markup hrefs carry whatever their author wrote, so
/// the url can fail to parse: callers that hold a [context] get a
/// snackbar saying so, the rest skip the launch quietly. Only web
/// links leave the app: the cookie webview already treats non-http
/// schemes (`intent:`, `market:`, …) as phishing surface, and the same
/// threat walks in through markup links and post sources.
///
/// A launch that fails is reported with the link's host and nothing
/// else of it; the app stays where it was.
Future<void> launch(String url, {BuildContext? context}) async {
  final Uri? parsed = Uri.tryParse(url);
  if (parsed == null) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).malformedLink)),
      );
    }
    return;
  }
  if (parsed.scheme != 'http' && parsed.scheme != 'https') {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).blockedLink)),
      );
    }
    return;
  }
  try {
    if ((Platform.isAndroid || Platform.isIOS) && isSiteHost(parsed.host)) {
      await tabs.launchUrl(
        parsed,
        customTabsOptions: const tabs.CustomTabsOptions(
          browser: tabs.CustomTabsBrowserConfiguration(
            prefersDefaultBrowser: true,
          ),
        ),
      );
    } else if (!await urls.launchUrl(
      parsed,
      mode: urls.LaunchMode.externalApplication,
    )) {
      // No application took the link; the launcher answers false instead
      // of throwing.
      _logger.warn('Opening an external link failed', {'host': parsed.host});
    }
  } on Object catch (e, s) {
    _logger.warn(
      'Opening an external link failed',
      {'host': parsed.host},
      e,
      s,
    );
  }
}

const String queryDivider = r'[^\s/?&#]';
const String _showEnding = r':_(s|/show)';

enum LinkType { post, pool, user, wiki, topic, reply }

class Link {
  const Link({required this.type, this.id, this.query});

  final LinkType type;
  final Object? id;
  final Map<String, String>? query;
}

@immutable
// ignore: one_member_abstracts
abstract class LinkParser {
  const LinkParser();

  Link? parse(String link);
}

class LeafLinkParser extends LinkParser {
  const LeafLinkParser({required this.path, required this.transformer});

  final String path;
  final Link? Function(Map<String, String> args, Map<String, String>? query)
  transformer;

  @override
  Link? parse(String link) {
    Uri? uri = Uri.tryParse(link);
    if (uri == null) return null;

    // In-app links only ever come from the app's own sites: a link
    // whose host is set and not one of them belongs in the browser,
    // not in the navigator — no matter how well its path matches.
    if (uri.host.isNotEmpty && !isSiteHost(uri.host)) return null;

    String path = uri.path;
    if (path.length > 1 && path.endsWith('/')) {
      path = path.substring(0, path.length - 1);
    }

    List<String> names = [];
    Match? match = pathToRegExp(
      this.path,
      parameters: names,
      caseSensitive: false,
    ).firstMatch(path);

    if (match != null) {
      Map<String, String> arguments = extract(names, match);
      Map<String, String>? query = uri.queryParameters;
      if (query.isEmpty) query = null;
      return transformer(arguments, query);
    }

    return null;
  }
}

abstract class BranchLinkParser extends LinkParser {
  const BranchLinkParser();

  List<LinkParser> get parsers;

  @override
  Link? parse(String link) {
    for (LinkParser parser in parsers) {
      Link? result = parser.parse(link);
      if (result != null) {
        return result;
      }
    }
    return null;
  }
}

class E621LinkParser extends BranchLinkParser {
  const E621LinkParser();

  @override
  List<LinkParser> get parsers => [
    LeafLinkParser(
      path:
          r'/post'
          '$_showEnding'
          r'/:id(\d+)',
      transformer: (args, query) =>
          Link(type: LinkType.post, id: int.parse(args['id']!), query: query),
    ),
    LeafLinkParser(
      path: r'/post/:action(view|flag)/:id(\d+)',
      transformer: (args, query) =>
          Link(type: LinkType.post, id: int.parse(args['id']!), query: query),
    ),
    LeafLinkParser(
      path: r'/post/:action(show|view)/:id(\d+)/:title',
      transformer: (args, query) =>
          Link(type: LinkType.post, id: int.parse(args['id']!), query: query),
    ),
    LeafLinkParser(
      path: r'/posts',
      transformer: (args, query) => Link(type: LinkType.post, query: query),
    ),
    LeafLinkParser(
      path: r'/post',
      transformer: (args, query) => Link(type: LinkType.post, query: query),
    ),
    LeafLinkParser(
      path:
          r'/pool'
          '$_showEnding'
          r'/:id(\d+)',
      transformer: (args, query) =>
          Link(type: LinkType.pool, id: int.parse(args['id']!), query: query),
    ),
    LeafLinkParser(
      path: r'/pools',
      transformer: (args, query) => Link(type: LinkType.pool, query: query),
    ),
    LeafLinkParser(
      path: r'/pool',
      transformer: (args, query) => Link(type: LinkType.pool, query: query),
    ),
    LeafLinkParser(
      path:
          r'/user'
          '$_showEnding'
          r'/:name',
      transformer: (args, query) => Link(
        type: LinkType.user,
        id: int.tryParse(args['name']!) ?? args['name']!,
        query: query,
      ),
    ),
    LeafLinkParser(
      path: r'/user',
      transformer: (args, query) => Link(type: LinkType.user, query: query),
    ),
    LeafLinkParser(
      path: r'/wiki_pages/show_or_new',
      transformer: (args, query) =>
          Link(type: LinkType.wiki, id: query?['title'], query: query),
    ),
    LeafLinkParser(
      path: r'/wiki_pages/search',
      transformer: (args, query) => Link(type: LinkType.wiki, query: query),
    ),
    LeafLinkParser(
      path:
          r'/wiki_pages'
          r'/:name',
      transformer: (args, query) => Link(
        type: LinkType.wiki,
        id: int.tryParse(args['name']!) ?? args['name']!,
      ),
    ),
    LeafLinkParser(
      path: r'/wiki_pages',
      transformer: (args, query) => Link(type: LinkType.wiki, query: query),
    ),
    LeafLinkParser(
      path: r'/forum_topics/:id(\d+)',
      transformer: (args, query) =>
          Link(type: LinkType.topic, id: int.parse(args['id']!), query: query),
    ),
    LeafLinkParser(
      path: r'/forum_topics',
      transformer: (args, query) => Link(type: LinkType.topic, query: query),
    ),
    LeafLinkParser(
      path: r'/forum_posts/:id(\d+)',
      transformer: (args, query) =>
          Link(type: LinkType.reply, id: int.parse(args['id']!)),
    ),
    LeafLinkParser(
      path: r'/forum_posts',
      transformer: (args, query) => Link(type: LinkType.reply, query: query),
    ),
  ];
}

extension LinkOnTapExtension on LinkParser {
  VoidCallback? parseOnTap(BuildContext context, String link) {
    final Link? result = this.parse(link);
    if (result == null) return null;

    VoidCallback navWrapper(WidgetBuilder builder, [bool root = false]) {
      return () {
        if (root) {
          // Keep the first route rooted so the linked page can be
          // backed out of instead of falling off the app.
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
        Navigator.of(context).push(MaterialPageRoute(builder: builder));
      };
    }

    switch (result.type) {
      case LinkType.post:
        int? id = result.id as int?;
        if (id != null) {
          return navWrapper((context) => PostLoadingPage(id));
        }
        return navWrapper(
          (context) =>
              PostsPage(params: PostParams(tags: result.query?['tags'])),
        );
      case LinkType.pool:
        int? id = result.id as int?;
        if (id != null) {
          return navWrapper((context) => PoolLoadingPage(id));
        }
        return navWrapper(
          (context) => PoolsPage(search: PoolParams.fromQuery(result.query)),
          true,
        );
      case LinkType.user:
        Object? id = result.id;
        if (id is int) {
          return navWrapper((context) => UserLoadingPage(id));
        }
        if (id != null) {
          return navWrapper((context) => UserLoadingPage.name(id.toString()));
        }
        break;
      case LinkType.wiki:
        Object? id = result.id;
        if (id is int) {
          return navWrapper((context) => WikiLoadingPage(id));
        }
        if (id != null) {
          return navWrapper((context) => WikiLoadingPage.title(id.toString()));
        }
        break;
      case LinkType.topic:
        int? id = result.id as int?;
        if (id != null) {
          return navWrapper((context) => TopicLoadingPage(id));
        }
        return navWrapper((context) => TopicsPage(query: result.query), true);
      case LinkType.reply:
        int? id = result.id as int?;
        if (id != null) {
          return navWrapper((context) => ReplyLoadingPage(id));
        }
        return navWrapper((context) => TopicsPage(query: result.query), true);
    }
    return null;
  }

  bool open(BuildContext context, String link) {
    VoidCallback? callback = parseOnTap(context, link);
    if (callback != null) {
      callback();
      return true;
    }
    return false;
  }
}

/// Deduplicates links that arrive through more than one entry point.
///
/// On Android, the first `uriLinkStream` subscription re-emits the link
/// that `getInitialLink` also reports, so a cold start link would be
/// handled twice — once per entry point — without this. While a link's
/// dispatch is still undecided, a pending reservation keeps suppressing
/// it for [window]; once it was acted on, duplicate deliveries right
/// behind the handling stay suppressed for [consumeGrace], and a tap
/// that arrives after that is a new intent and passes again.
///
/// Handling is a reservation protocol: [check] reserves a link for its
/// caller, [consume] commits the reservation once the link was acted
/// on, and [release] rolls it back when acting on it failed. A pending
/// reservation suppresses the same link like a consumed one, which is
/// what collapses concurrent duplicate deliveries into one handling.
class LinkDeduplicator {
  LinkDeduplicator({
    this.window = const Duration(seconds: 10),
    this.consumeGrace = const Duration(seconds: 3),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// How long a reserved link keeps suppressing the same link while its
  /// dispatch is still undecided.
  final Duration window;

  /// How long a handled link keeps suppressing duplicate deliveries of
  /// the same link after its dispatch completed. The duplicate from the
  /// second entry point lands within moments of the first handling, so
  /// a short grace is enough for it; keeping the full window here would
  /// also swallow a deliberate re-tap of the same link with no
  /// feedback at all.
  final Duration consumeGrace;

  final DateTime Function() _clock;
  final List<(String link, DateTime at, Duration window)> _recent = [];

  /// Whether [url] has not been handled within the window; reserves it
  /// when true.
  bool check(Uri url) {
    final now = _clock();
    _recent.removeWhere((entry) => now.difference(entry.$2) > entry.$3);
    final link = url.toString();
    if (_recent.any((entry) => entry.$1 == link)) return false;
    _recent.add((link, now, window));
    return true;
  }

  /// Commits the handling of a reserved [url], suppressing duplicates of
  /// it for the shorter [consumeGrace].
  void consume(Uri url) {
    release(url);
    _recent.add((url.toString(), _clock(), consumeGrace));
  }

  /// Rolls back the reservation of a [url] that was never acted on.
  ///
  /// A dispatch that fails before opening the link must not suppress
  /// later deliveries of it for the rest of the window.
  void release(Uri url) {
    _recent.removeWhere((entry) => entry.$1 == url.toString());
  }
}

final RegExp _httpUrlPattern = RegExp(r'https?://[^\s<>"{}|\\^`\[\]]+');
final RegExp _explicitPostIdPattern = RegExp(
  r'^(?:#|post:|id:)(\d+)$',
  caseSensitive: false,
);
final RegExp _barePostIdPattern = RegExp(r'^\d{5,}$');

/// Extracts the first supported e621/e926 URL from arbitrary [text], or null.
String? extractSupportedLink(String? text) {
  if (text == null || text.trim().isEmpty) return null;
  const parser = E621LinkParser();
  for (final match in _httpUrlPattern.allMatches(text)) {
    var candidate = match.group(0)!;
    while (candidate.isNotEmpty &&
        const [
          ')',
          ']',
          '.',
          ',',
          ';',
          '!',
          '?',
        ].contains(candidate[candidate.length - 1])) {
      candidate = candidate.substring(0, candidate.length - 1);
    }
    if (parser.parse(candidate) != null) {
      return candidate;
    }
  }
  return null;
}

class SmartSearchAction {
  const SmartSearchAction._({this.link, this.postId, this.tags});

  const SmartSearchAction.openLink(String link) : this._(link: link);
  const SmartSearchAction.openPost(int postId) : this._(postId: postId);
  const SmartSearchAction.searchTags(String tags) : this._(tags: tags);

  final String? link;
  final int? postId;
  final String? tags;

  bool get navigates => link != null || postId != null;
}

/// Classifies a user search input into direct entity navigation or tag search.
SmartSearchAction classifySmartSearch(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const SmartSearchAction.searchTags('');

  final extractedUrl = extractSupportedLink(trimmed);
  if (extractedUrl != null && extractedUrl == trimmed) {
    final parsed = const E621LinkParser().parse(extractedUrl);
    if (parsed != null) {
      if (parsed.type == LinkType.post &&
          parsed.id == null &&
          parsed.query?['tags'] != null) {
        return SmartSearchAction.searchTags(parsed.query!['tags']!);
      }
      return SmartSearchAction.openLink(extractedUrl);
    }
  }

  final explicitMatch = _explicitPostIdPattern.firstMatch(trimmed);
  if (explicitMatch != null) {
    final id = int.tryParse(explicitMatch.group(1)!);
    if (id != null && id > 0) return SmartSearchAction.openPost(id);
  }

  if (_barePostIdPattern.hasMatch(trimmed)) {
    final id = int.tryParse(trimmed);
    if (id != null && id > 0) return SmartSearchAction.openPost(id);
  }

  return SmartSearchAction.searchTags(trimmed);
}

/// Executes [classifySmartSearch] on [input]; returns true if navigated away.
bool tryOpenSmartSearch(BuildContext context, String input) {
  final action = classifySmartSearch(input);
  if (action.link != null) {
    return const E621LinkParser().open(context, action.link!);
  }
  if (action.postId != null) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => PostLoadingPage(action.postId!)),
    );
    return true;
  }
  return false;
}
