import 'package:e1547/client/client.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

/// The upload page must speak through the l10n system like every other
/// page, and its local validation must surface localized errors.
void main() {
  setUpAll(initializeTestApp);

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
    tearDown(() => env.dispose());

    displayTest('shows the form and localized validation', (tester) async {
      await show(tester, env);

      expect(find.text('标签（空格分隔）'), findsOneWidget);
      expect(find.text('来源链接（每行一条）'), findsOneWidget);
      expect(find.text('父帖 ID（可选）'), findsOneWidget);
      expect(find.text('提交为待审核'), findsOneWidget);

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
      expect(find.text('未选择文件'), findsOneWidget);

      // An unparsable parent id is caught before any request leaves.
      await tester.scrollUntilVisible(
        find.text('父帖 ID（可选）'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(
        find.widgetWithText(TextField, '父帖 ID（可选）'),
        'abc',
      );
      await tester.scrollUntilVisible(
        find.text('开始上传'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('开始上传'));
      await tester.pump();
      expect(find.text('父帖 ID 必须是正整数'), findsOneWidget);
    });
  });
}
