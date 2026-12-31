import 'package:e1547/shared/shared.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('network budget', () {
    test('is written in the seconds mpv speaks', () {
      // 0 would not mean "no timeout": mpv hands the socket over to
      // ffmpeg's own default instead, and a first connection through a
      // proxy or a slow handshake could still die young.
      expect(VideoPlayer.networkTimeoutSeconds, greaterThan(0));
    });

    test('fits the microseconds ffmpeg accepts', () {
      // ffmpeg's tcp layer takes the timeout as an int32 count of
      // microseconds: anything larger is rejected outright, and the
      // open fails before a socket is even attempted. 22.14.2 passed
      // the budget in milliseconds and broke every remote open behind
      // the fallback channel.
      expect(
        VideoPlayer.networkTimeoutSeconds * 1000000,
        lessThanOrEqualTo(2147483647),
      );
    });
  });
}
