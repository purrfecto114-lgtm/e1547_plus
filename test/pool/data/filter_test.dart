import 'package:e1547/pool/pool.dart';
import 'package:flutter_test/flutter_test.dart';

Pool _pool(int id) => Pool(
  id: id,
  name: 'name $id',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  description: '',
  postIds: const [1, 2],
  postCount: 2,
  active: true,
);

void main() {
  group('isPoolDenied', () {
    test('returns true when pool:<id> is in denylist', () {
      final pool = _pool(42);
      expect(isPoolDenied(pool, denylist: ['pool:42']), isTrue);
      expect(isPoolDenied(pool, denylist: ['  POOL:42 # spam']), isTrue);
      expect(isPoolDenied(pool, denylist: ['pool:99']), isFalse);
    });
  });
}
