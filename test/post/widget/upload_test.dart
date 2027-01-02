import 'dart:io';

import 'package:e1547/client/client.dart';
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

/// The upload page must speak through the l10n system like every other
/// page, and its local validation must surface localized errors.
void main() {
  late Directory root;

  setUpAll(() async {
    await initializeTestApp();
    root = await Directory.systemTemp.createTemp('upload-page-test-');
    PathProviderPlatform.instance = _TempPathProvider(root);
  });

  tearDownAll(() async {
    if (root.existsSync()) await root.delete(recursive: true);
  });

  Future<void> show(WidgetTester tester, TestEnvironment env) async {
    await tester.pumpWidget(
      env.app(
        const PostUploadPage(),
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  group('logged out', () {
    late TestEnvironment env;
    setUp(() async => env = await TestEnvironment.start());
    tearDown(() => env.dispose());

    displayTest('shows the sign-in gate', (tester) async {
      await show(tester, env);
      expect(find.text('请先登录包含 API Key 的账号后再上传'), findsOneWidget);
      expect(find.text('上传作品'), findsOneWidget);
    });
  });

  group('logged in', () {
    late TestEnvironment env;
    setUp(
      () async => env = await TestEnvironment.start(
        credentials: const Credentials(username: 'user', password: 'pass'),
      ),
    );
    // The quota lookup asks for the signed-in user by name: the fake only
    // knows its recorded user, so the two have to agree.
    setUp(() => env.fake.state.user['name'] = 'user');
    tearDown(() => env.dispose());

    displayTest('shows the form and localized validation', (tester) async {
      await show(tester, env);
      // The quota banner's request needs the real loop to land.
      await env.settle(tester);

      expect(find.text('标签（空格分隔）'), findsOneWidget);
      expect(find.text('来源链接（每行一条）'), findsOneWidget);
      expect(find.text('父帖 ID（可选）'), findsOneWidget);
      // A blank page lists no warnings: there is nothing to warn about yet.
      expect(find.text('未填写来源链接（上传准则建议填写）。'), findsNothing);

      // The submit button rides below the fold of the default viewport.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pump();

      // No file picked: the submit gate explains so, localized.
      await tester.scrollUntilVisible(
        find.text('开始上传'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('开始上传'));
      await tester.pump();
      // The page states the blocker, and the pre-check sheet that opens
      // over it repeats it in its finding and its preview row.
      expect(find.text('未选择文件'), findsWidgets);
      // Back to the form for the next case; the sheet has to finish opening
      // before its button takes the tap.
      await tester.pumpAndSettle();
      await tester.tap(find.text('返回修改'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);

      // An unparsable parent id is caught before any request leaves.
      await tester.scrollUntilVisible(
        find.text('父帖 ID（可选）'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, '父帖 ID（可选）').first,
        'abc',
      );
      await tester.scrollUntilVisible(
        find.text('开始上传'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('开始上传'));
      await tester.pump();
      expect(find.text('父帖 ID 必须是正整数'), findsWidgets);
      // Leave no sheet open: its route keeps a timer the teardown checks.
      await tester.pumpAndSettle();
      if (find.text('返回修改').evaluate().isNotEmpty) {
        await tester.tap(find.text('返回修改'));
        await tester.pumpAndSettle();
      }
    });

    // The server forces a quota-bound account's uploads to pending, so the
    // page offers no choice; an upload-free account gets the switch, off.
    displayTest('hides the pending switch for a quota-bound account', (
      tester,
    ) async {
      await show(tester, env);
      await env.settle(tester);
      // The quota did load: the banner is there to prove it.
      expect(find.byIcon(Icons.verified_user_outlined), findsOneWidget);
      expect(find.text('提交为待审核'), findsNothing);
    });

    displayTest('offers the pending switch to an upload-free account', (
      tester,
    ) async {
      env.fake.state.user['can_upload_free'] = true;
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await show(tester, env);
      await env.settle(tester);
      expect(find.text('上传上限：已豁免'), findsOneWidget);
      expect(find.text('提交为待审核'), findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isFalse,
      );
    });
  });
}
