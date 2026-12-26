import 'package:e1547/shared/widget/video.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  test('hasRealAudioTrack ignores synthetic auto and no tracks', () {
    expect(VideoPlayer.hasRealAudioTrack(const []), isFalse);
    expect(VideoPlayer.hasRealAudioTrack([AudioTrack.auto()]), isFalse);
    expect(VideoPlayer.hasRealAudioTrack([AudioTrack.no()]), isFalse);
    expect(
      VideoPlayer.hasRealAudioTrack([AudioTrack.auto(), AudioTrack.no()]),
      isFalse,
    );
    expect(
      VideoPlayer.hasRealAudioTrack([
        AudioTrack.auto(),
        AudioTrack.no(),
        const AudioTrack('1', 'aac', 'en'),
      ]),
      isTrue,
    );
  });
}
