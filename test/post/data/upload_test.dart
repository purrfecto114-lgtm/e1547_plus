import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/fake_e621.dart';

void main() {
  group('PostUploadRequest', () {
    late Directory tempDir;
    late File samplePng;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('upload-test-');
      samplePng = File('${tempDir.path}/sample.png')
        ..writeAsBytesSync([137, 80, 78, 71]);
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('validates file presence, extension, tags, and rating', () {
      expect(
        const PostUploadRequest(
          filePath: '',
          tagString: 'cat',
          rating: 's',
        ).validate(),
        isNotNull,
      );
      final badExt = File('${tempDir.path}/note.txt')..writeAsStringSync('hi');
      expect(
        PostUploadRequest(
          filePath: badExt.path,
          tagString: 'cat',
          rating: 's',
        ).validate(),
        isNotNull,
      );
      expect(
        PostUploadRequest(
          filePath: samplePng.path,
          tagString: '   ',
          rating: 's',
        ).validate(),
        isNotNull,
      );
      expect(
        PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat',
          rating: 'x',
        ).validate(),
        isNotNull,
      );
      expect(
        PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat solo',
          rating: 'q',
          parentId: 42,
        ).validate(),
        isNull,
      );
    });

    test('parses the synchronous upload response', () {
      final result = PostUploadResult.fromJson({
        'success': true,
        'post_id': 9999,
        'upload_id': 4242,
        'location': '/posts/9999',
      });
      expect(result.postId, 9999);
      expect(result.uploadId, 4242);
      expect(result.location, '/posts/9999');
    });

    test('parses the queued upload response of videos and large files', () {
      final result = PostUploadResult.fromJson({
        'success': true,
        'upload_id': 4242,
        'location': '/uploads/4242',
      });
      expect(result.postId, isNull);
      expect(result.uploadId, 4242);
      expect(result.location, '/uploads/4242');
    });

    test('uploads multipart payload to FakeE621 /uploads.json', () async {
      final fake = await FakeE621.start();
      addTearDown(fake.stop);

      final dio = Dio(BaseOptions(baseUrl: fake.url));
      final result = await uploadPost(
        dio,
        PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat solo',
          rating: 's',
          sources: const ['https://example.com/art'],
          description: 'sample upload',
        ),
      );
      expect(result.postId, 9999);
      expect(result.uploadId, 4242);
    });
  });

  group('sanitizeUploadTags', () {
    test('drops negations and search metatags, keeps category prefixes', () {
      final ({String cleaned, List<String> removed}) result =
          sanitizeUploadTags('cat -dog rating:e artist:alice pool:12');
      expect(result.cleaned, 'cat artist:alice');
      expect(result.removed, ['-dog', 'rating:e', 'pool:12']);
    });

    test('folds duplicates regardless of case and whitespace', () {
      final ({String cleaned, List<String> removed}) result =
          sanitizeUploadTags('  Cat   cat\nDOG ');
      expect(result.cleaned, 'cat dog');
      expect(result.removed, ['cat']);
    });

    test('leaves a clean tag string alone', () {
      final ({String cleaned, List<String> removed}) result =
          sanitizeUploadTags('cat dog');
      expect(result.cleaned, 'cat dog');
      expect(result.removed, isEmpty);
    });
  });
}
