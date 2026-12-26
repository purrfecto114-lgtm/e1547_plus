import 'package:e1547/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pub_semver/pub_semver.dart';

void main() {
  // The deployment workflow's test_release path cuts tags of the form
  // 0.0.0-test.<run>+<build>. Whatever the updater offers has to come
  // from tags that outrank the installed version, so the shape below is
  // what keeps a manual test build invisible to every client.
  test('a test tag never outranks the released version', () {
    final Version current = Version.parse('22.9.5+241');
    final Version testTag = Version.parse('0.0.0-test.48+241');
    // filterNewVersions drops anything whose compareTo(current) < 1,
    // before the beta gate ever looks at it.
    expect(testTag.compareTo(current) < 1, isTrue);
    // The prioritize gate would reject it for non-beta users as well.
    expect(Version.prioritize(testTag, current) < 1, isTrue);
    // Sanity: the released rc does outrank the stable, so beta gating
    // still works as designed.
    final Version rc = Version.parse('22.10.0+242-rc.1');
    expect(rc.compareTo(current) > 0, isTrue);
  });

  test('a test tag cut from a prerelease pubspec never outranks it', () {
    final Version current = Version.parse('22.14.0-rc.4+293');
    // The naive scheme — suffixing the pubspec version — only stays
    // below a stable version. Cut from a prerelease it ranks HIGHER:
    // semver compares prerelease lists element by element and the
    // longer list wins once the shared prefix is equal, so a beta
    // install on the rc itself would be offered the test build.
    final Version naive = Version.parse('22.14.0-rc.4-test.48+293');
    expect(naive.compareTo(current) > 0, isTrue);
    // The shipped scheme pins the main version below every released
    // 22.x version, so no installed version — stable, rc, or older —
    // can ever see the test tag as an update.
    final Version testTag = Version.parse('0.0.0-test.48+293');
    expect(testTag.compareTo(current) < 1, isTrue);
    expect(testTag.compareTo(Version.parse('22.13.2+288')) < 1, isTrue);
    expect(Version.prioritize(testTag, current) < 1, isTrue);
  });

  group('changelogPreview', () {
    test('keeps a short changelog whole', () {
      final (String text, bool truncated) = changelogPreview('fixed a bug');
      expect(text, 'fixed a bug');
      expect(truncated, isFalse);
    });

    test('cuts a long changelog back to a word boundary', () {
      final String long = 'word ' * 400;
      final (String text, bool truncated) = changelogPreview(long);
      expect(truncated, isTrue);
      expect(text.length, lessThanOrEqualTo(changelogPreviewLimit));
      expect(
        text.endsWith('word'),
        isTrue,
        reason: 'the cut recovers to the last space, not mid-word',
      );
    });

    test('treats a missing changelog as empty', () {
      final (String text, bool truncated) = changelogPreview(null);
      expect(text, isEmpty);
      expect(truncated, isFalse);
    });
  });
}
