import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';
import '../../_support/posts.dart';

void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());

  tearDown(() => env.dispose());

  /// A posts search standing on [pages] of post ids, in the error
  /// state of a failed refresh. The query is real — its next-arg
  /// verdict is what the list consults — but its answers come from
  /// memory, so no request ever leaves the test.
  ({PostPageQuery query, PostPageState state}) failedRefresh(
    List<List<int>> pages,
  ) {
    final query = InfiniteQuery<List<int>, Object>(
      cache: CachedQuery.asNewInstance(),
      key: ['test', 'posts', pages],
      getNextArg: (state) => state.nextCursorPage(),
      // The grid's automatic next-page fetch on an unfilled viewport
      // would arm the query's cache-delete timer, which outlives the
      // test's clock; a query that never arms it keeps the test clean.
      config: const QueryConfig(ignoreCacheDuration: true),
      queryFn: (arg) async => const [],
    );
    query.setData(
      InfiniteQueryData<List<int>, Object>(
        pages: [for (final page in pages) page],
        args: [
          for (var i = 0; i < pages.length; i++)
            if (i == 0) 1 else 'b7',
        ],
      ),
    );
    final state = InfiniteQueryError<List<Post>, Object>(
      timeCreated: DateTime.now(),
      data: InfiniteQueryData(
        pages: [
          for (final page in pages) [for (final id in page) samplePost(id: id)],
        ],
        args: [
          for (var i = 0; i < pages.length; i++)
            if (i == 0) 1 else 'b7',
        ],
      ),
      error: 'the refresh failed',
      stackTrace: StackTrace.current,
    );
    return (query: query, state: state);
  }

  Future<void> show(
    WidgetTester tester, {
    required PostPageQuery query,
    required PostPageState state,
  }) async {
    // The error footer the second test needs rides at the tail of the
    // list, past the three tiles of its page: the viewport must be
    // tall enough that the sliver ever builds it.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      env.app(
        Scaffold(
          body: TileLayout(
            child: CustomScrollView(
              slivers: [SliverPostList(state: state, query: query)],
            ),
          ),
        ),
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }

  displayTest(
    'a failed refresh after the search reached its end shows no stuck error',
    (tester) async {
      // The last page is empty: the search ended where the site ran out
      // of posts. A refresh that then fails must not claim the search
      // has a page it does not — the footer's retry would answer
      // nothing at the end, and a "load failed" that never clears and
      // never retried is what a reader at the end of a search saw.
      final (:query, :state) = failedRefresh([
        [7, 8, 9],
        [],
      ]);
      await show(tester, query: query, state: state);
      expect(find.text('帖子加载失败'), findsNothing);
    },
  );

  displayTest('a failed refresh before the end still offers a working retry', (
    tester,
  ) async {
    // The last page is full: the search stands mid-sequence, with a
    // next page waiting behind the last one it holds. The failure
    // still shows, and the retry it offers still has a page to ask
    // for — the same query verdict the first test's ended search no
    // longer has.
    final (:query, :state) = failedRefresh([
      [7, 8, 9],
    ]);
    expect(query.hasNextPage(), isTrue);
    await show(tester, query: query, state: state);
    expect(find.text('帖子加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
