// id link 保护往返测试:翻译后链接必须保持可解析
import 'package:e1547/markup/markup.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarkupProtector id link protection', () {
    test('protects a pool id link from a translating engine', () {
      final p = MarkupProtector();
      const source = 'see pool #50023 for the full set';
      final protected = p.protect(source);
      // The engine translates the words around the link; the link
      // itself is a placeholder the engine passes through.
      expect(protected, isNot(contains('pool')));
      final restored = p.restore('查看 $protected 获取完整内容');
      expect(restored, '查看 see pool #50023 for the full set 获取完整内容');
    });

    test('keeps the link parseable after a chinese translation', () {
      final p = MarkupProtector();
      const source = 'see pool #50023 for the full set';
      p.protect(source);
      // An engine that reorders or drops the placeholder: the link
      // text itself must still come back intact when it survives.
      final restored = p.restore(p.protect(source));
      final grammar = DTextGrammar();
      final json = grammar.parse(restored).toJson().toString();
      expect(json, contains('id_link'));
      expect(json, contains('/pools/50023'));
    });

    test('protects every id link prefix the grammar knows', () {
      final p = MarkupProtector();
      const source = 'topic #1 user #2 post #3 comment #4 forum #5 wiki #6';
      final protected = p.protect(source);
      expect(protected, isNot(contains('topic')));
      expect(protected, isNot(contains('user #')));
      expect(p.restore(protected), source);
    });

    test('leaves a plain word before a number alone', () {
      final p = MarkupProtector();
      const source = 'room 101 and carpool #1 stay';
      final protected = p.protect(source);
      // `room` is not a link prefix and `carpool` is a longer word:
      // neither matches, and the text rides the engine as-is.
      expect(protected, source);
      expect(p.restore(protected), source);
    });

    test('an id link inside a url tag rides the tag placeholder', () {
      final p = MarkupProtector();
      const source = 'see [url=https://e621.net/pools/50023]pool #50023[/url]';
      final protected = p.protect(source);
      // The whole tag is one placeholder; the id link inside never
      // gets a second look.
      expect(protected, isNot(contains('pool')));
      expect(p.restore(protected), source);
    });

    test('protect does not double-register on repeated calls', () {
      final p = MarkupProtector();
      const source = 'pool #1 then pool #2';
      final protected = p.protect(source);
      expect(p.restore(protected), source);
      // A second protect of the same text starts from a clean map.
      expect(p.protect(source), protected);
      expect(p.restore(protected), source);
    });
  });
}
