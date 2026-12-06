import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkupProtector', () {
    test('protects a quoted block and restores it', () {
      final protector = MarkupProtector();
      const source = 'look at this: [quote]original words[/quote] end';
      final protected = protector.protect(source);
      expect(protected, isNot(contains('[quote]')));
      expect(protector.restore(protected), source);
    });

    test('protects a url link and keeps its label', () {
      final protector = MarkupProtector();
      const source = 'see [url=https://e621.net]the site[/url] please';
      final protected = protector.protect(source);
      expect(protected, isNot(contains('https://e621.net')));
      expect(protected, contains('the site'));
      expect(protector.restore(protected), source);
    });

    test('round trips a plain string unchanged', () {
      final protector = MarkupProtector();
      const source = 'a plain sentence with no markup at all';
      expect(protector.protect(source), source);
    });

    test('keeps the placeholders of two texts apart', () {
      final first = MarkupProtector();
      final second = MarkupProtector();
      final protected = first.protect('one [b]bold[/b] text');
      second.protect('two [quote]words[/quote] text');
      // The translation rewrote the prose but kept the placeholder.
      final translated = protected.replaceAll('one', '一');
      expect(first.restore(translated), contains('[b]'));
    });
  });
}
