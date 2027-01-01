import 'dart:io';

import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Points the draft store at a throwaway directory.
class _TempPathProvider extends PathProviderPlatform {
  _TempPathProvider(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async => root.path;
}

void main() {
  late Directory root;

  setUpAll(() async {
    root = await Directory.systemTemp.createTemp('drafts-test-');
    PathProviderPlatform.instance = _TempPathProvider(root);
  });

  tearDownAll(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  setUp(() async {
    for (final File file in root.listSync().whereType<File>()) {
      file.deleteSync();
    }
  });

  group('TextEditorDraftStore', () {
    test('keeps the newest draft first and retires one by text', () async {
      await TextEditorDraftStore.save(key: 'post_1', text: 'first');
      await TextEditorDraftStore.save(key: 'post_2', text: 'second');
      await TextEditorDraftStore.save(key: 'post_1', text: 'third');
      final List<TextEditorDraft> drafts = await TextEditorDraftStore.list();
      expect(drafts.map((d) => d.text), ['third', 'second', 'first']);

      await TextEditorDraftStore.removeWhere(key: 'post_1', text: 'first');
      expect((await TextEditorDraftStore.list()).map((d) => d.text), [
        'third',
        'second',
      ]);
    });

    test(
      'moves the same text for a key to the front instead of copying',
      () async {
        await TextEditorDraftStore.save(key: 'post_1', text: 'same');
        await TextEditorDraftStore.save(key: 'post_2', text: 'other');
        await TextEditorDraftStore.save(key: 'post_1', text: 'same');
        final List<TextEditorDraft> drafts = await TextEditorDraftStore.list();
        expect(drafts.length, 2);
        expect(drafts.first.key, 'post_1');
      },
    );

    test('keeps twenty drafts and drops the oldest', () async {
      for (int i = 0; i < TextEditorDraftStore.maxDrafts + 3; i++) {
        await TextEditorDraftStore.save(key: 'post_$i', text: 'draft $i');
      }
      final List<TextEditorDraft> drafts = await TextEditorDraftStore.list();
      expect(drafts.length, TextEditorDraftStore.maxDrafts);
      expect(drafts.first.text, 'draft 22');
      expect(drafts.last.text, 'draft 3');
    });

    test('ignores blank text and survives a corrupted file', () async {
      await TextEditorDraftStore.save(key: 'post_1', text: '   ');
      expect(await TextEditorDraftStore.list(), isEmpty);

      await File('${root.path}/text_editor_drafts.json').writeAsString('{');
      expect(await TextEditorDraftStore.list(), isEmpty);
    });
  });
}
