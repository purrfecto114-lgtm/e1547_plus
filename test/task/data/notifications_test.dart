import 'package:e1547/task/data/notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatTransferBytes', () {
    test('formats byte counts across units', () {
      expect(formatTransferBytes(0), '0 B');
      expect(formatTransferBytes(512), '512 B');
      expect(formatTransferBytes(1024), '1.0 KB');
      expect(formatTransferBytes(1572864), '1.5 MB');
      expect(formatTransferBytes(2147483648), '2.0 GB');
    });
  });
}
