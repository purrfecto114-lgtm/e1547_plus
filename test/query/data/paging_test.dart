import 'package:e1547/query/query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  InfiniteQueryStatus<List<int>, int> loading({
    required bool isRefetching,
    required bool isFetchingNextPage,
    required bool isInitialFetch,
    List<List<int>>? pages,
  }) => InfiniteQueryStatus<List<int>, int>.loading(
    timeCreated: DateTime.now(),
    data: pages == null
        ? null
        : InfiniteQueryData(pages: pages, args: const [1]),
    isRefetching: isRefetching,
    isFetchingNextPage: isFetchingNextPage,
    isInitialFetch: isInitialFetch,
  );

  test('the very first fetch counts as paging loading', () {
    final state = loading(
      isRefetching: false,
      isFetchingNextPage: false,
      isInitialFetch: true,
    ).paging;
    expect(state.pages, isNull);
    expect(state.isLoading, isTrue);
  });

  test('a next page fetch counts as paging loading', () {
    final state = loading(
      isRefetching: false,
      isFetchingNextPage: true,
      isInitialFetch: false,
      pages: [
        [1, 2, 3],
      ],
    ).paging;
    expect(state.pages?.first, [1, 2, 3]);
    expect(state.isLoading, isTrue);
  });

  test('a plain refetch is not a page turn', () {
    // A refresh keeps the old pages on screen; the refresh header
    // already reports it. Counting it as paging loading made every
    // list show its next-page spinner at the end of the old items
    // during a pull-to-refresh (issue #42's two spinners).
    final state = loading(
      isRefetching: true,
      isFetchingNextPage: false,
      isInitialFetch: false,
      pages: [
        [1, 2, 3],
      ],
    ).paging;
    expect(state.pages?.first, [1, 2, 3]);
    expect(state.isLoading, isFalse);
  });
}
