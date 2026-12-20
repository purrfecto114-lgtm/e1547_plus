import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:e1547/app/app.dart';
import 'package:e1547/identity/identity.dart';
import 'package:e1547/task/task.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts the SELECT statements a repository run issues against a table.
class SelectCounter extends QueryInterceptor {
  SelectCounter(this.table);

  final String table;
  int selects = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    if (statement
        .toUpperCase()
        .replaceAll('"', '')
        .contains('FROM ${table.toUpperCase()}')) {
      selects++;
    }
    return executor.runSelect(statement, args);
  }
}

void main() {
  late AppDatabase sqlite;
  late TaskRepository repository;
  late int identity;
  late SelectCounter counter;

  setUp(() async {
    counter = SelectCounter('tasks_table');
    sqlite = AppDatabase(NativeDatabase.memory().interceptWith(counter));
    repository = TaskRepository(database: sqlite);
    identity = (await IdentityRepository(
      sqlite,
    ).add(const IdentityRequest(host: 'e621.net', username: 'tester'))).id;
  });

  tearDown(() => sqlite.close());

  group('TaskRepository.addAll', () {
    test('dedupes a whole batch with one lookup query', () async {
      // A task already active absorbs its request into `merged`; a
      // request duplicating one from the same batch merges silently —
      // the task it merges into is this batch's own insert, already
      // reported through `created`.
      final existing = await repository.add(
        const TaskRequest(action: TaskAction.download, postId: 99),
        identity,
      );
      expect(existing.postId, 99);

      final requests = [
        for (int i = 0; i < 5; i++)
          TaskRequest(action: TaskAction.download, postId: 100 + i),
        // a duplicate of an earlier request in this same batch
        const TaskRequest(action: TaskAction.download, postId: 100),
        // a duplicate of the task that was already active
        const TaskRequest(action: TaskAction.download, postId: 99),
      ];

      counter.selects = 0;
      final (:created, :merged) = await repository.addAll(requests, identity);

      expect(created.map((e) => e.postId), [100, 101, 102, 103, 104]);
      expect(merged.map((e) => e.postId), [99]);
      expect(counter.selects, 1);
      expect(await repository.length(identity: identity), 6);
    });

    test('a duplicate download keeps matching on its file url', () async {
      const url = 'https://example.com/a.webm';
      final first = await repository.add(
        const TaskRequest(
          action: TaskAction.download,
          postId: 200,
          metadata: TaskMetadata(fileUrl: url),
        ),
        identity,
      );
      expect(first.postId, 200);

      final (:created, :merged) = await repository.addAll([
        const TaskRequest(
          action: TaskAction.download,
          postId: 200,
          metadata: TaskMetadata(fileUrl: url),
        ),
        const TaskRequest(
          action: TaskAction.download,
          postId: 200,
          // A replaced file is a new download, not a duplicate.
          metadata: TaskMetadata(fileUrl: 'https://example.com/b.webm'),
        ),
      ], identity);

      expect(created, hasLength(1));
      expect(merged, hasLength(1));
      expect(merged.single.postId, 200);
      expect(merged.single.metadata?.fileUrl, url);
    });
  });
}
