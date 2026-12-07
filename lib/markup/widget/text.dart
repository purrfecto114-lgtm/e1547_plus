import 'dart:async';

import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/logs/logs.dart';
import 'package:e1547/markup/markup.dart';
// ignore: feature_layering
import 'package:e1547/post/post.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

final DTextGrammar _grammar = DTextGrammar();

class DText extends StatefulWidget {
  const DText(
    this.value, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.translate = true,
    this.translationCategory = TranslationCategory.description,
  });

  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;
  final String value;
  final TextAlign textAlign;
  final bool softWrap;

  /// Whether the text may be replaced by its translation.
  ///
  /// The editors render the user's own input through this widget, and
  /// translating that would rewrite what they are typing. They pass
  /// false; the read-only content passes true.
  final bool translate;

  /// Which part of the page this text belongs to.
  ///
  /// The page's toggle menu offers each part its own switch, and a
  /// part switched off renders its originals whatever the page's main
  /// switch says. The comment sections pass [TranslationCategory.comment]
  /// so their readers can keep the descriptions translated while the
  /// comments stay as they were written.
  final TranslationCategory translationCategory;

  @override
  State<DText> createState() => _DTextState();
}

class _DTextState extends State<DText> {
  final Logger _logger = Logger('DText');
  DTextDocument? _content;
  Object? _error;

  /// The value the current parse was made from.
  String _parsedValue = '';

  /// The text to render: the translation when the page holds one, the
  /// original otherwise.
  ///
  /// The editors opt out through [DText.translate], so what the user
  /// is typing is never rewritten. A page that shows the original
  /// wins over every translation as well: the reader flipped the
  /// page's own switch, so the source stays.
  String get _value {
    if (!widget.translate) return widget.value;
    // watch() registers the dependency the scope needs to rebuild this
    // widget when a translation arrives. It is legal here because the
    // getter runs from build().
    final page = TranslationPageScope.watch(context);
    if (page?.forcedOriginal ?? false) {
      return widget.value;
    }
    final TranslationController? controller = TranslationScope.watch(context);
    if (page != null) {
      if (!page.categoryEnabled(widget.translationCategory)) {
        return widget.value;
      }
    } else if (!(controller != null &&
        controller.enabled &&
        controller.categoryEnabledByDefault(widget.translationCategory))) {
      // No page of its own: the global switch gates the text, and
      // the settings' defaults name the parts it translates — the
      // same verdict the page-scoped texts follow one scope above.
      return widget.value;
    }
    return controller?.translated(widget.value) ?? widget.value;
  }

  /// Parses [value] into the document the body renders.
  void _runParse(String value) {
    try {
      _content = _grammar.parse(value);
      _parsedValue = value;
      _error = null;
    } on Object catch (e, s) {
      _logger.error('Failed to parse DText', null, e, s);
      _error = e;
      // The failed value is still the parsed one: without this, every
      // rebuild would retry the same failing parse and burn the log.
      _parsedValue = value;
    }
  }

  @override
  void initState() {
    super.initState();
    // The scope is not readable through watch() outside a build, so
    // the original text is parsed; the build re-parses it once the
    // translation is there.
    _runParse(widget.value);
  }

  @override
  void didUpdateWidget(covariant DText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _runParse(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    // The text registers itself: every read-only DText — a
    // description, a comment, a wiki page — joins the switch it sits
    // under, a page's own one where there is one, the global one
    // otherwise. The editors' DTexts never reach this: they pass
    // translate: false, and what the user is typing is never asked
    // about.
    if (widget.translate) {
      // The page's own switch answers for a DText under it, the
      // global one for a DText on its own route.
      final page = TranslationPageScope.read(context);
      final controller = TranslationScope.read(context);
      final holder = page != null ? page.addTexts : controller?.addTexts;
      if (holder != null) {
        unawaited(holder([widget.value]));
      }
    }
    // A translation arriving does not change widget.value, so the
    // update path does not run; the scope's notification rebuilds this
    // widget, and the value is compared here.
    final String value = _value;
    if (value != _parsedValue) {
      _runParse(value);
    }
    if (_error != null || _content == null) {
      final errorColor = Theme.of(context).colorScheme.error;
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              Icons.warning_amber_outlined,
              color: errorColor,
              size: 20,
            ),
          ),
          Text(
            AppLocalizations.of(context).dtextParsingFailed,
            style: TextStyle(color: errorColor),
          ),
        ],
      );
    }

    Widget child = SelectionArea(
      child: SpoilerProvider(
        builder: (context, child) => DTextBody(
          content: _content!,
          style: widget.style,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
          textAlign: widget.textAlign,
          softWrap: widget.softWrap,
        ),
      ),
    );
    // Pages which host many DTexts (a post detail page and its comments)
    // provide a LinkPreviewProvider of their own, so all of them share a
    // single provider and overlay entry. DTexts without such an ancestor
    // still create their own, since their links need one to show previews.
    if (LinkPreviewProvider.maybeOf(context) == null) {
      child = LinkPreviewProvider(child: child);
    }
    return child;
  }
}

