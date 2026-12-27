import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/posts.dart';

void main() {
  group('InvalidFavoritesCleaner', () {
    test('identifies deleted and undisplayable posts', () {
      // The file must exist for a post to be displayable.
      final valid = samplePost(file: 'https://example.com/a.jpg');
      final deleted = valid.copyWith(id: 2, isDeleted: true);
      final swf = valid.copyWith(id: 3, ext: 'swf');

      expect(InvalidFavoritesCleaner.isInvalid(valid), isFalse);
      expect(InvalidFavoritesCleaner.isInvalid(deleted), isTrue);
      expect(InvalidFavoritesCleaner.isInvalid(swf), isTrue);

      final found = InvalidFavoritesCleaner.findInvalidPosts([
        valid,
        deleted,
        swf,
      ]);
      expect(found.map((e) => e.id), [2, 3]);
    });
  });
}
