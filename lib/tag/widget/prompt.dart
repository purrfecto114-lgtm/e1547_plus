import 'package:collection/collection.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/history/history.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/tag/tag.dart';
import 'package:e1547/translation/translation.dart';
import 'package:e1547/wiki/wiki.dart';
import 'package:flutter/material.dart';

final Logger _logger = Logger('Tags');

Future<void> showTagSearchPrompt({
  required BuildContext context,
  required String tag,
}) {
  final controller = context.read<PostParamsController?>();
  return showPrompt<void>(
    context,
    pinnedHeader: true,
    dialogWidth: 800,
    // A prompt opens in its own route, so the page's controller is out of
    // scope.
    parentBuilder: (context, child) => controller == null
        ? child
        : ChangeNotifierProvider<PostParamsController>.value(
            value: controller,
            child: child,
          ),
    header: (context) {
      final canSearch =
          context.read<PostParamsController?>()?.canSearch ?? false;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowSpacing: 8,
          children: [
            InkWell(
              onTap: () {
                if (popDialog(context)) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) =>
                          PostsPage(params: PostParams(tags: tag)),
                    ),
                  );
                }
              },
              child: Text(
                tagToName(tag),
                style: Theme.of(context).textTheme.titleLarge,
                softWrap: true,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canSearch) TagSearchActions(tag: tag),
                  TagListActions(tag: tag),
                ],
              ),
            ),
          ],
        ),
      );
    },
    body: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(indent: 4, endIndent: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          // Keeps the dialog from jumping as each tag resolves.
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: TagSearchInfo(tag: tag),
          ),
        ),
      ],
    ),
  );
}

class TagSearchInfo extends StatelessWidget {
  const TagSearchInfo({super.key, required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    List<String> tags = TagMap(tag).toString().split(' ');

    if (tags.length > 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: tags.map((e) => TagSearchInfoChild(tag: e)).toList(),
      );
    }
    return SearchTagDisplay(tag: tag);
  }
}

class TagSearchInfoChild extends StatelessWidget {
  const TagSearchInfoChild({super.key, required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final canSearch = context.read<PostParamsController?>()?.canSearch ?? false;
    Widget actions(String tag, bool alignRight) {
      return SingleChildScrollView(
        reverse: alignRight,
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: alignRight
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canSearch) TagSearchActions(tag: tag),
            TagListActions(tag: tag),
          ],
        ),
      );
    }

    final bool onDesktop = Theme.of(context).isDesktop;
    return ExpandableNotifier(
      child: ExpandableTheme(
        data: ExpandableThemeData(
          headerAlignment: ExpandablePanelHeaderAlignment.center,
          iconColor: Theme.of(context).iconTheme.color,
          iconPlacement: onDesktop ? ExpandablePanelIconPlacement.left : null,
        ),
        child: ExpandablePanel(
          header: Builder(
            builder: (context) {
              bool expanded = ExpandableController.of(context)!.expanded;
              return Row(
                children: [
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: expanded
                          ? Theme.of(context).textTheme.titleLarge!
                          : Theme.of(context).textTheme.titleMedium!,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(tagToName(tag)),
                      ),
                    ),
                  ),
                  if (expanded && onDesktop) actions(tag, onDesktop),
                ],
              );
            },
          ),
          collapsed: const SizedBox.shrink(),
          expanded: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!onDesktop) actions(tag, onDesktop),
              const SizedBox(height: 8),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SearchTagDisplay(tag: tag),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchTagDisplay extends StatefulWidget {
  const SearchTagDisplay({super.key, required this.tag});

  final String tag;

  @override
  State<SearchTagDisplay> createState() => _SearchTagDisplayState();
}

class _SearchTagDisplayState extends State<SearchTagDisplay> {
  late Future<Wiki?> wiki = retrieveWiki();

  Future<Wiki?> retrieveWiki() async {
    final client = context.read<Client>();
    try {
      List<Wiki> results = await client.wikis.page(
        query: {'search[title]': tagToRaw(widget.tag)},
      );
      return results.firstWhereOrNull((e) => e.title == tagToRaw(widget.tag));
    } on Object catch (e, s) {
      // The builder shows the failure; the log keeps what it was for.
      _logger.warn('Tag wiki lookup failed', {'tag': widget.tag}, e, s);
      rethrow;
    }
  }

  /// The description to show: the bundled one, or the user's own.
  ///
  /// The future lives in the state: a fresh future on every build
  /// would restart the lookup, and the completion would rebuild the
  /// widget that made it — an endless loop, with a database query in
  /// every turn. The tag prompt holds its wiki future the same way.
  late Future<String?> description = _retrieveDescription();

  Future<String?> _retrieveDescription() async {
    try {
      return await lookupTagDescription(
        tagToRaw(widget.tag),
        Localizations.maybeLocaleOf(context) ?? const Locale('en'),
        TagDictionaryRepository(
          database: context.read<Client>().storage.sqlite,
        ),
      );
    } on Object catch (e) {
      // A local description is a bonus on top of the wiki; losing it is
      // worth a note, not a warning.
      _logger.debug('Tag description lookup failed', {
        'tag': widget.tag,
        'error': '$e',
      });
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    // TODO: history connector?
    final client = context.read<Client>();
    // The lookup's own failure is logged where the request is made and
    // shown by the builder; only the history write needs a handler here.
    wiki.then((value) => _writeHistory(client, value), onError: (Object _) {});
  }

  /// A failed write must not escape as an unhandled async error.
  Future<void> _writeHistory(Client client, Wiki? wiki) {
    final HistoryRequest request = wiki != null
        ? WikiHistoryRequest.item(wiki: wiki)
        : WikiHistoryRequest.search(
            query: {'search[title]': tagToRaw(widget.tag)},
          );
    return client.histories.add(request).catchError((Object e, StackTrace s) {
      _logger.warn('Wiki history write failed', {'tag': widget.tag}, e, s);
    });
  }

  @override
  Widget build(BuildContext context) {
    // chinese users get a curated offline description for common tags,
    // both when a wiki exists and when it does not, and the user's own
    // entries answer where the bundled ones have nothing
    return FutureBuilder<Wiki?>(
      future: wiki,
      builder: (context, snapshot) => FutureBuilder<String?>(
        future: description,
        builder: (context, descriptionSnapshot) => CrossFade.builder(
          style: FadeAnimationStyle.stacked,
          showChild: snapshot.connectionState == ConnectionState.done,
          builder: (context) {
            // A local entry always wins: a failed wiki request must not
            // cover up the description that is already available offline.
            if (descriptionSnapshot.data != null) {
              return DText(descriptionSnapshot.data!);
            }
            if (snapshot.hasData) {
              return DText(snapshot.data!.body);
            } else if (snapshot.hasError) {
              return IconMessage(
                title: Text(
                  AppLocalizations.of(context).tagUnableToRetrieveWiki,
                ),
                icon: const Icon(Icons.warning_amber_outlined),
                direction: Axis.horizontal,
              );
            } else {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      AppLocalizations.of(context).tagNoWikiEntry,
                      style: TextStyle(
                        color: dimTextColor(context, 0.5),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              );
            }
          },
          secondChild: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
