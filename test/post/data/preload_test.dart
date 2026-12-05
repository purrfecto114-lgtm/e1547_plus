import 'dart:async';

import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';

import '../../_support/posts.dart';
import '../../_support/video.dart';

/// A cache manager that records every getSingleFile url: the file
/// prefetch goes through it, so its log is the list of positions the
/// prefetch actually reached.
class RecordingCacheManager implements BaseCacheManager {
  RecordingCacheManager({this.waitForDownload});

  final Future<void>? waitForDownload;
  final List<String> requested = [];
  final _files = MemoryFileSystem();

  @override
  Future<File> getSingleFile(
    String url, {
    String? key,
    Map<String, String> headers = const {},
  }) async {
    requested.add(url);
    final download = waitForDownload;
    if (download != null) await download;
    return _files.file(url)..writeAsBytesSync([1]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} only serves files');
}

/// The neighbour prefetch judges before it acts: only actual video
/// neighbours with a file are pooled, and only while the auto-loading
/// setting asks for it. Assertions query the pool with auto-loading
/// off, so a pooled neighbour shows its loaded media while an unpooled
/// url answers as deferred.
void main() {
  late VideoService videos;
  late Settings settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    settings = Settings(await SharedPreferences.getInstance());
    settings.autoLoadVideos.value = true;
    videos = fakeVideoService();
  });

  // The video pool is process-global: the prefetched players must not
  // leak into other test files' pool assertions.
  tearDown(() {
    for (final String url in [
      'https://cdn.example.org/1.mp4',
      'https://cdn.example.org/2.mp4',
      'https://cdn.example.org/3.mp4',
      'https://cdn.example.org/1.jpg',
      'https://cdn.example.org/2.jpg',
    ]) {
      videos.unloadVideo(url);
    }
    videos.dispose();
  });

  Future<void> pumpPreload(
    WidgetTester tester, {
    required int index,
    required List<Post> posts,
  }) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ListenableProvider<VideoService>.value(value: videos),
          Provider<Settings>.value(value: settings),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              preloadNeighborVideos(
                context: context,
                index: index,
                posts: posts,
              );
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Post videoPost(int id) =>
      samplePost(id: id, file: 'https://cdn.example.org/$id.mp4', ext: 'mp4');

  Post imagePost(int id) => samplePost(
    id: id,
    file: 'https://cdn.example.org/$id.jpg',
    preview: 'https://cdn.example.org/$id-preview.jpg',
  ).copyWith(sample: 'https://cdn.example.org/$id-sample.jpg');

  Future<BuildContext> imageContext(
    WidgetTester tester,
    RecordingCacheManager manager,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Provider<BaseCacheManager>.value(
        value: manager,
        child: MaterialApp(home: SizedBox(key: key)),
      ),
    );
    return key.currentContext!;
  }

  testWidgets('video neighbours on both sides are pooled and loaded', (
    tester,
  ) async {
    await pumpPreload(
      tester,
      index: 1,
      posts: [videoPost(1), imagePost(2), videoPost(3)],
    );
    expect(
      videos.getVideo('https://cdn.example.org/1.mp4', autoLoad: false)!.media,
      'https://cdn.example.org/1.mp4',
    );
    expect(
      videos.getVideo('https://cdn.example.org/3.mp4', autoLoad: false)!.media,
      'https://cdn.example.org/3.mp4',
    );
  });

  testWidgets('an image neighbour and a missing side load nothing', (
    tester,
  ) async {
    await pumpPreload(tester, index: 0, posts: [videoPost(1), imagePost(2)]);
    // The neighbour at index 1 is an image, the one at index -1 does
    // not exist: nothing was loaded by the prefetch. (Querying the pool
    // parks a deferred player on the url, but its media stays empty.)
    final stray = videos.getVideo(
      'https://cdn.example.org/1.mp4',
      autoLoad: false,
    );
    expect(stray!.media, isNull);
    expect(
      videos.getVideo('https://cdn.example.org/2.jpg', autoLoad: false)?.media,
      isNull,
    );
  });

  testWidgets('the setting off keeps the neighbours deferred', (tester) async {
    settings.autoLoadVideos.value = false;
    await pumpPreload(tester, index: 1, posts: [videoPost(1), videoPost(2)]);
    expect(
      videos.getVideo('https://cdn.example.org/1.mp4', autoLoad: false)?.media,
      isNull,
    );
    expect(
      videos.getVideo('https://cdn.example.org/2.mp4', autoLoad: false)?.media,
      isNull,
    );
  });

  for (final capacity in [1, 2]) {
    testWidgets('a pool of $capacity reserves space for the visible video', (
      tester,
    ) async {
      videos.dispose();
      videos = fakeVideoService(maxLoaded: capacity);
      await pumpPreload(
        tester,
        index: 1,
        posts: [videoPost(1), imagePost(2), videoPost(3)],
      );

      const next = 'https://cdn.example.org/3.mp4';
      final forward = videos.getVideo(next, autoLoad: false);
      expect(forward!.media, capacity == 2 ? next : null);
      final backward = videos.getVideo(
        'https://cdn.example.org/1.mp4',
        autoLoad: false,
      );
      expect(backward!.media, isNull);
    });
  }

  testWidgets('rapid paging prefetches only the next sample after settling', (
    tester,
  ) async {
    final manager = RecordingCacheManager();
    final context = await imageContext(tester, manager);
    final prefetch = PostImagePrefetch();
    final posts = [imagePost(1), imagePost(2), imagePost(3), imagePost(4)];
    prefetch.next(context: context, index: 0, posts: posts);
    await tester.pump(const Duration(milliseconds: 100));
    prefetch.next(context: context, index: 1, posts: posts);
    await tester.pump(const Duration(milliseconds: 200));

    expect(manager.requested, ['https://cdn.example.org/3-sample.jpg']);
  });

  testWidgets('a sample pointing to the original falls back to a preview', (
    tester,
  ) async {
    final manager = RecordingCacheManager();
    final context = await imageContext(tester, manager);
    final prefetch = PostImagePrefetch();
    final post = imagePost(2);
    prefetch.next(
      context: context,
      index: 0,
      posts: [
        imagePost(1),
        post.copyWith(sample: post.file),
      ],
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(manager.requested, ['https://cdn.example.org/2-preview.jpg']);
  });

  testWidgets('an original-only neighbor cancels a pending prefetch', (
    tester,
  ) async {
    final manager = RecordingCacheManager();
    final context = await imageContext(tester, manager);
    final prefetch = PostImagePrefetch();
    final posts = [
      imagePost(1),
      imagePost(2),
      samplePost(id: 3, file: 'https://cdn.example.org/3.jpg'),
    ];
    prefetch.next(context: context, index: 0, posts: posts);
    prefetch.next(context: context, index: 1, posts: posts);
    await tester.pump(const Duration(milliseconds: 200));
    expect(manager.requested, isEmpty);
  });

  testWidgets('an in-flight prefetch does not start another download', (
    tester,
  ) async {
    final download = Completer<void>();
    final manager = RecordingCacheManager(waitForDownload: download.future);
    final context = await imageContext(tester, manager);
    final prefetch = PostImagePrefetch();
    final posts = [imagePost(1), imagePost(2), imagePost(3)];
    prefetch.next(context: context, index: 0, posts: posts);
    await tester.pump(const Duration(milliseconds: 200));
    prefetch.next(context: context, index: 1, posts: posts);
    await tester.pump(const Duration(milliseconds: 200));
    download.complete();
    await tester.pump();

    expect(manager.requested, ['https://cdn.example.org/2-sample.jpg']);
  });

  testWidgets('disposing a gallery cancels a pending preview', (tester) async {
    final manager = RecordingCacheManager();
    final context = await imageContext(tester, manager);
    final prefetch = PostImagePrefetch();
    prefetch.next(
      context: context,
      index: 0,
      posts: [imagePost(1), imagePost(2)],
      preferPreview: true,
    );
    prefetch.dispose();
    await tester.pump(const Duration(milliseconds: 200));

    expect(manager.requested, isEmpty);
  });
}
