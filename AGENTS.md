# Repository Guidelines

Before opening a PR or pushing changes, run the relevant local checks in order:

1. **Localization sync** — when adding or changing UI copy, update `lib/l10n/app_en.arb` and all other `lib/l10n/app_*.arb` files:
   ```bash
   python3 tool/check_translations.py
   flutter gen-l10n && git diff --exit-code lib/l10n
   ```
   To audit dead message keys (informational, non-blocking):
   ```bash
   python3 tool/check_translations.py --check-unused
   ```
2. **Release metadata** — when bumping `pubspec.yaml`, keep `CHANGELOG.md` and `fastlane/metadata/android/en-US/changelogs/<build>.txt` (<= 500 chars) in sync:
   ```bash
   python3 tool/check_release_metadata.py
   ```
3. **Formatting, analysis, and tests**:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
4. **Logging & secrets** — never pass full models with credentials (e.g. `Identity` containing `headers`) into `Logger` contexts; log only non-sensitive identifiers (`id`, `host`).
5. **Download integrity** — preserve `Content-Range` and `If-Range` / validator checks when modifying `lib/task/data/fetcher.dart`.