class DTextBody extends StatefulWidget {
  const DTextBody({
    super.key,
    required this.content,
    this.style,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
  });

  final DTextNode content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign textAlign;
  final bool softWrap;

  @override
  State<DTextBody> createState() => _DTextBodyState();
}

class _DTextBodyState extends State<DTextBody> {
  /// The gesture recognizers created by the current build.
  ///
  /// Every link span creates a fresh [TapGestureRecognizer] on each
  /// build, so an untracked recognizer would leak once its spans are
  /// replaced by the next build.
  final List<GestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_recognizers.isNotEmpty) {
      // Retire the recognizers of the previous build only after this
      // frame rendered the spans of the current one, so nothing is
      // disposed while a span still holds it for an in-flight gesture.
      final retired = List<GestureRecognizer>.of(_recognizers);
      _recognizers.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final recognizer in retired) {
          recognizer.dispose();
        }
      });
    }
    return DefaultTextStyle.merge(
      style: widget.style,
      child: Expandables(
        child: Builder(
          builder: (context) {
            final Widget child = Builder(
              builder: (context) => _renderNode(context, widget.content),
            );
            // Nested bodies share the outermost registry, so an anchor in a
            // quote and a link outside it still find each other.
            if (DTextAnchors.of(context) != null) return child;
            return DTextAnchors(child: child);
          },
        ),
      ),
    );
  }

  DTextBody _nested(List<DTextBlock> children) => DTextBody(
    content: DTextDocument(children),
    style: widget.style,
    maxLines: widget.maxLines,
    overflow: widget.overflow,
    textAlign: widget.textAlign,
    softWrap: widget.softWrap,
  );

  Widget _renderNode(BuildContext context, DTextNode node) {
    return switch (node) {
      DTextDocument() => _renderBlocks(context, node.children),
      final DTextBlock block => _renderBlock(context, block),
      final DTextInline inline => Text.rich(
        _buildInline(context, [inline]),
        maxLines: widget.maxLines,
        overflow: widget.overflow,
        textAlign: widget.textAlign,
        softWrap: widget.softWrap,
      ),
      DTextListItem() ||
      DTextTableCell() ||
      DTextTableChild() => const SizedBox.shrink(),
    };
  }

  /// Drops the line break a verbatim block ends on. The parser keeps it
  /// because e621ng does, where a browser draws no line for it inside a
  /// `<pre>`.
  String _withoutClosingBreak(String content) {
    if (content.endsWith('\r\n')) {
      return content.substring(0, content.length - 2);
    }
    if (content.endsWith('\n')) {
      return content.substring(0, content.length - 1);
    }
    return content;
  }

  Widget _renderBlocks(BuildContext context, List<DTextBlock> blocks) {
    if (blocks.isEmpty) return const SizedBox.shrink();
    if (blocks.length == 1) return _renderBlock(context, blocks.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < blocks.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
            child: _renderBlock(context, blocks[i]),
          ),
      ],
    );
  }

  Widget _renderBlock(BuildContext context, DTextBlock block) {
    return switch (block) {
      DTextHeader() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text.rich(
          _buildInline(context, block.children),
          textAlign: widget.textAlign,
          softWrap: widget.softWrap,
          style: TextStyle(
            fontSize:
                (Theme.of(context).textTheme.bodyMedium?.fontSize ?? 14) +
                ((block.level - 7).abs() * 2),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      DTextParagraph() => Text.rich(
        _buildInline(context, block.children),
        maxLines: widget.maxLines,
        overflow: widget.overflow,
        textAlign: widget.textAlign,
        softWrap: widget.softWrap,
      ),
      DTextQuote() => QuoteWrap(child: _nested(block.children)),
      DTextSpoilerBlock() => SpoilerBlockWrap(child: _nested(block.children)),
      DTextSection() => SectionWrap(
        key: ObjectKey(block),
        title: block.title,
        expanded: block.expanded ?? false,
        child: _nested(block.children),
      ),
      DTextCodeBlock() => CodeWrap(
        child: SelectableText(
          _withoutClosingBreak(block.content),
          textAlign: widget.textAlign,
        ),
      ),
      DTextTable() => DTextTableWidget(children: block.children),
      DTextLTable() => DTextTableWidget(children: block.children),
      DTextList() => _renderList(context, block),
      DTextRawBlockText() => SelectableText(
        _withoutClosingBreak(block.content),
        textAlign: widget.textAlign,
      ),
      DTextLiteralHtml() => Text.rich(
        TextSpan(
          children: [
            TextSpan(text: block.prefix),
            ..._inlineSpans(context, block.children),
          ],
        ),
        textAlign: widget.textAlign,
        softWrap: widget.softWrap,
      ),
    };
  }

  Widget _renderList(BuildContext context, DTextList list) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in list.items)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${'  ' * item.depth}• '),
                ..._inlineSpans(context, item.children),
              ],
            ),
            textAlign: widget.textAlign,
            softWrap: widget.softWrap,
          ),
      ],
    );
  }

  InlineSpan _buildInline(BuildContext context, List<DTextInline> nodes) =>
      TextSpan(children: _inlineSpans(context, nodes));

  List<InlineSpan> _inlineSpans(
    BuildContext context,
    List<DTextInline> nodes,
  ) => [for (final node in nodes) _inlineSpan(context, node)];

  InlineSpan _inlineSpan(BuildContext context, DTextInline node) {
    return switch (node) {
      DTextText() => TextSpan(text: node.content),
      DTextLineBreak() => const TextSpan(text: '\n'),
      DTextBold() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      DTextItalic() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(fontStyle: FontStyle.italic),
      ),
      DTextUnderline() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(decoration: TextDecoration.underline),
      ),
      DTextStrikeout() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(decoration: TextDecoration.lineThrough),
      ),
      DTextSuperscript() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(fontFeatures: [FontFeature.superscripts()]),
      ),
      DTextSubscript() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: const TextStyle(fontFeatures: [FontFeature.subscripts()]),
      ),
      DTextInlineSpoiler() => _buildSpoilerSpan(context, node),
      DTextInlineCode() => TextSpan(
        text: node.content,
        style: TextStyle(
          fontFamily: 'JetBrains Mono',
          backgroundColor: Theme.of(context).cardColor,
        ),
      ),
      DTextColor() => TextSpan(
        children: _inlineSpans(context, node.children),
        style: TextStyle(color: parseColor(node.color)),
      ),
      DTextFragment() => TextSpan(
        children: _inlineSpans(context, node.children),
      ),
      DTextInternalAnchor() => WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: DTextAnchorTarget(
          key: GlobalObjectKey(node),
          name: normalizeAnchor(node.name),
        ),
      ),
      DTextLink() => _buildLinkSpan(context, node),
    };
  }

  InlineSpan _buildSpoilerSpan(BuildContext context, DTextInlineSpoiler node) {
    final controller = context.watch<SpoilerController>();
    controller.register(node);
    final hidden = controller.hidden(node);
    final baseColor = Theme.of(context).textTheme.bodyMedium?.color;
    return TextSpan(
      children: _wrapWithRecognizer(
        _inlineSpans(context, node.children),
        controller.recognizer(node),
      ),
      style: TextStyle(
        color: hidden ? Colors.transparent : null,
        backgroundColor: hidden
            ? baseColor?.withAlpha(255)
            : baseColor?.withAlpha(26),
      ),
    );
  }

  InlineSpan _buildLinkSpan(BuildContext context, DTextLink node) {
    final int? thumb = node.idType == DTextIdType.thumb
        ? int.tryParse(node.id ?? '')
        : null;
    if (thumb != null) {
      return WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: PostThumbnail(id: thumb),
      );
    }
    final href = node.href;
    final local = _isLocalLink(href);
    final action = _buildLinkAction(context, node, local: local);
    final children = node.children;
    final preview = LinkPreviewProvider.of(context);
    final previewLink = local ? context.read<Client>().withHost(href) : href;
    final spans = children != null && children.isNotEmpty
        ? _inlineSpans(context, children)
        : [TextSpan(text: _linkDisplay(href, node.title))];
    final recognizer = TapGestureRecognizer()..onTap = action;
    _recognizers.add(recognizer);
    return TextSpan(
      children: _wrapWithRecognizer(
        spans,
        recognizer,
        onEnter: (_) => preview.showLink(previewLink),
        onExit: (_) => preview.hideLink(),
      ),
      style: TextStyle(color: Theme.of(context).colorScheme.secondary),
    );
  }

  VoidCallback _buildLinkAction(
    BuildContext context,
    DTextLink node, {
    required bool local,
  }) {
    final href = node.href;
    if (!local) return () => launch(href, context: context);
    if (href.startsWith('#')) {
      final anchor = node.anchor ?? href.substring(1);
      return () => DTextAnchors.of(context)?.reveal(normalizeAnchor(anchor));
    }
    final action = const E621LinkParser().parseOnTap(context, href);
    if (action != null) return action;
    return () =>
        launch(context.read<Client>().withHost(href), context: context);
  }

  bool _isLocalLink(String href) {
    if (href.startsWith('/') || href.startsWith('#')) return true;
    final uri = Uri.tryParse(href);
    if (uri == null) return false;
    return isSiteHost(uri.host);
  }

  String _linkDisplay(String href, String? title) {
    if (title != null && title.isNotEmpty) return title;
    return linkToDisplay(href);
  }

  List<InlineSpan> _wrapWithRecognizer(
    List<InlineSpan> spans,
    GestureRecognizer recognizer, {
    void Function(PointerEnterEvent)? onEnter,
    void Function(PointerExitEvent)? onExit,
  }) => spans
      .map(
        (e) => switch (e) {
          TextSpan() => TextSpan(
            text: e.text,
            children: e.children == null
                ? null
                : _wrapWithRecognizer(
                    e.children!,
                    recognizer,
                    onEnter: onEnter,
                    onExit: onExit,
                  ),
            recognizer: e.recognizer ?? recognizer,
            style: e.style,
            onEnter: e.onEnter ?? onEnter,
            onExit: e.onExit ?? onExit,
          ),
          _ => e,
        },
      )
      .toList();
}
