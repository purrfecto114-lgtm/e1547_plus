import 'package:e1547/markup/markup.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('underline and spoiler survive a translating engine', () {
    final p1 = MarkupProtector();
    const src = '[u]underlined[/u] and [s]spoilered[/s] text';
    final protected = p1.protect(src);
    // A hostile engine: pads every placeholder with spaces and
    // newlines on both sides, and translates the words.
    final hostile = protected
        .replaceAllMapped(
          RegExp('\uE000(\\d+)\uE001'),
          (m) => ' \uE000${m[1]}\uE001\n',
        )
        .replaceAll('underlined', '下划线')
        .replaceAll('spoilered', '遮罩');
    final restored = p1.restore(hostile);
    // The tags are back, and no engine-invented newline may sit
    // between a tag and the word it styles.
    expect(restored, equals('[u]下划线[/u] and [s]遮罩[/s] text'));

    // And the grammar reads the restored text as styled, not as plain
    // paragraphs with visible tag garbage.
    final types = <String>[];
    void walk(node) {
      // Containers carry `children`; the raw-text leaf carries only a
      // content string and contributes nothing beyond its own type.
      // The dynamic access is judged by is-check first: a node whose
      // class simply has no children getter is a leaf, not a failure.
      // ignore: avoid_dynamic_calls
      final List children;
      if (node is DTextDocument) {
        children = node.children;
      } else if (node is DTextParagraph) {
        children = node.children;
      } else if (node is DTextUnderline) {
        children = node.children;
      } else if (node is DTextStrikeout) {
        children = node.children;
      } else if (node is DTextBold) {
        children = node.children;
      } else {
        children = const [];
      }
      if (children.isNotEmpty) {
        for (final c in children) {
          walk(c);
        }
      }
      types.add(node.type as String);
    }

    walk(DTextGrammar().parse(restored));
    expect(types, containsAll(['underline', 'strikeout']));
  });
}
