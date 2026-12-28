import 'dart:async';
import 'dart:io';

import 'package:cached_query/cached_query.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/client/client.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/settings/settings.dart';
import 'package:e1547/shared/shared.dart';
import 'package:e1547/task/task.dart';
import 'package:e1547/traits/traits.dart';
// ignore: depend_on_referenced_packages
import 'package:file/local.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notified_preferences/notified_preferences.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../_support/harness.dart';
import '../../_support/posts.dart';

class FakeCacheManager implements BaseCacheManager {
  FakeCacheManager({FileInfo? cached}) : _cached = cached;

  final FileInfo? _cached;

  @override
  Future<FileInfo?> getFileFromCache(
    String url, {
    bool ignoreMemCache = false,
  }) async => _cached;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class GatedTaskRepository extends TaskRepository {
  GatedTaskRepository({required super.database, required this.gate});

  final Completer<void> gate;

  @override
  Future<Task?> claimNext({int? identity, Set<TaskAction>? actions}) async {
    await gate.future;
    return super.claimNext(identity: identity, actions: actions);
  }
}

/// An adapter that mimics an in-flight favorite request: it stays put until
/// its token is canceled, at which point it aborts with a cancel exception
/// like a real aborted transfer.
class GatedFavoriteAdapter implements HttpClientAdapter {
  final Completer<void> started = Completer<void>();
  final Completer<void> aborted = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.contains('/favorites')) {
      started.complete();
      await cancelFuture;
      if (!aborted.isCompleted) aborted.complete();
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.cancel,
      );
    }
    fail('unexpected request: ${options.uri}');
  }

  @override
  void close({bool force = false}) {}
}

/// A fetcher that mimics an in-flight network transfer: it reports progress,
/// then stays put until its token is canceled, at which point it aborts with a
/// cancel exception like a real aborted transfer.
class FakeTransfer {
  final Completer<void> started = Completer<void>();
  final Completer<void> aborted = Completer<void>();

  DownloadFileFetcher get fetcher => (url, token, onProgress) async {
    onProgress?.call(30, 100);
    started.complete();
    await token.whenCancel;
    if (!aborted.isCompleted) aborted.complete();
    throw DioException(
      requestOptions: RequestOptions(path: url),
      type: DioExceptionType.cancel,
    );
  };
}

/// The cache path helper resolves against the platform's temp directory;
/// tests pin it to a scratch directory they own.
class _TempPathProvider extends PathProviderPlatform {
  String? _path;

  @override
  Future<String?> getTemporaryPath() async => _path ??=
      (await Directory.systemTemp.createTemp('e1547-controller-test')).path;
}

