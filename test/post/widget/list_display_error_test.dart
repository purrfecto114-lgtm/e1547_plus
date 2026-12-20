import 'package:dio/dio.dart';
import 'package:e1547/l10n/app_localizations.dart';
import 'package:e1547/post/post.dart';
import 'package:e1547/query/query.dart';
import 'package:e1547/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/environment.dart';
import '../../_support/harness.dart';

/// A first page that died on a missing connection must name the
/// connection in every display type, not the posts: the reader who is
/// offline learns about the offline, not a load failure.
void main() {
  setUpAll(initializeTestApp);

  late TestEnvironment env;

  setUp(() async => env = await TestEnvironment.start());
  tearDown(() => env.dispose());

  ({PostPageQuery query, PostPageState state}) offlineState() {
    final query = InfiniteQuery<List<int>, Object>(
      cache: CachedQuery.asNewInstance(),
      key: const ['test', 'offline'],
      getNextArg: (state) => state.nextCursorPage(),
      config: const QueryConfig(ignoreCacheDuration: true),
      queryFn: (arg) async => const [],
    );
    final state = InfiniteQueryError<List<Post>, Object>(
      timeCreated: DateTime.now(),
      data: InfiniteQueryData(pages: [], args: const []),
      error: DioException(
        requestOptions: RequestOptions(path: '/posts.json'),
        type: DioExceptionType.connectionError,
      ),
      stackTrace: StackTrace.current,
    );
    return (query: query, state: state);
  }

  Future<void> show(
    WidgetTester tester, {
    required PostPageQuery query,
    required PostPageState state,
    required PostDisplayType displayType,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      env.app(
        Scaffold(
          body: TileLayout(
            child: CustomScrollView(
              slivers: [
                SliverPostList(
                  displayType: displayType,
                  state: state,
                  query: query,
                ),
              ],
            ),
          ),
        ),
        locale: const Locale('zh'),
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pump();
  }

  for (final displayType in PostDisplayType.values) {
    displayTest(
      'an offline first page names the connection in the $displayType view',
      (tester) async {
        final (:query, :state) = offlineState();
        await show(
          tester,
          query: query,
          state: state,
          displayType: displayType,
        );

        expect(find.text('当前离线'), findsOneWidget);
        expect(find.text('帖子加载失败'), findsNothing);
      },
    );
  }
}
