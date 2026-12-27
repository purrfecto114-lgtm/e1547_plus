import 'package:e1547/follow/follow.dart';
import 'package:flutter_test/flutter_test.dart';

Follow _follow(String tags) => Follow(
  id: 1,
  tags: tags,
  title: null,
  alias: null,
  type: FollowType.update,
  latest: null,
  unseen: 0,
  thumbnail: null,
  updated: null,
);

void main() {
  test('FollowCategory classifies pool, single, and query follows', () {
    expect(_follow('pool:12345').isPool, isTrue);
    expect(_follow('pool:12345').followCategory, FollowCategory.pool);
    expect(_follow('devil-vox').isPool, isFalse);
    expect(_follow('devil-vox').followCategory, FollowCategory.single);
    expect(_follow('wolf rating:s').followCategory, FollowCategory.query);
    expect(_follow('order:score').followCategory, FollowCategory.query);
  });
}
