import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatByteSize', () {
    test('uses IEC binary units consistently', () {
      expect(formatByteSize(1024), '1.0 KiB');
      expect(formatByteSize(1024 * 1024), '1.0 MiB');
      expect(formatByteSize(1024 * 1024 * 1024), '1.0 GiB');
    });

    test('drops unnecessary decimals for large values', () {
      expect(formatByteSize(100 * 1024), '100 KiB');
    });

    test('keeps bytes for values below one kibibyte', () {
      expect(formatByteSize(1000), '1000 B');
    });
  });
}
