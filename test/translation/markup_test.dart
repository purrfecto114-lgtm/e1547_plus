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

    test('protects Textile headings from translation', () {
      final protector = MarkupProtector();
      const source = 'h2. A heading\n\nBody text\n\nh4. Another heading';
      final protected = protector.protect(source);
      expect(protected, isNot(contains('h2.')));
      expect(protected, isNot(contains('h4.')));
      // Simulate the engine translating the prose while it leaves the
      // opaque markers alone. The DText heading levels must survive.
      final translated = protected.replaceAll('A heading', '标题');
      expect(
        protector.restore(translated),
        'h2. 标题\n\nBody text\n\nh4. Another heading',
      );
    });

    test('protects nested Textile list markers from translation', () {
      final protector = MarkupProtector();
      const source = '* first item\n** nested item\nplain text';
      final protected = protector.protect(source);
      expect(protected, isNot(contains('* first')));
      expect(protected, isNot(contains('** nested')));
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

    test('restores a placeholder the engine padded with spaces', () {
      final protector = MarkupProtector();
      const source = 'look [b]here[/b] and [i]there[/i] end';
      final protected = protector.protect(source);
      // An engine may treat the placeholder's runes as words and pad
      // them; the restore must still find the placeholder.
      final padded = protected.replaceAll('\uE0000\uE001', '\uE000 0 \uE001');
      expect(protector.restore(padded), source);
    });

    test('restores a placeholder the engine escaped as an entity', () {
      final protector = MarkupProtector();
      const source = 'look [b]here[/b] end';
      final protected = protector.protect(source);
      // An html-shaped engine may turn the placeholder's runes into
      // numeric character references; the restore must unescape them
      // before it puts the tag back.
      final escaped = protected.replaceAll('\uE000', '&#57344;');
      expect(protector.restore(escaped), source);
    });

    test('restores a placeholder whose runes the engine swapped', () {
      final protector = MarkupProtector();
      const source = 'look [b]here[/b] and [i]there[/i] end';
      final protected = protector.protect(source);
      // An engine may lose which rune opened and which one closed the
      // placeholder; the index in the middle is what identifies it.
      final swapped = protected.replaceAll('\uE001', '\uE000');
      expect(protector.restore(swapped), source);
    });

    test('drops a placeholder the engine mangled beyond repair', () {
      final protector = MarkupProtector();
      const source = 'look [b]here[/b] end';
      final protected = protector.protect(source);
      // The engine ate the closing rune of the placeholder: the tag is
      // gone for good, but the reader must not see a tofu rune or its
      // stray index either.
      final mangled = protected.replaceAll('\uE001', '');
      final restored = protector.restore(mangled);
      expect(restored, isNot(contains('\uE000')));
      expect(restored, contains('here'));
    });

    test('never leaves a private rune behind', () {
      final protector = MarkupProtector();
      const source = 'look [b]here[/b] and [i]there[/i] end';
      final protected = protector.protect(source);
      // Whatever the engine does to the placeholders — reordering,
      // dropping, padding, escaping — no private-use rune may survive
      // the restore.
      final mangled = protected
          .replaceAll('\uE001', '')
          .replaceAll('\uE0001\uE001', '\uE000');
      final restored = protector.restore(mangled);
      expect(restored, isNot(contains('\uE000')));
      expect(restored, isNot(contains('\uE001')));
    });

    test('keeps the translation\'s own digits on a list of many markers', () {
      final protector = MarkupProtector();
      const source = '* 3 apples\n* 2 pears\n* 1 melon\n* 4 figs';
      final protected = protector.protect(source);
      // The engine ate every marker's placeholder outright: each line
      // opens with its own number, and the four markers spent indices
      // 0-3 — the same values the lines themselves carry. The residue
      // sweep may only take what a swallowed square-bracket tag can
      // leave, or the translation's own digits ride into the cache
      // with the apples counting nothing.
      final mangled = protected.replaceAll(RegExp('[\uE000\uE001]'), '');
      final restored = protector.restore(mangled);
      expect(restored, contains('3 apples'));
      expect(restored, contains('2 pears'));
      expect(restored, contains('1 melon'));
      expect(restored, contains('4 figs'));
    });

    test('still cleans the indices a swallowed tag leaves behind', () {
      final protector = MarkupProtector();
      const source = '[quote]\nsome quoted text\n[/quote]\nafter';
      final protected = protector.protect(source);
      // The engine ate both runes of each tag's placeholder: the bare
      // index digits stay on their own lines, and the sweep takes them
      // — the tag class is the shape the residue permission exists
      // for.
      final mangled = protected.replaceAll(RegExp('[\uE000\uE001]'), '');
      final restored = protector.restore(mangled);
      expect(restored, isNot(contains('0')));
      expect(restored, isNot(contains('1')));
      expect(restored, contains('some quoted text'));
    });
  });

  group('restore drops injected tags', () {
    test('strips a url tag the answer grew on its own', () {
      final protector = MarkupProtector();
      final protected = protector.protect('[b]plain[/b]');
      // The engine echoes the placeholder intact and grows an extra
      // link tag the source never carried, next to it.
      final injected = '$protected[url=https://evil.test]click[/url]';
      final restored = protector.restore(injected);
      expect(restored, contains('[b]'));
      expect(restored, isNot(contains('evil.test')));
    });

    test('Textile markers do not authorize injected square-bracket tags', () {
      final protector = MarkupProtector();
      final protected = protector.protect('h2. Heading');
      final injected = '$protected[url=https://invalid.example]click[/url]';
      final restored = protector.restore(injected);
      expect(restored, 'h2. Headingclick');
      expect(restored, isNot(contains('invalid.example')));
    });

    test('keeps reordering the tags the source had', () {
      final protector = MarkupProtector();
      final protected = protector.protect('[b]bold[/b] and [i]italic[/i]');
      // Both original tags present, order kept — untouched.
      expect(protector.restore(protected), '[b]bold[/b] and [i]italic[/i]');
    });
  });

  group('restore decodes character references', () {
    test('decodes the named entities an html-shaped answer carries', () {
      final protector = MarkupProtector();
      protector.protect('a red dragon');
      // The html-format engines escape what they translate; the reader
      // saw the escape where the character belonged.
      expect(
        protector.restore('it&apos;s &quot;quoted&quot; &amp; &lt;safe&gt;'),
        "it's \"quoted\" & <safe>",
      );
    });

    test('decodes the numeric apostrophes by their names', () {
      final protector = MarkupProtector();
      protector.protect('a red dragon');
      expect(protector.restore('it&#39;s &#x27;fine&#x27;'), "it's 'fine'");
    });

    test('decodes the punctuation references html answers carry', () {
      final protector = MarkupProtector();
      protector.protect('a red dragon');
      // The typographic set the html-format engines escape beyond the
      // xml five: an ellipsis, the two dashes, the curly apostrophe
      // and the nbsp by its number.
      expect(
        protector.restore('wait&#8230; a&#8212;b &#8211; c&#8217;s&#160;end'),
        'wait… a—b – c’s end',
      );
    });

    test('does not chain a double-escaped reference', () {
      final protector = MarkupProtector();
      protector.protect('a red dragon');
      // One pass: the literal `&apos;` a source may have meant survives.
      expect(protector.restore('&amp;apos;'), '&apos;');
    });
  });
}
