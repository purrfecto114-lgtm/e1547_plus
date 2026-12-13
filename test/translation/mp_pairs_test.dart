// 成对标签孤儿清理与引用重合成的回归测试
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkupProtector pair balancing', () {
    test('re-synthesizes the opener a lost quote closer was left with', () {
      final p = MarkupProtector();
      const source = '[quote=blazikenkid]something[/quote]\nreply text';
      final protected = p.protect(source);
      // The engine ate the opening tag's placeholder whole: the closer
      // comes back alone and would render as literal text.
      final tampered = protected.replaceFirst('\uE0000\uE001', '');
      final restored = p.restore(tampered);
      // The quote's content stays a quote: the reader of a reply can
      // still tell the quoted words from the reply's own (issue #41).
      expect(restored, contains('[quote]'));
      expect(restored, contains('[/quote]'));
      expect(restored, contains('something'));
      expect(restored, contains('reply text'));
    });

    test('re-synthesizes the closer a lost quote opener was left with', () {
      final p = MarkupProtector();
      const source = '[quote]something[/quote]\nreply text';
      final protected = p.protect(source);
      // The engine ate the closing tag's placeholder: the opener comes
      // back unclosed and the grammar would swallow every block after
      // it into the quote.
      final tampered = protected.replaceFirst('\uE0001\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, contains('[quote]'));
      expect(restored, contains('[/quote]'));
      expect(restored, contains('something'));
      expect(restored, contains('reply text'));
    });

    test('keeps balanced quotes untouched', () {
      final p = MarkupProtector();
      const source = '[quote]something[/quote]\nreply text';
      final protected = p.protect(source);
      final restored = p.restore(protected);
      expect(restored, source);
    });

    test('a quote whose opener was eaten re-opens at its paragraph start', () {
      final p = MarkupProtector();
      const source = 'reply text\n\n[quote]quoted words[/quote]\nmore reply';
      final protected = p.protect(source);
      final tampered = protected.replaceFirst('\uE0002\uE001', '');
      final restored = p.restore(tampered);
      // The re-opened quote wraps only the paragraph the closer ends
      // in — the reply's own paragraphs stay outside it.
      expect(restored, contains('[quote]quoted words[/quote]'));
      expect(restored.startsWith('reply text\n\n'), isTrue);
    });

    test('drops the closing section an eaten opener left orphaned', () {
      final p = MarkupProtector();
      const source = '[section=Title]something[/section]\nreply text';
      final protected = p.protect(source);
      // A non-quote orphan still drops: only quotes get their partner
      // back.
      final tampered = protected.replaceFirst('\uE0000\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, isNot(contains('[/section]')));
      expect(restored, isNot(contains('[section')));
      expect(restored, contains('something'));
      expect(restored, contains('reply text'));
    });
  });
}
