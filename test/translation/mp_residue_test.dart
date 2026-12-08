// 占位符残留数字清理的回归测试
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkupProtector residual index cleanup', () {
    test('cleans the bare index an engine leaves for a quote block', () {
      final p = MarkupProtector();
      const source = '[quote]User said:[/quote]\nhello there friend';
      p.protect(source);
      // The engine ate both runes of placeholder 0; its digit stays.
      expect(p.restore('0 你好朋友'), '你好朋友');
    });

    test('cleans a mid-text residue that follows whitespace', () {
      final p = MarkupProtector();
      const source = 'before [b]bold[/b] after';
      p.protect(source);
      // Placeholder 0 sat between words; only its digit survived.
      expect(p.restore('以前 0 之后'), '以前 之后');
    });

    test('keeps the translation own numbers', () {
      final p = MarkupProtector();
      const source = '[quote]said[/quote] numbers';
      p.protect(source);
      // A digit run the source placeholders do not account for is the
      // translation's own number, not residue.
      expect(p.restore('第 3 页'), '第 3 页');
    });

    test('keeps digits that are part of a word', () {
      final p = MarkupProtector();
      const source = '[quote]said[/quote] words';
      p.protect(source);
      // Digits inside a word never match the residue pattern.
      expect(p.restore('mp3 player'), 'mp3 player');
    });

    test('cleans only indices the text actually had', () {
      final p = MarkupProtector();
      const source = '[quote]a[/quote]';
      p.protect(source);
      // Index 5 never existed — one placeholder — so its digit is a
      // translation's own number and stays.
      expect(p.restore('5 星好评'), '5 星好评');
    });

    test('a full round trip through the protector still restores', () {
      final p = MarkupProtector();
      const source = '[quote]User said:[/quote]\nhello there friend';
      final protected = p.protect(source);
      expect(p.restore(protected), source);
    });
  });
}
