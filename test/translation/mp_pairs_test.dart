// 成对标签孤儿清理的回归测试
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkupProtector pair balancing', () {
    test('drops the closing quote a lost opener left orphaned', () {
      final p = MarkupProtector();
      const source = '[quote=blazikenkid]something[/quote]\nreply text';
      final protected = p.protect(source);
      // The engine ate the opening tag's placeholder whole: the closer
      // comes back alone and would render as literal text.
      final tampered = protected.replaceFirst('\uE0000\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, isNot(contains('[/quote]')));
      expect(restored, isNot(contains('[quote')));
      // The quoted text itself survives inline, translation and all.
      expect(restored, contains('something'));
      expect(restored, contains('reply text'));
    });

    test('drops an unclosed opener rather than swallowing the tail', () {
      final p = MarkupProtector();
      const source = '[quote]something[/quote]\nreply text';
      final protected = p.protect(source);
      // The engine ate the closing tag's placeholder: the opener comes
      // back unclosed and the grammar would swallow every block after
      // it into the quote.
      final tampered = protected.replaceFirst('\uE0001\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, isNot(contains('[quote]')));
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
  });
}
