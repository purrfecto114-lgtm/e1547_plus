// 配对词表补遗与代码块保护的回归测试（rc.13 扫描的发现）
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('pair vocabulary and code-block safety', () {
    test('a swallowed plural spoiler closer no longer swallows the tail', () {
      final p = MarkupProtector();
      const source = '[spoilers]hidden text[/spoilers]\nplain after';
      final protected = p.protect(source);
      // The engine ate the closer's placeholder: the plural spelling
      // must still be recognized as a pair, or the survivor swallows
      // every block after it.
      final tampered = protected.replaceFirst('\uE0001\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, isNot(contains('[spoilers]')));
      expect(restored, contains('hidden text'));
      expect(restored, contains('plain after'));
    });

    test('a swallowed plural spoiler opener leaves no literal tag', () {
      final p = MarkupProtector();
      const source = '[spoilers]hidden text[/spoilers]\nplain after';
      final protected = p.protect(source);
      final tampered = protected.replaceFirst('\uE0000\uE001', '');
      final restored = p.restore(tampered);
      // The orphan closer would render as a bare literal tag.
      expect(restored, isNot(contains('[/spoilers]')));
      expect(restored, contains('plain after'));
    });

    test('an expanded section orphan does not swallow the tail', () {
      final p = MarkupProtector();
      const source = '[section,expanded]open text[/section]\nplain after';
      final protected = p.protect(source);
      final tampered = protected.replaceFirst('\uE0001\uE001', '');
      final restored = p.restore(tampered);
      expect(restored, isNot(contains('[section')));
      expect(restored, contains('open text'));
      expect(restored, contains('plain after'));
    });

    test('a literal tag inside a code block survives the restore', () {
      final p = MarkupProtector();
      const source = '[code]syntax: [quote] opens a quote[/code] and tail';
      final protected = p.protect(source);
      // The engine passes every placeholder through untouched: the
      // round trip is intact, and the code block's own mention of the
      // tag is the source's literal content — the balancing pass must
      // not rewrite verbatim content it finds balanced-or-orphaned
      // inside the block.
      final restored = p.restore(protected);
      expect(restored, contains('[quote]'));
      expect(restored, contains('and tail'));
    });

  });
}
