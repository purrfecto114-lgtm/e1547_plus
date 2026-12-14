import 'dart:async';

import 'package:cached_query/cached_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('an invalidation landing mid-fetch still refetches', () async {
    final cache = CachedQuery.asNewInstance();
    final pending = <Completer<int>>[];
    var fetches = 0;
    final query = Query<int>(
      cache: cache,
      key: 'invalidate-race',
      queryFn: () {
        fetches++;
        final completer = Completer<int>();
        pending.add(completer);
        return completer.future;
      },
    );
    // A listener makes the query active: invalidate() refetches active
    // queries.
    final sub = query.stream.listen((_) {});
    addTearDown(sub.cancel);

    Future<void> pump() => Future<void>.delayed(Duration.zero);

    unawaited(query.fetch());
    await pump();
    await pump();
    expect(fetches, 1);

    // The invalidation lands while the first trip is in flight: the
    // trip cannot answer it, and the mark must survive the trip's
    // completion — the round trip it names runs after the join.
    final invalidated = query.invalidate();
    await pump();
    await pump();
    pending.first.complete(42);
    await pump();
    await pump();
    expect(fetches, 2);
    pending.last.complete(43);
    await invalidated;
    expect(query.state.data, 43);
  });
}
