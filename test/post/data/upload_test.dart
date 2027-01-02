import 'dart:io';

import 'package:dio/dio.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/fake_e621.dart';

/// A server rejection as Dio hands it to the upload form.
DioException _rejection(int status, Map<String, Object?> body) {
  final RequestOptions options = RequestOptions(path: '/uploads.json');
  return DioException(
    requestOptions: options,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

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

    test('does not ask for pending by default', () {
      const PostUploadRequest request = PostUploadRequest(
        filePath: 'a.png',
        tagString: 'cat',
        rating: 's',
      );
      expect(request.asPending, isFalse);
    });

    group('precheck', () {
      const List<String> sources = ['https://example.com/art'];

      test('a clean request yields no findings', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat dog solo female',
          rating: 's',
          sources: sources,
        ).precheck();
        expect(result.items, isEmpty);
        expect(result.tagCount, 4);
      });

      test('too few tags warn with the count over the minimum', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat dog solo',
          rating: 's',
          sources: sources,
        ).precheck();
        expect(result.hasBlockers, isFalse);
        final PostUploadCheckItem warning = result.warnings.single;
        expect(warning.warning, PostUploadWarning.lowTagCount);
        expect(warning.detail, startsWith('3/'));
      });

      test('counts only the tags the server would file', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat Dog dog -female rating:e',
          rating: 's',
          sources: sources,
        ).precheck();
        expect(result.tagCount, 2);
        expect(
          result.warnings.map((e) => e.warning),
          contains(PostUploadWarning.lowTagCount),
        );
      });

      test('blank sources warn', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat dog solo female',
          rating: 's',
          sources: const ['  '],
        ).precheck();
        expect(result.warnings.map((e) => e.warning), [
          PostUploadWarning.missingSource,
        ]);
      });

      test('avoid posting tags warn', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: samplePng.path,
          tagString: 'cat dog solo avoid_posting',
          rating: 's',
          sources: sources,
        ).precheck();
        final PostUploadCheckItem warning = result.warnings.single;
        expect(warning.warning, PostUploadWarning.dnpTag);
        expect(warning.detail, 'avoid_posting');
      });

      test('a missing file blocks the submit', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: '${tempDir.path}/missing.png',
          tagString: 'cat dog solo female',
          rating: 's',
          sources: sources,
        ).precheck();
        expect(result.hasBlockers, isTrue);
        expect(result.blockers.single.error, PostUploadError.fileMissing);
      });

      test('a preview that skips the file check has no blocker', () {
        final PostUploadPrecheckResult result = PostUploadRequest(
          filePath: '${tempDir.path}/missing.png',
          tagString: 'cat dog solo',
          rating: 's',
        ).precheck(checkFile: false);
        expect(result.hasBlockers, isFalse);
        // The guideline checks still run for the preview.
        expect(result.warnings, isNotEmpty);
      });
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

  group('PostUploadDraft', () {
    test('round trips through json', () {
      final PostUploadDraft draft = PostUploadDraft(
        id: '7',
        filePath: '/tmp/a.png',
        tagString: 'cat dog',
        rating: 'e',
        sources: const ['https://example.com/a', 'https://example.com/b'],
        description: 'description',
        parentId: 42,
        asPending: true,
        updatedAt: DateTime.utc(2026, 8, 12, 18, 35, 37, 863, 456),
        reason: UploadDraftReason.quota,
      );
      expect(PostUploadDraft.fromJson(draft.toJson()).toJson(), draft.toJson());
      // The api style parent id survives as well.
      expect(
        PostUploadDraft.fromJson({
          ...draft.toJson(),
          'parent_id': '42',
        }).parentId,
        42,
      );
    });
  });

  group('UploadQuotaStatus', () {
    test('fetches the slots the server already counted', () async {
      final fake = await FakeE621.start();
      addTearDown(fake.stop);
      final dio = Dio(BaseOptions(baseUrl: fake.url));
      // The fake answers `/users/<name>.json` from its signed-in user record.
      final Map<String, Object?> user = fake.state.user;
      final String username = user['name']! as String;

      user['upload_slots'] = 0;
      final UploadQuotaStatus? exhausted = await fetchUploadQuotaStatus(
        dio,
        username: username,
      );
      expect(exhausted!.isExhausted, isTrue);
      expect(exhausted.remaining, 0);

      // An unrestricted account: the server reports no slot count.
      user['upload_slots'] = null;
      user['upload_karma_free'] = true;
      final UploadQuotaStatus? free = await fetchUploadQuotaStatus(
        dio,
        username: username,
      );
      expect(free!.canUploadFree, isTrue);
      expect(free.remaining, isNull);
      expect(free.isExhausted, isFalse);

      // One user lookup per fetch; no pending post count request.
      expect(
        fake.requests.map((e) => e.path),
        everyElement('/users/$username.json'),
      );
    });

    test('answers null when the lookup fails', () async {
      final fake = await FakeE621.start();
      addTearDown(fake.stop);
      fake.failing = true;
      final UploadQuotaStatus? status = await fetchUploadQuotaStatus(
        Dio(BaseOptions(baseUrl: fake.url)),
      );
      expect(status, isNull);
    });

    test('passes cancellation on instead of answering null', () async {
      final fake = await FakeE621.start();
      addTearDown(fake.stop);
      final CancelToken token = CancelToken()..cancel();
      await expectLater(
        fetchUploadQuotaStatus(
          Dio(BaseOptions(baseUrl: fake.url)),
          cancelToken: token,
        ),
        throwsA(isA<DioException>()),
      );
    });
  });

  group('isUploadLimitError', () {
    test('recognises the upload limit message behind a 412', () {
      expect(
        isUploadLimitError(
          _rejection(412, {'error': 'Uploader have reached your upload limit'}),
        ),
        isTrue,
      );
      expect(
        isUploadLimitError(
          _rejection(412, {
            'message': 'Uploader have reached your Upload Limit',
          }),
        ),
        isTrue,
      );
    });

    test('other 412 rejections are not the limit', () {
      expect(
        isUploadLimitError(_rejection(412, {'error': 'post #123 exists'})),
        isFalse,
      );
    });

    test('other statuses are not the limit', () {
      expect(
        isUploadLimitError(
          _rejection(500, {'error': 'Uploader have reached your upload limit'}),
        ),
        isFalse,
      );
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
