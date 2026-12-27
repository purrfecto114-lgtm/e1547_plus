import 'package:e1547/settings/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Eye care interval clamping', () {
    test('clamps values below minimum to 10 minutes', () {
      expect(Settings.clampEyeCareInterval(-5), 10);
      expect(Settings.clampEyeCareInterval(0), 10);
      expect(Settings.clampEyeCareInterval(9), 10);
    });

    test('clamps values above maximum to 120 minutes', () {
      expect(Settings.clampEyeCareInterval(121), 120);
      expect(Settings.clampEyeCareInterval(999), 120);
    });

    test('preserves valid values within [10, 120]', () {
      expect(Settings.clampEyeCareInterval(10), 10);
      expect(Settings.clampEyeCareInterval(20), 20);
      expect(Settings.clampEyeCareInterval(60), 60);
      expect(Settings.clampEyeCareInterval(120), 120);
    });
  });

  group('DiagnosticsPage.formatReport', () {
    test('formats sections and key-value lines cleanly', () {
      final report = DiagnosticsPage.formatReport(const [
        (
          section: 'Application',
          entries: [
            (label: 'Version', value: '22.13.0+282'),
            (label: 'Build mode', value: 'release'),
          ],
        ),
        (section: 'System', entries: [(label: 'OS', value: 'android')]),
      ]);

      expect(
        report,
        '[Application]\nVersion: 22.13.0+282\nBuild mode: release\n\n[System]\nOS: android',
      );
    });
  });
}
