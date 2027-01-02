import 'dart:io';

import 'package:e1547/post/post.dart';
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

/// A request carrying every field a draft must preserve, named by [tag].
PostUploadRequest _request(String tag) => PostUploadRequest(
  filePath: '/tmp/$tag.png',
  tagString: 'cat $tag',
  rating: 'e',
  sources: ['https://example.com/$tag'],
  description: 'draft $tag',
  parentId: 7,
);

void main() {
  late Directory root;
  late File storeFile;

  setUpAll(() async {
    root = await Directory.systemTemp.createTemp('upload-drafts-test-');
    PathProviderPlatform.instance = _TempPathProvider(root);
    storeFile = File('${root.path}/upload_drafts.json');
  });

  tearDownAll(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  setUp(() async {
    // The unreadable-store test leaves a directory behind; clear it all.
    for (final FileSystemEntity entity in root.listSync()) {
      entity.deleteSync(recursive: true);
    }
  });

  group('UploadDraftStore', () {
    test('lists the newest draft first with its fields intact', () async {
      await UploadDraftStore.save(_request('first'));
      final PostUploadDraft second = await UploadDraftStore.save(
        _request('second'),
        reason: UploadDraftReason.precheck,
      );
      final List<PostUploadDraft> drafts = await UploadDraftStore.list();
      expect(drafts.map((d) => d.tagString), ['cat second', 'cat first']);
      final PostUploadDraft draft = drafts.first;
      expect(draft.id, second.id);
      expect(draft.filePath, '/tmp/second.png');
      expect(draft.rating, 'e');
      expect(draft.sources, ['https://example.com/second']);
      expect(draft.description, 'draft second');
      expect(draft.parentId, 7);
      expect(draft.asPending, isFalse);
      expect(draft.reason, UploadDraftReason.precheck);
      expect(draft.updatedAt, second.updatedAt);
      expect(draft.toRequest().sources, ['https://example.com/second']);
    });

    test('an existingId replaces the earlier draft', () async {
      final PostUploadDraft first = await UploadDraftStore.save(
        _request('first'),
      );
      await UploadDraftStore.save(_request('second'));
      await UploadDraftStore.save(_request('third'), existingId: first.id);
      final List<PostUploadDraft> drafts = await UploadDraftStore.list();
      expect(drafts.length, 2);
      expect(drafts.first.id, first.id);
      expect(drafts.first.tagString, 'cat third');
      expect(drafts.last.tagString, 'cat second');
    });

    test('removes a draft by id', () async {
      final PostUploadDraft first = await UploadDraftStore.save(
        _request('first'),
      );
      await UploadDraftStore.save(_request('second'));
      await UploadDraftStore.remove(first.id);
      final List<PostUploadDraft> drafts = await UploadDraftStore.list();
      expect(drafts.map((d) => d.tagString), ['cat second']);
      await UploadDraftStore.clear();
      expect(await UploadDraftStore.list(), isEmpty);
    });

    test('keeps twenty drafts and drops the oldest', () async {
      for (int i = 0; i < UploadDraftStore.maxDrafts + 3; i++) {
        await UploadDraftStore.save(_request('draft_$i'));
      }
      final List<PostUploadDraft> drafts = await UploadDraftStore.list();
      expect(drafts.length, UploadDraftStore.maxDrafts);
      expect(drafts.first.tagString, 'cat draft_22');
      expect(drafts.last.tagString, 'cat draft_3');
    });

    test('reads a corrupted or blank file as empty', () async {
      await storeFile.writeAsString('{');
      expect(await UploadDraftStore.list(), isEmpty);
      await storeFile.writeAsString('   ');
      expect(await UploadDraftStore.list(), isEmpty);
    });

    test('skips entries that carry neither a file nor an id', () async {
      await storeFile.writeAsString(
        '[{"tag_string": "cat"}, "junk", 7, {"id": "1", "tag_string": "dog"}]',
      );
      final List<PostUploadDraft> drafts = await UploadDraftStore.list();
      expect(drafts.map((d) => d.tagString), ['dog']);
    });

    test('leaves the file alone when it cannot be read', () async {
      // A directory where the file should be: every read fails.
      final Directory blocker = Directory(storeFile.path)..createSync();
      await UploadDraftStore.save(_request('first'));
      await UploadDraftStore.remove('1');
      await UploadDraftStore.clear();
      expect(blocker.existsSync(), isTrue);
      expect(File('${storeFile.path}.tmp').existsSync(), isFalse);
      expect(await UploadDraftStore.list(), isEmpty);
    });
  });
}
