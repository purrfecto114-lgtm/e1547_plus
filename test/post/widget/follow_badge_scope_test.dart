import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isFollowBadgeHiddenForQuery', () {
    test(
      'keeps badge visible on home, empty, and broad multi-tag searches',
      () {
        expect(isFollowBadgeHiddenForQuery('', ['alice']), isFalse);
        expect(isFollowBadgeHiddenForQuery(null, ['alice']), isFalse);
        expect(isFollowBadgeHiddenForQuery('order:rank', ['alice']), isFalse);
        expect(isFollowBadgeHiddenForQuery('wolf canine', ['alice']), isFalse);
        expect(isFollowBadgeHiddenForQuery('alice solo', ['alice']), isFalse);
      },
    );

    test('hides badge inside pools and single-artist pages', () {
      expect(isFollowBadgeHiddenForQuery('pool:123', ['alice']), isTrue);
      expect(
        isFollowBadgeHiddenForQuery('pool:123 order:pool', ['alice']),
        isTrue,
      );
      expect(isFollowBadgeHiddenForQuery('alice', ['alice']), isTrue);
      expect(
        isFollowBadgeHiddenForQuery('Alice order:score', ['alice']),
        isTrue,
      );
      expect(isFollowBadgeHiddenForQuery('bob', ['alice']), isFalse);
    });
  });
}
