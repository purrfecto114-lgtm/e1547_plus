import 'package:e1547/post/post.dart';
import 'package:e1547/tag/tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../_support/environment.dart';
import '../../../../_support/harness.dart';

/// Locks in the tag editor's preview mode: the editor opens straight
/// into a grouped preview of the typed tags — category headings, live
/// post counts, per-category add dialogs and a remove affordance on the
/// tags that were typed in — while the raw editor stays one toggle away.
void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async {
    // The editor's tag input rides the typeahead package, whose
    // keyboard visibility stream has no host implementation to listen
    // to under the test binding.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_keyboard_visibility'),
          (call) async => null,
        );
    env = await TestEnvironment.start();
  });

  tearDown(() => env.dispose());

  displayTest('the tag editor opens in the grouped preview', (tester) async {
    final controller = TextEditingController(text: 'tag_1 made_up_tag');
    addTearDown(controller.dispose);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        env.app(Scaffold(body: TagsEditDisplay(controller: controller))),
      );
    });
    await env.settle(tester);

    // The editor opens in preview mode: one chip per tag, no raw input.
    expect(find.byType(TagInput), findsNothing);
    expect(find.byType(TagPreviewCard), findsNWidgets(2));

    // The recorded tag shows its live post count; the unknown one comes
    // back bare and is flagged as a new tag.
    expect(find.text('4.4m'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TagPreviewCard).at(1),
        matching: find.text('new'),
      ),
      findsOneWidget,
    );

    // The preview groups by category: the artist heading is always
    // there (empty here, so it reports no tags), the general section
    // carries both chips.
    expect(find.text('Artist'), findsOneWidget);
    expect(find.text('no tags'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);

    // Toggling to the raw editor and back keeps the preview intact.
    await tester.tap(find.byTooltip('Edit'));
    await env.settle(tester);
    expect(find.byType(TagInput), findsOneWidget);
    expect(find.byType(TagPreviewCard), findsNothing);

    await tester.tap(find.byTooltip('Preview'));
    await env.settle(tester);
    expect(find.byType(TagPreviewCard), findsNWidgets(2));
  });

  displayTest('the preview adds tags through the category dialog', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'tag_1');
    addTearDown(controller.dispose);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        env.app(Scaffold(body: TagsEditDisplay(controller: controller))),
      );
    });
    await env.settle(tester);

    // The artist section is empty at first.
    expect(find.text('no tags'), findsOneWidget);

    // The artist heading's add button opens a dialog titled after the
    // category; the typed tag joins the controller on OK.
    await tester.tap(find.byTooltip('Artist'));
    // The dialog auto-focuses its input, whose blinking cursor keeps
    // scheduling frames — pump fixed steps instead of settling.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'tag_32',
    );
    await tester.pump();

    await tester.tap(find.text('OK'));
    await env.settle(tester);

    // The artist chip renders under the artist heading and the empty
    // placeholder is gone.
    expect(find.text('tag 32'), findsOneWidget);
    expect(find.text('no tags'), findsNothing);
    expect(controller.text, 'tag_1 tag_32');
  });

  displayTest('the preview removes a typed tag from its chip', (tester) async {
    final controller = TextEditingController(text: 'tag_1 made_up_tag');
    addTearDown(controller.dispose);

    await tester.runAsync(() async {
      await tester.pumpWidget(
        env.app(Scaffold(body: TagsEditDisplay(controller: controller))),
      );
    });
    await env.settle(tester);

    expect(find.byType(TagPreviewCard), findsNWidgets(2));

    // Only the chips for tags that were typed in carry the remove
    // affordance; tapping it drops the tag from the controller.
    await tester.tap(
      find.descendant(
        of: find.byType(TagPreviewCard).at(0),
        matching: find.byIcon(Icons.close),
      ),
    );
    await env.settle(tester);

    expect(find.byType(TagPreviewCard), findsOneWidget);
    expect(find.text('4.4m'), findsNothing);
    expect(controller.text, 'made_up_tag');
  });
}
