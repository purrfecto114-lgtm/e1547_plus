<table>
  <tr>
    <td width="20%">
      <img src="assets/icon/app/round.png"/>
    </td>
    <td width="80%">
      <h1>e1547 Plus</h1>
      <h4>A sophisticated e621 browser — enhanced fork of e1547</h4>
      <a href="README.zh-CN.md"><img src="https://img.shields.io/badge/README-简体中文-orange" alt="简体中文"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/commits/master"><img src="https://img.shields.io/github/commit-activity/m/purrfecto114-lgtm/e1547_plus"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/commits/master"><img src="https://img.shields.io/github/last-commit/purrfecto114-lgtm/e1547_plus"></a>
      <a href="blob/master/LICENSE"><img src="https://img.shields.io/github/license/purrfecto114-lgtm/e1547_plus"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/releases"><img src="https://img.shields.io/github/downloads/purrfecto114-lgtm/e1547_plus/total"></a>
    </td>
  </tr>
</table>

**e1547 Plus** is an enhanced fork of [e1547](https://github.com/clynamic/e1547) — the reference e621/e926 client by clragon and clynamic, originally written by Perlatus. It keeps the upstream app and its look, and works on top of it: downloads that survive interruptions, subscriptions you can organize, on-device translation, a build that stays alive on old and small phones, and a set of security fixes.

- **Base:** upstream e1547 21.2.0, carried forward on this fork's own `22.x` release line
- **License:** GPL-3.0, same as upstream
- **Platforms:** Android 7.0+, iOS, Windows, Linux
- **Languages:** 13 interface languages, plus offline tag dictionaries for Chinese and Japanese

> [!IMPORTANT]
> This fork is signed with its own key and keeps the upstream application id (`net.e1547`), so Android refuses to install it over an official build. See [Upgrading](#upgrading).

## Contents

- [What this fork adds](#what-this-fork-adds)
  - [Downloads that survive interruptions](#downloads-that-survive-interruptions)
  - [Subscriptions you can organize](#subscriptions-you-can-organize)
  - [Translation](#translation)
  - [Stability on old and small devices](#stability-on-old-and-small-devices)
  - [Security](#security)
  - [Everyday extras](#everyday-extras)
- [What it inherits from upstream](#what-it-inherits-from-upstream)
- [Relation to upstream](#relation-to-upstream)
- [Desktop: what is missing](#desktop-what-is-missing)
- [Localization](#localization)
- [Screenshots](#screenshots)
- [Download](#download)
- [Installation](#installation)
- [Building from source](#building-from-source)
- [Contributing](#contributing)
- [Credits and license](#credits-and-license)

## What this fork adds

Every change below is listed per release in the [changelog](CHANGELOG.md).

### Downloads that survive interruptions

- Large downloads run as **four parallel range segments**, each resumable on its own, falling back to a single stream when a server ignores ranges mid-flight.
- Interrupted transfers resume from a stable `.part` file instead of restarting from zero.
- The server's `ETag`/`Last-Modified` validator is persisted and resumed through `If-Range`: content that changed under a partial download is discarded instead of appended, and a response that arrives shorter than its own length fails the download instead of saving a truncated file.
- Finished downloads keep a **local copy**. The downloads page splits into two tabs — *Downloading* (active, failed, canceled) and *Local* (kept files with their size, a share action, a delete that also drops the task, and a one-tap clear of the whole cache).
- Kept files live in private app storage by default, so system galleries cannot index them; the local tab's unhide action exports a single file back with its original name.
- Progress, completion and failure surface as **system notifications** with a dedicated status-bar icon. Download ids live in a space apart from the follow notifications, so neither can replace the other, and the permission prompt fires at most once per install — never for users who already declined notifications.
- A video that failed reloads at its last position instead of flashing the failure card, and mpv property warnings no longer mark a video as failed.

### Subscriptions you can organize

- Subscription management buckets follows into **pools**, **artists** and **tag queries**, with a chip row that counts each bucket ([#5](https://github.com/purrfecto114-lgtm/e1547_plus/issues/5)).
- Follow updates carry a dot on the home page and in the drawer.
- AI-generated content can be blocked in one tap from the blacklist page.

### Translation

- On-demand translation of post descriptions, comments and tag labels into the app's language (beta).
- A per-page switch that covers the page and the comments it opens; requests in flight are cancelled when it is switched off.
- Engine choice: the built-in one, or **your own OpenAI-compatible endpoint**.
- Offline tag dictionaries: **3,999** curated Simplified Chinese descriptions (the Traditional Chinese list is generated from them) and **373** Japanese ones. A custom dictionary can be imported.

### Stability on old and small devices

- Image caches sized by their decode dimensions, a video player pool capped by device memory, guarded cache-database access, and memory-adaptive defaults.
- The Android floor is pinned to **API 24 (Android 7.0)** instead of following the Flutter default.
- Thumbnail quality tiers carry more headroom, and the high tier decodes grid stills from the full-size file.

### Security

- Database exports no longer carry saved logins, and can be protected with **AES-256-GCM** (with a password prompt on import); imports are hardened.
- The cookie webview is locked down to this site only.
- Database files are excluded from OS backups.
- Request timeouts; a salted PBKDF2 app pin with a persisted backoff against guessing; a biometric lock that works on Android 7's fingerprint API.
- The log redactor replaces unknown objects with a placeholder, so models carrying auth headers cannot leak into the log.
- The TLS context keeps the system's trusted roots alongside the bundled ones.

### Everyday extras

- **Upload local images and videos to the site** from the drawer: ratings, tags, sources, parent post and description, with upload progress and a cancel button.
- Collection detail pages gained a **swipe reader** that remembers the last post you reached and offers to resume there next time.
- Fullscreen videos gained an **anti-misclick lock**: the button on the screen edge freezes post swipes while playback controls keep working. A setting applies the same protection automatically.
- Fullscreen videos turn the screen to their own aspect ratio.
- Like and favorite badges on the home grid and on artist pages.
- A 20-minute eye-care blink reminder.
- Settings search results are grouped by section.

## What it inherits from upstream

Everything upstream already does is still here:

- Browse, edit and comment on posts, browse pools, and read the forum: topics, replies, category filters and posting.
- Download images and videos through a task manager, with mid-transfer cancellation and retryable failures.
- Favorite, vote and follow posts; follow tags with notifications; a local blacklist.
- DText parsing, and video support with a quality picker, on-demand loading, and optional prefetching of the videos next to the one you open.
- Multiple identities with per-identity data and account switching; AMOLED among the app themes; an in-app log viewer.
- Multilingual interface, with language and media quality selection during onboarding and in the settings.
- PIN and biometric device locks, with the system's screenshot blocker over the app switcher (off by default).
- An incognito keyboard mode, and an 18+ age confirmation before logging in.
- Stable cursor pagination with a page footer and page jumping.
- Search filters for special search terms (order, rating, file type…), with metatag autocomplete grouped into labeled sections.

## Relation to upstream

- This fork is based on **upstream 21.2.0** and carries its own `22.x` release line. As of 2026-12-27 it is roughly 700 commits ahead of upstream `master` and 98 behind it.
- The fork's changes were offered back upstream as pull requests ([#190](https://github.com/clynamic/e1547/pull/190)–[#193](https://github.com/clynamic/e1547/pull/193)). They stayed unmerged there, so this fork ships them on its own release line instead.
- Upstream fixes that are **not yet merged here** (as of 2026-12-27):
  - [21.2.1](https://github.com/clynamic/e1547/releases/tag/21.2.1%2B109) — old e6 API compatibility
  - [21.2.2](https://github.com/clynamic/e1547/releases/tag/21.2.2%2B110) — infinite loops on garbage follow tags
  - [21.2.3](https://github.com/clynamic/e1547/releases/tag/21.2.3%2B111) — saving to photos on iOS, video player crashes
- Where to report what:
  - **This fork's tracker** — for anything specific to the fork: the download manager, the translation layer, the Android 7 work, the security batch.
  - **[Upstream's tracker](https://github.com/clynamic/e1547/issues)** — for bugs that reproduce on the official app too, and for features that belong upstream.
  - **[Discord](https://discord.gg/MRwKGqfmUz)** — usage questions, account help, and general discussion.
- Read **[issue #30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30) before opening an issue** — it states the submission rules and the routing above.

## Desktop: what is missing

The desktop builds are compiled from the same code, but they are the younger siblings. Known gaps, in rough order of impact:

- **Cloudflare challenges cannot be solved on desktop** — the cookie webview is mobile only, so desktop users can only retry and wait.
- **No screen capture protection on Windows/Linux** — the secure display setting hides itself there (Windows has a native equivalent, not yet wired up).
- **No background sync or notifications on desktop** — follow updates refresh while the app is open only.
- **The updater opens the releases page** on every platform, instead of downloading in place; the version list it is reached through is pre-filtered by platform.

Everything else — browsing, videos, the adaptive wide window layout, database import and export, the full interface — behaves the same as on mobile.

## Localization

The interface is available in **13 languages**, selectable on the first-launch welcome screen or in the settings at any time. Japanese and Russian have had a native review pass; Korean, Italian, Polish and Vietnamese are machine translated, not yet reviewed by native speakers.

Two offline tag dictionaries ship with the app — 3,999 Simplified Chinese descriptions with the Traditional Chinese list generated from them, and 373 Japanese descriptions — because the site's tag wikis are English only.

To add another language, create an `app_<locale>.arb` file in `lib/l10n` with translations for every key of `app_en.arb`, add the language to `appLanguages` in `lib/settings/data/language.dart`, and run `flutter gen-l10n`.

## Screenshots

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3_en-US.png" width="30%">
</p>
<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/5_en-US.png" width="30%">
</p>

## Download

APK, IPA, Windows and Linux packages are published on the [releases page](https://github.com/purrfecto114-lgtm/e1547_plus/releases).

- **Stable** releases are marked "latest". As of 2026-12-27 the latest stable is **22.13.3**.
- **`rc` pre-releases** track work in progress and install over earlier rc builds of the same cycle. The 22.14.0 cycle is currently in release candidates, the newest being **22.14.0-rc.4**.
- The in-app updater checks **this repository** for new versions.

Updates can be managed with [obtainium](https://github.com/ImranR98/Obtainium), using <https://github.com/purrfecto114-lgtm/e1547_plus/releases/> as the app source.

**Not on F-Droid.** F-Droid removed the app as part of its NSFW purge (upstream [issue #182](https://github.com/clynamic/e1547/issues/182)), so there is no F-Droid package to install or update from — neither for upstream nor for this fork. Get the builds from the [releases page](https://github.com/purrfecto114-lgtm/e1547_plus/releases).

### Certificate fingerprints

To verify the authenticity of a downloaded APK, check the signing certificate fingerprints:

- **SHA1:** `29:85:3D:AC:C5:EC:58:A2:7F:2B:AC:8D:C0:E7:5A:A6:67:7C:91:73`
- **SHA256:** `10:71:32:BE:71:8B:99:BC:04:1B:0C:56:85:49:BB:89:26:3B:87:92:4F:67:97:FE:07:0E:F4:E0:90:E5:9F:B9`

via a tool like [AppVerifier](https://github.com/soupslurpr/AppVerifier).

## Installation

### On Android

Requires **Android 7.0 (API 24)** or newer.

1. Download the [latest APK](https://github.com/purrfecto114-lgtm/e1547_plus/releases).
2. Open it on your Android device with a file manager.
3. Click install.

#### Which APK should I download?

| Your device | File |
| --- | --- |
| 64-bit support (almost every phone from 2016 onwards) | `e1547-arm64.apk` |
| 32-bit only | `e1547-armv7.apk` |
| Neither works | `e1547-universal.apk` |

Prefer the arm64 build whenever your device supports it: 32-bit processes have a much smaller memory limit, which makes the app far more likely to be killed by the OS on old, low-memory devices.

### On iOS

The app is not available in the App Store — follow the instructions on [Sideloadly](https://sideloadly.io/), or jailbreak your device and install the `e1547.ipa` from the [releases page](https://github.com/purrfecto114-lgtm/e1547_plus/releases) directly.

### Upgrading

Updates within this fork install right over older fork releases. Coming from the official release or another differently-signed build, Android will refuse to install over it (the application id is the same, `net.e1547`): export your database from the old app's settings first, uninstall it, install this build, and import the database again.

## Building from source

1. Install [Flutter](https://flutter.dev/docs/get-started/install) **3.47.4 or newer** (stable). The version is the lower bound in `pubspec.yaml`'s `environment.flutter`, and CI pins exactly that value for reproducible builds.
2. Clone this repository.
3. `flutter pub get --enforce-lockfile`
4. `flutter build apk` or `flutter build ipa`

Building the desktop packages additionally needs `fastlane` and the per-platform requirements listed in `.github/workflows/deployment.yml` — InnoSetup on Windows, the GTK and mpv development libraries on Linux.

Before you push, run the checks in [AGENTS.md](AGENTS.md):

```bash
python3 tool/check_translations.py
flutter gen-l10n && git diff --exit-code lib/l10n
python3 tool/check_release_metadata.py
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

CI (`.github/workflows/validation.yml`) runs the same steps on every push and pull request, plus an OSV scan of the locked Ruby and Pub dependencies.

## Contributing

- **Read [issue #30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30) first.** It explains the scope of this repository, the submission rules, and which tracker a given report belongs in.
- Use the issue templates: bug report, feature request, performance/network, translation report. Blank issues are disabled.
- Localization changes must update every `lib/l10n/app_*.arb` file and regenerate the localizations — the generated files are committed, and CI fails on a stale checkout.
- When bumping `pubspec.yaml`, keep `CHANGELOG.md` and `fastlane/metadata/android/en-US/changelogs/<build>.txt` in sync; the release pipeline reads all three and fails loudly if they disagree.
- Cutting a release is documented in [docs/RELEASE.md](docs/RELEASE.md).

## Credits and license

Based on [e1547](https://github.com/clynamic/e1547) by [clragon](https://github.com/clragon) and [clynamic](https://github.com/clynamic), originally written by [Perlatus](https://github.com/perlatus), with performance optimisations by [Miyoyo](https://github.com/miyoyo) and extensive bug hunting by aza0 — see the upstream credits for the full picture. The Chinese offline tag descriptions incorporate the community dictionary of the [e621 标签汉化&中文搜索](https://sleazyfork.org/en/scripts/554343) userscript by jcjyids (GPL-3.0-or-later).

Feature directions and bug reports came from this repository's issues — thanks to [icemaner](https://github.com/icemaner) for the steady feedback, and to [kirinouwu](https://github.com/kirinouwu) for the iOS 14 suggestion.

This fork is maintained for Android 7 and low-memory stability.

This software is provided as open source, without any warranty of any kind — see the [GNU General Public License](LICENSE) for details.
