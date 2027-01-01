import 'dart:io';

import 'package:e1547/logs/logs.dart';
import 'package:flutter_test/flutter_test.dart';

LogEntry entry() => LogEntry(
  time: DateTime(2026),
  level: LogLevel.warn,
  source: 'Test',
  event: 'test.event',
);

/// A sink that opens fine and fails on the first write, like a disk
/// that filled up: /dev/full answers every write with ENOSPC.
IOSink fullDiskSink(File target) =>
    File('/dev/full').openWrite(mode: FileMode.append);

void main() {
  test('a failed write reopens the file and keeps later entries', () async {
    final Directory dir = await Directory.systemTemp.createTemp('e1547-log');
    addTearDown(() => dir.delete(recursive: true));
    final File file = File('${dir.path}/log.jsonl');
    var opens = 0;
    final JsonLogPrinter printer = JsonLogPrinter(
      file,
      flushInterval: const Duration(milliseconds: 20),
      openSink: (File target) {
        opens++;
        // The first sink is broken, like a disk that filled up; every
        // later one is the real file.
        if (opens == 1) return fullDiskSink(target);
        return target.openWrite(mode: FileMode.append);
      },
    );
    addTearDown(printer.close);

    printer.onLog(entry());
    await Future<void>.delayed(const Duration(milliseconds: 80));
    printer.onLog(entry());
    await printer.close();

    // The first batch rode the reopened sink instead of being lost, and
    // the entries after it reached the file as usual.
    expect(opens, greaterThanOrEqualTo(2));
    expect(printer.droppedBatches, 0);
    expect(await file.readAsLines(), hasLength(2));
  });

  test('a batch nobody can take is dropped and counted', () async {
    final Directory dir = await Directory.systemTemp.createTemp('e1547-log');
    addTearDown(() => dir.delete(recursive: true));
    final File file = File('${dir.path}/log.jsonl');
    final JsonLogPrinter printer = JsonLogPrinter(
      file,
      flushInterval: const Duration(milliseconds: 20),
      openSink: fullDiskSink,
    );
    addTearDown(printer.close);

    printer.onLog(entry());
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(printer.droppedBatches, 1);
    expect(file.existsSync(), isFalse);
  });

  test(
    'a file that cannot be opened yet is opened for its first batch',
    () async {
      final Directory dir = await Directory.systemTemp.createTemp('e1547-log');
      addTearDown(() => dir.delete(recursive: true));
      final File file = File('${dir.path}/log.jsonl');
      var opens = 0;
      final JsonLogPrinter printer = JsonLogPrinter(
        file,
        flushInterval: const Duration(milliseconds: 20),
        openSink: (File target) {
          opens++;
          // The directory is still missing on the first open, the way an
          // evicted temp directory is; it exists for every later one.
          if (opens == 1) throw const FileSystemException('evicted');
          return target.openWrite(mode: FileMode.append);
        },
      );
      addTearDown(printer.close);

      printer.onLog(entry());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      printer.onLog(entry());
      await printer.close();

      expect(opens, greaterThanOrEqualTo(2));
      expect(printer.droppedBatches, 0);
      expect(await file.readAsLines(), hasLength(2));
    },
  );

  test('a warning without a trace captures one', () async {
    final Logs logs = Logs();
    logs.connect();
    addTearDown(logs.close);

    Logger('Test').warn('something failed', {'a': 1}, StateError('x'));
    await Future<void>.delayed(Duration.zero);

    expect(logs.entries.single.stackTrace, isNotNull);
  });
}
