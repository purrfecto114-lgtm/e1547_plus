import 'dart:async';

/// Maps [task] over every element of [items], with at most [limit]
/// tasks in flight at once.
///
/// The answers arrive in the order of [items], whatever order the tasks
/// finished in. A task that throws does not stop the rest of the batch:
/// every item gets its turn, and the first failure rethrows once all of
/// them settled — the caller's cleanup never races its own leftovers.
///
/// An element whose failure should not stop the rest catches it inside
/// its own task and answers with a fallback instead.
Future<List<R>> mapBounded<T, R>(
  Iterable<T> items,
  int limit,
  Future<R> Function(T item) task,
) async {
  assert(limit > 0, 'the pool needs at least one worker');
  final list = items.toList();
  final results = List<R?>.filled(list.length, null);
  var next = 0;
  Object? failure;
  StackTrace? failureTrace;

  Future<void> worker() async {
    while (next < list.length) {
      final index = next++;
      try {
        results[index] = await task(list[index]);
      } on Object catch (error, stackTrace) {
        // Keep the first failure; a later one changes nothing.
        failure ??= error;
        failureTrace ??= stackTrace;
      }
    }
  }

  final workers = [for (var i = 0; i < limit && i < list.length; i++) worker()];
  await Future.wait(workers);
  if (failure case final failure?) {
    Error.throwWithStackTrace(failure, failureTrace!);
  }
  return List<R>.from(results);
}
