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

  test('a plain refetch does not offer a next page', () {
    // The paged list derives its whole status from pages, error and
    // hasNextPage — infinite_scroll_pagination v5 never reads
    // isLoading — so a refresh that kept hasNextPage true left the
    // list reading "the listing continues" and it appended its
    // next-page spinner below the old items the moment the state
    // changed under it (issue #42's second spinner, which outlived
    // the rc.9 isLoading fix). A refetch holds the floor alone: no
    // next page until the fresh success names one.
    final state = loading(
      isRefetching: true,
      isFetchingNextPage: false,
      isInitialFetch: false,
      pages: [
        [1, 2, 3],
      ],
    ).paging;
    expect(state.hasNextPage, isFalse);
  });

  test('a next page fetch still offers the next page', () {
    final state = loading(
      isRefetching: false,
      isFetchingNextPage: true,
      isInitialFetch: false,
      pages: [
        [1, 2, 3],
      ],
    ).paging;
    expect(state.hasNextPage, isTrue);
  });
}
