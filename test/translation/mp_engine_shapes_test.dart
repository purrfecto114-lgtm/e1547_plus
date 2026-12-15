// 引擎占位符劣化的恢复回归测试（issue #59）
//
// The probes of 2026-12-14 against both google endpoints: the closing
// placeholder rune never survives the pipeline, duplicate placeholders
// answer collapsed, pairs answer displaced from their content, and
// digit+run debris rides along. Each shape below is one the engine
// actually answered.
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The engine's one guaranteed normalization: the closing rune comes
/// back as the opening one.
String _normalized(String protected) =>
    protected.replaceAll('\uE001', '\uE000');

void main() {
  group('restore survives the shapes the engine answers', () {
    test('a closer answered as its opener re-wraps the content', () {
      final p = MarkupProtector();
      const source = '[quote]Who is the biggest croc ever?[/quote]';
      final protected = p.protect(source);
      // The probe's answer: both placeholders carry index 0.
      final answer = protected
          .replaceAll('\uE001', '\uE000')
          .replaceFirst('\uE0001\uE000', '\uE0000\uE000');
      expect(p.restore(answer), '[quote]Who is the biggest croc ever?[/quote]');
    });

    test('the duplicated tail debris the first probe answered', () {
      final p = MarkupProtector();
      const source = '[quote]Who is the biggest croc ever?[/quote]';
      p.protect(source);
      // The verbatim answer of the first probe: normalized runes and
      // a stray `1` + rune riding after the closer.
      const answer = '\uE0000\uE000谁是有史以来最大的鳄鱼？\uE0001\uE0001\uE000';
      expect(p.restore(answer), '[quote]谁是有史以来最大的鳄鱼？[/quote]');
    });

    test('a pair displaced to the head keeps its content wrapped', () {
      final p = MarkupProtector();
      const source =
          '[quote=iridescent122]Is the person in the background '
          'referencing that stock image??????[/quote]I really hope so, '
          'given what you said.';
      p.protect(source);
      // The probe's answer: both placeholders at the head, the closer
      // collapsed to the opener's index.
      const answer =
          '\uE0000\uE0000\uE000背景中的人是否引用了该库存图片'
          '??????鉴于你所说的，我真的希望如此。';
      expect(
        p.restore(answer),
        '[quote=iridescent122]背景中的人是否引用了该库存图片??????'
        '鉴于你所说的，我真的希望如此。[/quote]',
      );
    });

    test('a pair displaced to the tail leaves the text alone, not a frame', () {
      final p = MarkupProtector();
      const source = '[quote]Who is the biggest croc ever?[/quote]';
      p.protect(source);
      // The shape the reporter's screenshot shows the cache holding:
      // the whole pair answered after the text, rendering the text
      // outside an empty frame.
      const answer = '谁是有史以来最大的鳄鱼？\uE0000\uE000\uE0001\uE000';
      expect(p.restore(answer), '谁是有史以来最大的鳄鱼？');
    });

    test('inline placeholders with normalized runes restore in place', () {
      final p = MarkupProtector();
      const source = '[b]bold[/b] and [quote]pool #5[/quote] tail';
      final answer = _normalized(p.protect(source));
      expect(p.restore(answer), '[b]bold[/b] and [quote]pool #5[/quote] tail');
    });

    test('a pair the source wrote empty renders nothing', () {
      final p = MarkupProtector();
      const source = '[quote][/quote] tail';
      final answer = _normalized(p.protect(source));
      // The source's own space after the pair survives: only the
      // frame is dropped, never the text around it.
      expect(p.restore(answer), ' tail');
    });
  });

  test(
    'the v12 sweep deletes degenerate rows and keeps healthy ones',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final repository = TranslationRepository(database: db);
      await repository.put(
        'google',
        'zh',
        'degenerate',
        '谁...？[quote][/quote]',
      );
      await repository.put('google', 'zh', 'runes', '文本 \uE0000\uE000 残留');
      await repository.put('google', 'zh', 'healthy', '[quote]谁...？[/quote]');
      // The migration's own statement, pinned here against drift's SQL
      // dialect: the shapes it forgets are exactly the artifacts the
      // mangled restores wrote, and nothing else.
      await db.customStatement('''
          DELETE FROM translations_table
          WHERE translation LIKE '%' || char(57344) || '%'
             OR translation LIKE '%' || char(57345) || '%'
             OR replace(translation, ' ', '') LIKE '%[quote][/quote]%'
             OR replace(translation, ' ', '') LIKE '%[spoiler][/spoiler]%'
             OR replace(translation, ' ', '') LIKE '%[spoilers][/spoilers]%'
             OR replace(translation, ' ', '') LIKE '%[section][/section]%'
             OR replace(translation, ' ', '') LIKE '%[code][/code]%';
          ''');
      expect(await repository.get('google', 'zh', 'degenerate'), isNull);
      expect(await repository.get('google', 'zh', 'runes'), isNull);
      expect(
        await repository.get('google', 'zh', 'healthy'),
        '[quote]谁...？[/quote]',
      );
      await db.close();
    },
  );
}
