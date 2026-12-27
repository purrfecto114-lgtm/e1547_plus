import 'package:e1547/post/post.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../_support/posts.dart';

void main() {
  group('PostFullscreenState.rotationsForVideo', () {
    test('a landscape video locks the screen sideways', () {
      expect(PostFullscreenState.rotationsForVideo(16 / 9), const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    });

    test('a portrait video keeps the screen upright', () {
      expect(PostFullscreenState.rotationsForVideo(9 / 16), const [
        DeviceOrientation.portraitUp,
      ]);
    });

    test('a square video and a dimensions fallback stay upright', () {
      // A post without dimensions falls back to a square aspect ratio,
      // which is not wider than one, so the screen does not turn.
      expect(
        PostFullscreenState.rotationsForVideo(
          samplePost(width: 0, height: 0).aspectRatio,
        ),
        const [DeviceOrientation.portraitUp],
      );
      expect(PostFullscreenState.rotationsForVideo(1), const [
        DeviceOrientation.portraitUp,
      ]);
    });
  });
}
