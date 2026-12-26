import 'dart:io';

import 'package:e1547/task/data/fetcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ensureNoMediaMarker creates an empty .nomedia file', () async {
    final Directory dir = await Directory.systemTemp.createTemp('nomedia-');
    addTearDown(() => dir.delete(recursive: true));

    await ensureNoMediaMarker(dir);

    final File marker = File('${dir.path}/.nomedia');
    expect(marker.existsSync(), isTrue);
    expect(marker.lengthSync(), 0);
  });

  test(
    'privateDownloadDirectoryName scopes hidden cache away from temp root',
    () {
      expect(privateDownloadDirectoryName, 'e1547-private');
    },
  );
}
