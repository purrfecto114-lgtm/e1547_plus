import 'dart:async';

import 'package:e1547/translation/translation.dart';
import 'package:flutter/widgets.dart';

/// A label that joins the page's translations on its own.
///
/// This is how a plain label — a tag, a pool name, a topic title —
/// rides the translation switch without a page wiring it in: the
/// text registers itself with whatever scope is above, and shows the
/// translation the moment it arrives, the original until then. A page
/// that forces the original wins over every translation, the way it
/// does for a DText.
class TranslatableText extends StatefulWidget {
  const TranslatableText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextAlign? textAlign;

  @override
  State<TranslatableText> createState() => _TranslatableTextState();
}

class _TranslatableTextState extends State<TranslatableText> {
  @override
  Widget build(BuildContext context) {
    final controller = TranslationScope.watch(context);
    final page = TranslationPageScope.watch(context);
    // Registering from the build is fine: it is idempotent, and it
    // keeps the label on the scope it sits under — a label inside a
    // page's own switch answers to that page's toggle, a label on its
    // own route to the global one.
    final holder = page != null ? page.addTexts : controller?.addTexts;
    if (holder != null) {
      unawaited(holder([widget.text]));
    }
    final bool labelShown;
    if (page?.forcedOriginal ?? false) {
      labelShown = false;
    } else if (page != null) {
      labelShown = page.categoryEnabled(TranslationCategory.label);
    } else {
      // No page of its own: the global switch gates the label, and
      // the settings' default names whether it translates under it.
      labelShown =
          controller != null &&
          controller.enabled &&
          controller.categoryEnabledByDefault(TranslationCategory.label);
    }
    final String? translated = labelShown
        ? controller?.translated(widget.text)
        : null;
    return Text(
      translated ?? widget.text,
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      softWrap: widget.softWrap,
      textAlign: widget.textAlign,
    );
  }
}
