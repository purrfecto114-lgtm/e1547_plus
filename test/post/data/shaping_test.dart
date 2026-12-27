import 'package:e1547/post/post.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/posts.dart';

void main() {
  group('PostSummary.aspectRatio', () {
    test('keeps the proportions of real dimensions', () {
      expect(samplePost(height: 50).aspectRatio, 2.0);
      expect(samplePost(width: 50).aspectRatio, 0.5);
    });

    test('falls back to a square when dimensions are absent', () {
      expect(samplePost(width: 0, height: 0).aspectRatio, 1.0);
      expect(samplePost(height: 0).aspectRatio, 1.0);
      expect(samplePost(width: 0).aspectRatio, 1.0);
      expect(samplePost(width: -10).aspectRatio, 1.0);
    });
  });
}
