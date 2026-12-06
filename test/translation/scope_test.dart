import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/translation/translation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase sqlite;
  late TranslationController controller;

  setUp(() {
    sqlite = AppDatabase(NativeDatabase.memory());
    controller = TranslationController(
      service: GoogleTranslationService(),
      repository: TranslationRepository(database: sqlite),
      targetLanguage: 'zh',
    );
  });

  tearDown(() async {
    controller.dispose();
    await sqlite.close();
  });

  testWidgets('the scope hands the controller to its descendants', (
    tester,
  ) async {
    TranslationController? found;
    await tester.pumpWidget(
      TranslationScope(
        controller: controller,
        child: Builder(
          builder: (context) {
            found = TranslationScope.watch(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(found, same(controller));
  });

  testWidgets('the scope can be read before the first build', (tester) async {
    await tester.pumpWidget(
      TranslationScope(
        controller: controller,
        child: Builder(
          builder: (context) {
            expect(TranslationScope.read(context), same(controller));
            return const SizedBox();
          },
        ),
      ),
    );
  });
}
