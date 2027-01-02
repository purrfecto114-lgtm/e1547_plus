import 'dart:io';

import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

/// Points the draft store at a throwaway directory.
class _TempPathProvider extends PathProviderPlatform {
  _TempPathProvider(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async => root.path;

  @override
  Future<String?> getTemporaryPath() async => root.path;
}

// The drafts page reports the chosen draft by popping, so it needs a route
// of its own to pop from; the host page remembers what came back.
void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;
  late Directory root;
  late PostUploadDraft draft;
  PostUploadDraft? picked;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('upload-drafts-widget-test-');
    PathProviderPlatform.instance = _TempPathProvider(root);
    env = await TestEnvironment.start();
  });

  tearDown(() async {
    await env.dispose();
    if (root.existsSync()) await root.delete(recursive: true);
  });

  /// A draft whose file is gone, saved as the quota auto-draft would.
  Future<PostUploadDraft> seedDraft() => UploadDraftStore.save(
    PostUploadRequest(
      filePath: '${root.path}/missing.png',
      tagString: 'cat dog',
      rating: 'q',
    ),
    reason: UploadDraftReason.quota,
  );

  Future<void> show(WidgetTester tester) async {
    picked = null;
    await tester.pumpWidget(
      env.app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                picked = await Navigator.of(context).push<PostUploadDraft>(
                  MaterialPageRoute(
                    builder: (context) => const UploadDraftsPage(),
                  ),
                );
              },
              child: const Text('open drafts'),
            ),
          ),
        ),
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.tap(find.text('open drafts'));
    await tester.pump(const Duration(milliseconds: 400));
    // The store reads a file: the real event loop has to run for the list
    // to arrive and the spinner to go.
    await env.settle(tester);
  }

  displayTest('an empty store shows the empty state', (tester) async {
    await show(tester);
    expect(find.text('暂无保存的上传草稿'), findsOneWidget);
    expect(find.text('我的待审作品'), findsOneWidget);
  });

  displayTest('a draft shows its count, file and reason', (tester) async {
    draft = (await tester.runAsync(seedDraft))!;
    await show(tester);
    expect(find.text('已保存 1 / 20 条草稿'), findsOneWidget);
    expect(find.text('missing.png'), findsOneWidget);
    expect(find.text('上限转存'), findsOneWidget);
    // The file it points at does not exist: the row says so.
    expect(find.text('选择的文件不存在'), findsOneWidget);
  });

  displayTest('edit pops with the draft', (tester) async {
    draft = (await tester.runAsync(seedDraft))!;
    await show(tester);
    await tester.tap(find.text('编辑'));
    await tester.pumpAndSettle();
    expect(picked?.id, draft.id);
  });

  displayTest('delete removes the draft', (tester) async {
    await tester.runAsync(seedDraft);
    await show(tester);
    expect(find.text('missing.png'), findsOneWidget);
    // Removing writes the store and reloads it: the write needs the real
    // loop, the reload the fake one.
    await tester.runAsync(() async {
      await tester.tap(find.text('删除'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    // The reload reads the store again on the real loop.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
    expect(find.text('missing.png'), findsNothing);
    expect(find.text('暂无保存的上传草稿'), findsOneWidget);
  });
}