void main() {
  late AppDatabase sqlite;
  late TaskRepository repository;
  late ValueNotifier<Traits> traits;
  late Client client;
  late Settings settings;
  late int identity;

  setUpAll(() {
    PathProviderPlatform.instance = _TempPathProvider();
  });

  setUp(() async {
    await initializeTestApp();
    SharedPreferences.setMockInitialValues({});
    sqlite = AppDatabase(NativeDatabase.memory());
    repository = TaskRepository(database: sqlite);
    identity = (await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net', username: 'tester'))).id;
    traits = ValueNotifier(
      Traits(
        id: identity,
        userId: null,
        denylist: [],
        homeTags: '',
        avatar: null,
        perPage: null,
      ),
    );
    client = Client(
      identity: Identity(
        id: identity,
        host: 'e621.net',
        username: null,
        headers: null,
      ),
      traits: traits,
      storage: AppStorage(
        preferences: await SharedPreferences.getInstance(),
        temporaryFiles: '.',
        queryCache: CachedQuery.asNewInstance(),
        sqlite: sqlite,
      ),
    );
    // The fake clock would otherwise leave dio's timeout timers pending
    // on requests that are still in flight when the test ends.
    client.dio.options.connectTimeout = null;
    client.dio.options.receiveTimeout = null;
    settings = Settings(await SharedPreferences.getInstance());
  });

  tearDown(() async {
    traits.dispose();
    await sqlite.close();
  });

  TasksController controller({
    BaseCacheManager? cacheManager,
    TaskRepository? taskRepository,
    DownloadFileFetcher? fileFetcher,
    FileExporter? exporter,
  }) => TasksController(
    repository: taskRepository ?? repository,
    client: client,
    cacheManager: cacheManager ?? FakeCacheManager(),
    settings: settings,
    identity: identity,
    fileFetcher:
        fileFetcher ??
        (url, token, onProgress) =>
            fail('this test should not start a download'),
    exporter: exporter ?? exportDownloadFile,
  );

  TaskRequest downloadRequest(String fileName) => TaskRequest(
    action: TaskAction.download,
    postId: 1,
    metadata: TaskMetadata(
      fileUrl: 'https://example.com/$fileName',
      fileName: fileName,
    ),
  );

  File fetchableFile(String path) {
    final file = File(path);
    file.createSync(recursive: true);
    file.writeAsBytesSync([1, 2, 3]);
    return file;
  }

  test('a finished download keeps its file as the local cache copy', () async {
    final dir = await Directory.systemTemp.createTemp('task-keep');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        final file = await cachedDownloadFile(url);
        await file.parent.create(recursive: true);
        file.writeAsBytesSync([1, 2, 3]);
        return file;
      },
    );
    addTearDown(instance.dispose);

    final task = await instance.enqueue(downloadRequest('kept.webm'));
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.completed);
    // the local cache copy survives the export: the local tab lists it
    final cacheFile = await cachedDownloadFile('https://example.com/kept.webm');
    expect(cacheFile.existsSync(), isTrue);
  });

  test('a failed export leaves no cache copy behind', () async {
    final dir = await Directory.systemTemp.createTemp('task-fail');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        final file = await cachedDownloadFile(url);
        await file.parent.create(recursive: true);
        file.writeAsBytesSync([1, 2, 3]);
        return file;
      },
      exporter:
          ({
            required file,
            required directory,
            folderName,
            fileName,
            onDirectoryChanged,
          }) => throw Exception('saving to the gallery failed'),
    );
    addTearDown(instance.dispose);

    final task = await instance.enqueue(downloadRequest('failed.webm'));
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.failed);
    final cacheFile = await cachedDownloadFile(
      'https://example.com/failed.webm',
    );
    // the delete rides the finally as an unawaited future; wait it out
    for (var i = 0; i < 50 && cacheFile.existsSync(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(cacheFile.existsSync(), isFalse);
  });

  test('clearLocalCache removes the copies and the completed tasks', () async {
    final dir = await Directory.systemTemp.createTemp('task-clear');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        final file = await cachedDownloadFile(url);
        await file.parent.create(recursive: true);
        file.writeAsBytesSync([1, 2, 3]);
        return file;
      },
    );
    addTearDown(instance.dispose);

    final first = await instance.enqueue(downloadRequest('first.webm'));
    final second = await instance.enqueue(downloadRequest('second.webm'));
    final canceled = await instance.enqueue(downloadRequest('gone.webm'));
    await instance.cancel(canceled.id);
    await pumpEventQueue();

    await instance.clearLocalCache();

    expect(
      (await cachedDownloadFile('https://example.com/first.webm')).existsSync(),
      isFalse,
    );
    expect(
      (await cachedDownloadFile(
        'https://example.com/second.webm',
      )).existsSync(),
      isFalse,
    );
    expect(await repository.readStatus(first.id), isNull);
    expect(await repository.readStatus(second.id), isNull);
    // canceled tasks are not local entries; they stay until dismissed
    expect(await repository.readStatus(canceled.id), TaskStatus.canceled);
  });

  test(
    'clearLocalCache preserves cache files of non-completed tasks',
    () async {
      final dir = await Directory.systemTemp.createTemp('task-clear-completed');
      addTearDown(() => dir.delete(recursive: true));
      settings.downloadPath.value = dir.path;
      // this test exercises the visible, gallery-exporting flow
      settings.hideDownloadsFromGallery.value = false;

      final instance = controller(
        fileFetcher: (url, token, onProgress) async {
          final file = await cachedDownloadFile(url);
          await file.parent.create(recursive: true);
          file.writeAsBytesSync([1, 2, 3]);
          return file;
        },
      );
      addTearDown(instance.dispose);

      final done = await instance.enqueue(downloadRequest('done.webm'));
      final kept = await instance.enqueue(downloadRequest('kept.webm'));
      await pumpEventQueue();
      await repository.markFailed(kept.id, 'boom');

      await instance.clearLocalCache();

      expect(
        (await cachedDownloadFile(
          'https://example.com/done.webm',
        )).existsSync(),
        isFalse,
      );
      expect(await repository.readStatus(done.id), isNull);
      expect(
        (await cachedDownloadFile(
          'https://example.com/kept.webm',
        )).existsSync(),
        isTrue,
      );
      expect(await repository.readStatus(kept.id), TaskStatus.failed);
    },
  );

  test('removeLocalCache removes one copy with its task', () async {
    final dir = await Directory.systemTemp.createTemp('task-remove');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        final file = await cachedDownloadFile(url);
        await file.parent.create(recursive: true);
        file.writeAsBytesSync([1, 2, 3]);
        return file;
      },
    );
    addTearDown(instance.dispose);

    final first = await instance.enqueue(downloadRequest('first.webm'));
    final second = await instance.enqueue(downloadRequest('second.webm'));
    await pumpEventQueue();

    await instance.removeLocalCache(first);

    expect(
      (await cachedDownloadFile('https://example.com/first.webm')).existsSync(),
      isFalse,
    );
    expect(await repository.readStatus(first.id), isNull);
    expect(
      (await cachedDownloadFile(
        'https://example.com/second.webm',
      )).existsSync(),
      isTrue,
    );
    expect(await repository.readStatus(second.id), TaskStatus.completed);
  });

  test(
    'removeLocalCache can keep the file while dropping the record',
    () async {
      final dir = await Directory.systemTemp.createTemp('task-keep-record');
      addTearDown(() => dir.delete(recursive: true));
      settings.downloadPath.value = dir.path;
      // this test exercises the visible, gallery-exporting flow
      settings.hideDownloadsFromGallery.value = false;

      final instance = controller(
        fileFetcher: (url, token, onProgress) async {
          final file = await cachedDownloadFile(url);
          await file.parent.create(recursive: true);
          file.writeAsBytesSync([1, 2, 3]);
          return file;
        },
      );
      addTearDown(instance.dispose);

      final task = await instance.enqueue(downloadRequest('record.webm'));
      await pumpEventQueue();

      await instance.removeLocalCache(task, deleteFile: false);

      // the record is gone, but the file survives for the system sweep
      expect(
        (await cachedDownloadFile(
          'https://example.com/record.webm',
        )).existsSync(),
        isTrue,
      );
      expect(await repository.readStatus(task.id), isNull);
    },
  );

  test('does not revive its active watch when disposed during init', () async {
    final instance = controller();
    instance.dispose();
    await pumpEventQueue();
    // The unhandled assert of a revived watch is the real tripwire above;
    // this pins the contract it guards so a silent no-op cannot pass.
    expect(instance.active, isEmpty);
  });

  test('returns claimed tasks when disposed mid-claim', () async {
    final gate = Completer<void>();
    final gated = GatedTaskRepository(database: sqlite, gate: gate);
    final instance = controller(taskRepository: gated);

    final task = await repository.add(
      downloadRequest('claimed.webm'),
      identity,
    );
    await pumpEventQueue();

    instance.dispose();
    gate.complete();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.pending);
  });

  test('aborts in-flight transfers and returns them when disposed', () async {
    final transfer = FakeTransfer();
    final instance = controller(fileFetcher: transfer.fetcher);

    final task = await instance.enqueue(downloadRequest('in-flight.webm'));
    await transfer.started.future;

    instance.dispose();
    await transfer.aborted.future;
    await pumpEventQueue();

    expect(transfer.aborted.isCompleted, isTrue);
    expect(await repository.readStatus(task.id), TaskStatus.pending);
  });

  test('does not export canceled downloads', () async {
    final dir = await Directory.systemTemp.createTemp('task-cancel');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;

    final gate = Completer<void>();
    final source = fetchableFile('${dir.path}/source.bin');
    final fetched = File('${dir.path}/fetched.bin');
    addTearDown(() => source.delete());

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        onProgress?.call(50, 100);
        // the transfer completes even though the task was canceled, as can
        // happen when the cancellation races a finished download
        await gate.future;
        fetched.writeAsBytesSync([1, 2, 3]);
        return fetched;
      },
    );

    final task = await instance.enqueue(downloadRequest('canceled.webm'));
    await pumpEventQueue();

    await instance.cancel(task.id);
    await pumpEventQueue();

    gate.complete();
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.canceled);
    expect(File('${dir.path}/canceled.webm').existsSync(), isFalse);
    // the completed-but-canceled transfer is cleaned up with its temp file
    expect(fetched.existsSync(), isFalse);

    instance.dispose();
  });

  test('ignores download progress arriving after disposal', () async {
    final started = Completer<void>();
    final disposed = Completer<void>();
    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        onProgress?.call(30, 100);
        started.complete();
        await disposed.future;
        // the notifier is gone by now; a late report must be ignored
        // instead of failing the task
        onProgress?.call(70, 100);
        return fetchableFile('${Directory.systemTemp.path}/late-progress.bin');
      },
    );

    final task = await instance.enqueue(downloadRequest('late-progress.webm'));
    await started.future;

    // the first report arrived while the task was still running; its byte
    // counters must reflect the raw transfer numbers
    final ValueListenable<TaskDownloadProgress>? progress = instance.progressOf(
      task.id,
    );
    expect(progress?.value.transferred, 30);
    expect(progress?.value.total, 100);

    instance.dispose();
    disposed.complete();
    await pumpEventQueue();
    await pumpEventQueue();

    // disposal releases the task back to the queue instead of failing it
    expect(await repository.readStatus(task.id), TaskStatus.pending);
  });

  test('removes the export of a download canceled mid-export', () async {
    final dir = await Directory.systemTemp.createTemp('task-export-race');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final source = fetchableFile('${dir.path}/source.bin');
    final exportStarted = Completer<void>();
    final exportResumed = Completer<void>();
    final instance = controller(
      fileFetcher: (url, token, onProgress) async => source,
      exporter:
          ({
            required file,
            directory,
            folderName,
            fileName,
            onDirectoryChanged,
          }) async {
            exportStarted.complete();
            // the user cancels while the export is copying the file
            await exportResumed.future;
            return FileDownloader.downloadImage(
              file: file,
              directory: directory,
              folderName: folderName,
              fileName: fileName,
              onDirectoryChanged: onDirectoryChanged,
            );
          },
    );

    final task = await instance.enqueue(downloadRequest('export-race.webm'));
    await exportStarted.future;

    await instance.cancel(task.id);
    exportResumed.complete();
    // the exporter has to finish its copy before the controller can clean
    // up after the raced cancellation, and a loaded runner needs more
    // event queue turns and real time than a fixed count of either
    for (int i = 0; i < 200; i++) {
      await pumpEventQueue();
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    // the file raced its cancellation into the gallery; it must not stay
    expect(
      File('${dir.path}/export-race.webm').existsSync(),
      isFalse,
      reason: 'the raced export stayed in the gallery',
    );
    expect(await repository.readStatus(task.id), TaskStatus.canceled);

    instance.dispose();
  });

  test('keeps the name a raced cancellation overwrote', () async {
    final dir = await Directory.systemTemp.createTemp('task-export-overwrite');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    // A previous download left a file under the same name.
    final oldFile = File('${dir.path}/keep.webm')..writeAsBytesSync([9, 9, 9]);
    final source = fetchableFile('${dir.path}/source.bin');
    final exportStarted = Completer<void>();
    final exportResumed = Completer<void>();
    final instance = controller(
      fileFetcher: (url, token, onProgress) async => source,
      exporter:
          ({
            required file,
            directory,
            folderName,
            fileName,
            onDirectoryChanged,
          }) async {
            exportStarted.complete();
            // the user cancels while the export is overwriting the file
            await exportResumed.future;
            return FileDownloader.downloadImage(
              file: file,
              directory: directory,
              folderName: folderName,
              fileName: fileName,
              onDirectoryChanged: onDirectoryChanged,
            );
          },
    );

    final task = await instance.enqueue(downloadRequest('keep.webm'));
    await exportStarted.future;

    await instance.cancel(task.id);
    exportResumed.complete();
    await pumpEventQueue();
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.canceled);
    // The overwrite already replaced the old content; deleting the name
    // would leave the user with no file at all, so it must stay. The
    // resumed export writes through real file IO, whose completion is
    // not timed to the event loop — a slow CI runner lands the bytes
    // after any fixed number of pumps — so poll for the overwrite.
    bool overwritten() => oldFile.existsSync() && oldFile.lengthSync() == 3;
    await Future.doWhile(() async {
      if (overwritten()) return false;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      return true;
    }).timeout(const Duration(seconds: 5));
    expect(oldFile.readAsBytesSync(), [1, 2, 3]);

    instance.dispose();
    // the worker's cancellation chain writes the task name one tick after
    // dispose; a CI runner slow enough to interleave that with the suite's
    // teardown hits a closed database after the test already completed
    await pumpEventQueue();
    await pumpEventQueue();
  });

  test('gallery save results are checked for partial failures', () {
    // A rejected save (unsupported format, failed callback) comes back as
    // a plain result map, not a thrown error; treating it as success
    // would mark the task completed without a file in the gallery.
    FileDownloader.checkGallerySaveResult({'isSuccess': true});

    expect(
      () => FileDownloader.checkGallerySaveResult({'isSuccess': false}),
      throwsA(isA<FileDownloadException>()),
    );
    expect(
      () => FileDownloader.checkGallerySaveResult({
        'isSuccess': false,
        'errorMessage': 'unsupported format',
      }),
      throwsA(
        isA<FileDownloadException>().having(
          (e) => e.toString(),
          'toString',
          contains('unsupported format'),
        ),
      ),
    );
    expect(
      () => FileDownloader.checkGallerySaveResult(null),
      throwsA(isA<FileDownloadException>()),
    );
  });

  test('does not revive canceled tasks when released', () async {
    final task = await repository.add(
      downloadRequest('canceled-release.webm'),
      identity,
    );
    final claimed = await repository.claimNext(identity: identity);
    expect(claimed!.id, task.id);

    await repository.markCanceled(task.id);
    await repository.release(task.id);

    expect(await repository.readStatus(task.id), TaskStatus.canceled);
  });

  test(
    'does not revive canceled downloads when disposed mid-download',
    () async {
      final transfer = FakeTransfer();
      final instance = controller(fileFetcher: transfer.fetcher);

      final task = await instance.enqueue(
        downloadRequest('canceled-dispose.webm'),
      );
      await transfer.started.future;

      await instance.cancel(task.id);
      await transfer.aborted.future;

      instance.dispose();
      await pumpEventQueue();
      await pumpEventQueue();

      expect(await repository.readStatus(task.id), TaskStatus.canceled);
    },
  );

  test('canceling a download aborts its transfer', () async {
    final dir = await Directory.systemTemp.createTemp('task-abort');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;

    final transfer = FakeTransfer();
    final instance = controller(fileFetcher: transfer.fetcher);

    final task = await instance.enqueue(downloadRequest('abort.webm'));
    await transfer.started.future;

    await instance.cancel(task.id);
    await transfer.aborted.future;
    await pumpEventQueue();
    await pumpEventQueue();

    // the task is canceled, not failed, and nothing was exported
    expect(await repository.readStatus(task.id), TaskStatus.canceled);
    expect(File('${dir.path}/abort.webm').existsSync(), isFalse);

    instance.dispose();
  });

  test('canceling a favorite leaves the cache and the upvote alone', () async {
    // Upvote-on-favorite is on: without the success gate, the canceled
    // favorite would still flip the cached post and fire a real upvote
    // request for a favorite the server never made.
    settings.upvoteFavs.value = true;
    client.posts.postCache.set(samplePost(favCount: 4));
    final adapter = GatedFavoriteAdapter();
    client.dio.httpClientAdapter = adapter;

    final instance = controller();
    final task = await instance.enqueue(
      const TaskRequest(
        action: TaskAction.favorite,
        postId: 1,
        metadata: TaskMetadata(previewUrl: 'https://example.com/1.jpg'),
      ),
    );
    await adapter.started.future;

    await instance.cancel(task.id);
    await adapter.aborted.future;
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.canceled);
    final Post? cached = client.posts.postCache.get(1);
    expect(cached?.isFavorited ?? false, isFalse);
    expect(cached?.favCount ?? 0, 4);

    instance.dispose();
  });

  test('canceling all tasks aborts their transfers', () async {
    final transfers = [FakeTransfer(), FakeTransfer()];
    int index = 0;
    final instance = controller(
      fileFetcher: (url, token, onProgress) {
        final FakeTransfer transfer = transfers[index++];
        return transfer.fetcher(url, token, onProgress);
      },
    );

    final tasks = [
      await instance.enqueue(downloadRequest('cancel-all-1.webm')),
      await instance.enqueue(downloadRequest('cancel-all-2.webm')),
    ];
    await transfers[0].started.future;
    await transfers[1].started.future;

    await instance.cancelAll();
    await transfers[0].aborted.future;
    await transfers[1].aborted.future;
    await pumpEventQueue();

    for (final task in tasks) {
      expect(await repository.readStatus(task.id), TaskStatus.canceled);
    }

    instance.dispose();
  });

  test('a completed download lands in the gallery folder', () async {
    final dir = await Directory.systemTemp.createTemp('task-complete');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final source = fetchableFile('${dir.path}/source.bin');

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        onProgress?.call(50, 100);
        onProgress?.call(100, 100);
        return source;
      },
    );

    final task = await instance.enqueue(downloadRequest('completed.webm'));
    await pumpEventQueue();
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.completed);
    expect(File('${dir.path}/completed.webm').existsSync(), isTrue);
    // the fetched file now belongs to the task: it stays on disk as the
    // local cache copy the local tab stands for
    expect(source.existsSync(), isTrue);

    instance.dispose();
  });

  test('a cached download skips the network transfer', () async {
    final dir = await Directory.systemTemp.createTemp('task-cached');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;
    // this test exercises the visible, gallery-exporting flow
    settings.hideDownloadsFromGallery.value = false;

    final source = const LocalFileSystem().file('${dir.path}/source.bin');
    source.createSync(recursive: true);
    source.writeAsBytesSync([1, 2, 3]);
    addTearDown(() => source.delete());

    final instance = controller(
      cacheManager: FakeCacheManager(
        cached: FileInfo(
          source,
          FileSource.Cache,
          DateTime.now().add(const Duration(hours: 1)),
          'https://example.com/cached.webm',
        ),
      ),
      fileFetcher: (url, token, onProgress) {
        fail('a cached download must not start a network transfer');
      },
    );

    final task = await instance.enqueue(downloadRequest('cached.webm'));
    await pumpEventQueue();
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.completed);
    expect(File('${dir.path}/cached.webm').existsSync(), isTrue);

    instance.dispose();
  });

  // Regression test for the worker rewrite (a0c9b779): tasks arriving while
  // every worker is busy must not collapse the queue to a single lane.
  test('keeps the download queue concurrent', () async {
    final dir = await Directory.systemTemp.createTemp('task-concurrency');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;

    int active = 0;
    int peak = 0;
    final started = <String, Completer<void>>{};
    final release = <String, Completer<void>>{};

    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        active++;
        peak = peak > active ? peak : active;
        final String name = url.split('/').last;
        started.putIfAbsent(name, Completer.new).complete();
        await release.putIfAbsent(name, Completer.new).future;
        active--;
        // every transfer fetches into its own temporary file, like the
        // real fetcher does; a completed download consumes its source
        return fetchableFile('${dir.path}/source-$name.bin');
      },
    );

    final tasks = [
      for (int i = 0; i < 6; i++)
        await instance.enqueue(downloadRequest('concurrent-$i.webm')),
    ];

    // wait until four transfers run at once
    while (started.length < 4) {
      await pumpEventQueue();
    }
    expect(peak, 4);

    // free the lanes; the remaining tasks must claim them immediately
    for (final Completer<void> gate in release.values) {
      if (!gate.isCompleted) gate.complete();
    }
    while (started.length < 6) {
      await pumpEventQueue();
    }
    expect(peak, 4); // the limit is never exceeded
    for (final Completer<void> gate in release.values) {
      if (!gate.isCompleted) gate.complete();
    }
    await pumpEventQueue();
    await pumpEventQueue();
    await pumpEventQueue();

    // A completion lands in the database through a few hops (fetcher
    // return, worker bookkeeping, the repository write); a loaded
    // machine stretches them past a fixed pump budget, so wait the
    // states out instead of counting pumps.
    DateTime deadline = DateTime.now().add(const Duration(seconds: 10));
    var statuses = [
      for (final task in tasks) await repository.readStatus(task.id),
    ];
    while (statuses.any((status) => status != TaskStatus.completed) &&
        DateTime.now().isBefore(deadline)) {
      await pumpEventQueue();
      statuses = [
        for (final task in tasks) await repository.readStatus(task.id),
      ];
    }

    for (final task in tasks) {
      expect(await repository.readStatus(task.id), TaskStatus.completed);
    }

    instance.dispose();
  });

  test('a failed transfer marks the task failed', () async {
    final instance = controller(
      fileFetcher: (url, token, onProgress) async => throw DioException(
        requestOptions: RequestOptions(path: url),
        type: DioExceptionType.connectionError,
      ),
    );

    final task = await instance.enqueue(downloadRequest('error.webm'));
    await pumpEventQueue();
    await pumpEventQueue();

    expect(await repository.readStatus(task.id), TaskStatus.failed);

    instance.dispose();
  });

  test('a failed retry write keeps the original download record', () async {
    final directory = await Directory.systemTemp.createTemp('task-retry');
    addTearDown(() => directory.delete(recursive: true));
    settings.downloadPath.value = directory.path;
    final oldTask = await repository.add(
      downloadRequest('retry.webm'),
      identity,
    );
    await repository.markFailed(oldTask.id, 'destination unavailable');

    await sqlite.customStatement('''
      CREATE TEMP TRIGGER reject_task_retry
      BEFORE INSERT ON ${repository.tasksTable.actualTableName}
      BEGIN
        SELECT RAISE(ABORT, 'test retry write failed');
      END;
    ''');
    final instance = controller();
    addTearDown(instance.dispose);

    await expectLater(
      instance.retry(oldTask.id),
      throwsA(isA<SqliteException>()),
    );
    final retained = await repository.getAll([oldTask.id]);
    expect(retained, hasLength(1));
    expect(retained.single.status, TaskStatus.failed);
    expect(retained.single.error, 'destination unavailable');
  });

  test(
    'a retry replaces its old record if an active duplicate accepts it',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'task-retry-dedup',
      );
      addTearDown(() => directory.delete(recursive: true));
      settings.downloadPath.value = directory.path;
      final request = downloadRequest('retry.webm');
      final oldTask = await repository.add(request, identity);
      await repository.markFailed(oldTask.id, 'destination unavailable');
      final activeTask = await repository.add(request, identity);
      final transfer = FakeTransfer();
      final instance = controller(fileFetcher: transfer.fetcher);
      addTearDown(instance.dispose);
      await transfer.started.future;

      final accepted = await instance.retry(oldTask.id);

      expect(accepted?.id, activeTask.id);
      expect(await repository.readStatus(oldTask.id), isNull);
      await instance.cancel(activeTask.id);
      await transfer.aborted.future;
      await pumpEventQueue();
    },
  );

  test('duplicate downloads merge into the active task', () async {
    final dir = await Directory.systemTemp.createTemp('task-dedup');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;

    final transfer = FakeTransfer();
    final instance = controller(fileFetcher: transfer.fetcher);

    final Task first = await instance.enqueue(downloadRequest('dup.webm'));
    await transfer.started.future;

    // the same request again merges into the running task instead of
    // queueing a second copy of it
    final Task second = await instance.enqueue(downloadRequest('dup.webm'));
    expect(second.id, first.id);

    // an all-duplicate batch reports its posts through the task that
    // absorbed them, without creating a second one
    final List<Task> batch = await instance.enqueueAll([
      downloadRequest('dup.webm'),
      downloadRequest('dup.webm'),
    ]);
    expect(batch, hasLength(1));
    expect(batch.first.id, first.id);

    // no worker or byte of bandwidth is spent twice on the same goal
    expect(await repository.all(identity: identity), hasLength(1));

    await instance.cancel(first.id);
    await transfer.aborted.future;

    instance.dispose();
  });

  test('counts the outcomes of a finished batch', () async {
    final dir = await Directory.systemTemp.createTemp('task-counters');
    addTearDown(() => dir.delete(recursive: true));
    settings.downloadPath.value = dir.path;

    final started = <String, Completer<void>>{};
    final release = <String, Completer<void>>{};
    final instance = controller(
      fileFetcher: (url, token, onProgress) async {
        final String name = url.split('/').last;
        started.putIfAbsent(name, Completer.new).complete();
        await release.putIfAbsent(name, Completer.new).future;
        if (name.contains('failing')) {
          throw DioException(
            requestOptions: RequestOptions(path: url),
            type: DioExceptionType.connectionError,
          );
        }
        return fetchableFile('${dir.path}/source-$name.bin');
      },
    );

    final tasks = [
      await instance.enqueue(downloadRequest('counted.webm')),
      await instance.enqueue(downloadRequest('failing.webm')),
    ];
    // both transfers are in flight at once, so both belong to one batch
    while (started.length < 2) {
      await pumpEventQueue();
    }
    for (final Completer<void> gate in release.values) {
      if (!gate.isCompleted) gate.complete();
    }

    while (instance.runningDone < 2 || instance.kind != TaskKind.done) {
      await pumpEventQueue();
    }

    expect(instance.runningTotal, 2);
    expect(instance.runningDone, 2);
    expect(instance.runningSucceeded, 1);
    expect(instance.runningFailed, 1);
    expect(instance.runningCanceled, 0);
    expect(await repository.readStatus(tasks[0].id), TaskStatus.completed);
    expect(await repository.readStatus(tasks[1].id), TaskStatus.failed);

    instance.dispose();
  });

  test('rebuilds the transfer pool when the resolved proxy changes', () {
    final ({String host, int port})? saved = systemProxy.value;
    addTearDown(() => systemProxy.value = saved);
    systemProxy.value = null;

    final instance = controller();
    addTearDown(instance.dispose);

    final Dio first = instance.transferClient;
    expect(identical(instance.transferClient, first), isTrue);

    systemProxy.value = (host: '127.0.0.1', port: 7890);
    final Dio second = instance.transferClient;
    expect(identical(second, first), isFalse);
    expect(identical(instance.transferClient, second), isTrue);

    systemProxy.value = null;
    expect(identical(instance.transferClient, second), isFalse);
  });

  group('hidden downloads', () {
    test('a hidden download keeps its copy in private storage', () async {
      settings.hideDownloadsFromGallery.value = true;

      final instance = controller(
        fileFetcher: (url, token, onProgress) async {
          final file = await cachedDownloadFile(url);
          await file.parent.create(recursive: true);
          file.writeAsBytesSync([1, 2, 3]);
          return file;
        },
        exporter:
            ({
              required file,
              required directory,
              folderName,
              fileName,
              onDirectoryChanged,
            }) => throw Exception('hidden downloads must not export'),
      );
      addTearDown(instance.dispose);

      final task = await instance.enqueue(downloadRequest('hidden.webm'));
      await pumpEventQueue();

      expect(await repository.readStatus(task.id), TaskStatus.completed);
      final private = await cachedDownloadFile(
        'https://example.com/hidden.webm',
        hideFromGallery: true,
      );
      expect(private.path.endsWith('.bin'), isTrue);
      expect(private.existsSync(), isTrue);
      // the transfer's public working file was replaced, not doubled
      expect(
        (await cachedDownloadFile(
          'https://example.com/hidden.webm',
        )).existsSync(),
        isFalse,
      );
    });

    test('clearLocalCache removes the private copies', () async {
      settings.hideDownloadsFromGallery.value = true;

      final instance = controller(
        fileFetcher: (url, token, onProgress) async {
          final file = await cachedDownloadFile(url);
          await file.parent.create(recursive: true);
          file.writeAsBytesSync([1, 2, 3]);
          return file;
        },
      );
      addTearDown(instance.dispose);

      final first = await instance.enqueue(downloadRequest('first.webm'));
      await pumpEventQueue();

      await instance.clearLocalCache();

      expect(
        (await cachedDownloadFile(
          'https://example.com/first.webm',
          hideFromGallery: true,
        )).existsSync(),
        isFalse,
      );
      expect(await repository.readStatus(first.id), isNull);
    });

    test(
      'unhideLocalCache exports the private copy back to the gallery',
      () async {
        settings.hideDownloadsFromGallery.value = true;
        final dir = await Directory.systemTemp.createTemp('task-unhide');
        addTearDown(() => dir.delete(recursive: true));
        settings.downloadPath.value = dir.path;

        File? seenFile;
        String? seenName;
        final instance = controller(
          fileFetcher: (url, token, onProgress) async {
            final file = await cachedDownloadFile(url);
            await file.parent.create(recursive: true);
            file.writeAsBytesSync([1, 2, 3]);
            return file;
          },
          exporter:
              ({
                required file,
                required directory,
                folderName,
                fileName,
                onDirectoryChanged,
              }) async {
                seenFile = file;
                seenName = fileName;
                return '${dir.path}/${fileName ?? 'exported.bin'}';
              },
        );
        addTearDown(instance.dispose);

        final task = await instance.enqueue(downloadRequest('unhide.webm'));
        await pumpEventQueue();
        expect(await repository.readStatus(task.id), TaskStatus.completed);

        final exported = await instance.unhideLocalCache(task);

        expect(exported, isNotNull);
        expect(seenFile!.path.endsWith('.bin'), isTrue);
        expect(seenName, 'unhide.webm');
      },
    );
  });
}
