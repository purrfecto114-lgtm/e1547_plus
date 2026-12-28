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

Read this in [简体中文](README.zh-CN.md).

**e1547 Plus** is an enhanced fork of [e1547](https://github.com/clynamic/e1547), the reference e621/e926 client by clragon and clynamic. It keeps the upstream app and adds what upstream still lacks: downloads that survive interruptions, subscriptions you can organize, on-device translation, a stable build for old phones, and a set of security fixes.

- **Base:** upstream 21.2.0, carried forward on this fork's own `22.x` release line
- **License:** GPL-3.0
- **Platforms:** Android 7.0+, iOS, Windows, Linux
- **Languages:** 13 interface languages, plus offline tag dictionaries for Chinese and Japanese

> [!IMPORTANT]
> Signed with this fork's own key and the upstream application id (`net.e1547`), so Android refuses to install it over an official build — see [Upgrading](#installation).

## Contents

- [What this fork adds](#what-this-fork-adds)
- [What it inherits from upstream](#what-it-inherits-from-upstream)
- [Relation to upstream](#relation-to-upstream)
- [Desktop: what is missing](#desktop-what-is-missing)
- [Localization](#localization)
- [Download](#download)
- [Installation](#installation)
- [Building and contributing](#building-and-contributing)
- [Credits and license](#credits-and-license)

## What this fork adds

Every change is listed per release in the [changelog](CHANGELOG.md).

**Downloads that survive interruptions**

- Large downloads run as four parallel range segments, each resumable on its own.
- Interrupted transfers resume from a `.part` file instead of restarting.
- `ETag`/`Last-Modified` validators resume through `If-Range`, so content that changed under a partial download is discarded instead of appended.
- Finished downloads keep a local copy: a *Local* tab lists them with size, share and delete, and can clear the cache in one tap. Files stay in private storage, so system galleries cannot index them.
- Progress, completion and failure surface as system notifications.
- A failed video reloads at its last position instead of flashing the failure card.

**Subscriptions you can organize**

- Follows bucket into pools, artists and tag queries, with a chip row counting each bucket ([#5](https://github.com/purrfecto114-lgtm/e1547_plus/issues/5)).
- Follow updates carry a dot on the home page and in the drawer.
- AI-generated content can be blocked in one tap from the blacklist page.

**Translation**

- On-demand translation of post descriptions, comments and tag labels (beta).
- A per-page switch covers the page and the comments it opens; in-flight requests are cancelled when it is turned off.
- Built-in engine, or your own OpenAI-compatible endpoint.
- Offline tag dictionaries: 3,999 Chinese and 373 Japanese entries. A custom dictionary can be imported.

**Stability on old and small devices**

- Image caches sized by their decode dimensions, a video player pool capped by device memory, memory-adaptive defaults.
- The Android floor is pinned to API 24 (Android 7.0) instead of following the Flutter default.
- More headroom in the thumbnail quality tiers; the high tier decodes grid stills from the full-size file.

**Security**

- Database exports no longer carry saved logins, can be protected with AES-256-GCM, and imports are hardened.
- The cookie webview is locked to this site only; database files are excluded from OS backups.
- Request timeouts, a salted PBKDF2 app pin with brute-force backoff, and a biometric lock that works on Android 7's fingerprint API.
- The log redactor replaces unknown objects, so models carrying auth headers cannot leak into the log.

**Everyday extras**

- Upload local images and videos to the site from the drawer, with tags, ratings and upload progress.
- Collection pages gained a swipe reader that remembers where you stopped.
- Fullscreen videos gained an anti-misclick lock, and turn the screen to their own aspect ratio.
- Like and favorite badges on the home grid and artist pages, a 20-minute eye-care blink, grouped settings search results.

## What it inherits from upstream

Browsing, editing and commenting on posts, pools and the forum; image and video downloads through a task manager; favorites, votes and follows; DText parsing; video with a quality picker and on-demand loading; multiple identities and account switching; themes including AMOLED; an in-app log viewer; a language and media quality picker at first launch and in the settings; PIN and biometric locks; an incognito keyboard mode and an 18+ age confirmation; cursor pagination with a page footer; search filters and metatag autocomplete.

## Relation to upstream

Based on upstream **21.2.0**, this fork runs its own `22.x` line and sits roughly 700 commits ahead of upstream `master` and 98 behind it. Its changes were offered upstream as [PRs #190–#193](https://github.com/clynamic/e1547/pull/190) and stayed unmerged there, so the fork ships them itself. Upstream 21.2.1–21.2.3 (old e6 API compatibility, follow-tag loops, iOS photo saving and video crashes) are **not merged here yet**.

- **This fork's tracker** — fork-specific issues: downloads, translation, Android 7, security.
- **[Upstream's tracker](https://github.com/clynamic/e1547/issues)** — bugs that also affect the official app, and features that belong upstream.
- **[Discord](https://discord.gg/MRwKGqfmUz)** — usage questions and account help.

Read **[issue #30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)** before opening an issue.

## Desktop: what is missing

Same code, but the younger sibling. Known gaps, worst first:

- Cloudflare challenges cannot be solved on desktop — the cookie webview is mobile only.
- No screen capture protection on Windows/Linux.
- No background sync or notifications on desktop.
- The updater opens the releases page instead of downloading in place.

Everything else — browsing, videos, the wide window layout, database import and export — behaves as on mobile.

## Localization

13 interface languages, selectable on first launch or in the settings. Japanese and Russian have had a native review pass; Korean, Italian, Polish and Vietnamese are machine translated. Two offline tag dictionaries ship with the app: 3,999 Chinese entries (the Traditional list is generated from them) and 373 Japanese ones.

To add a language, create an `app_<locale>.arb` file in `lib/l10n` with every key of `app_en.arb`, add it to `appLanguages` in `lib/settings/data/language.dart`, and run `flutter gen-l10n`.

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

Packages are published on the [releases page](https://github.com/purrfecto114-lgtm/e1547_plus/releases).

- **Stable** releases are marked "latest" — currently **22.14.0**.
- **`rc` pre-releases** track work in progress and install over earlier rc builds of the same cycle.
- The in-app updater checks this repository.

Manage updates with [obtainium](https://github.com/ImranR98/Obtainium), source: <https://github.com/purrfecto114-lgtm/e1547_plus/releases/>.

**Not on F-Droid** — it was removed in the NSFW purge (upstream [#182](https://github.com/clynamic/e1547/issues/182)), for upstream and for this fork.

### Certificate fingerprints

- **SHA1:** `29:85:3D:AC:C5:EC:58:A2:7F:2B:AC:8D:C0:E7:5A:A6:67:7C:91:73`
- **SHA256:** `10:71:32:BE:71:8B:99:BC:04:1B:0C:56:85:49:BB:89:26:3B:87:92:4F:67:97:FE:07:0E:F4:E0:90:E5:9F:B9`

Verify a downloaded APK with a tool like [AppVerifier](https://github.com/soupslurpr/AppVerifier).

## Installation

**Android** — needs Android 7.0 (API 24) or newer. Download the [latest APK](https://github.com/purrfecto114-lgtm/e1547_plus/releases), open it in a file manager, tap install.

| Your device | File |
| --- | --- |
| 64-bit (almost every phone from 2016 on) | `e1547-arm64.apk` |
| 32-bit only | `e1547-armv7.apk` |
| Neither works | `e1547-universal.apk` |

Prefer arm64: 32-bit processes have a far smaller memory limit, so the OS kills the app more easily on old devices.

**iOS** — not on the App Store. Use [Sideloadly](https://sideloadly.io/), or install `e1547.ipa` from the releases page on a jailbroken device.

**Upgrading** — fork releases install over older fork releases. Coming from the official build or any differently-signed one, Android refuses (same application id, `net.e1547`): export your database from the old app, uninstall, install this build, import the database.

## Building and contributing

Build with Flutter **3.47.4+** (the lower bound in `pubspec.yaml`, which CI pins):

```bash
flutter pub get --enforce-lockfile
flutter build apk   # or ipa
```

Desktop packages additionally need `fastlane` and the per-platform requirements in `.github/workflows/deployment.yml` (InnoSetup on Windows, GTK and mpv development libraries on Linux).

Before pushing, run the checks in [AGENTS.md](AGENTS.md) — localization sync, release metadata, `dart format`, `flutter analyze`, `flutter test`. CI runs the same, plus an OSV scan of the locked dependencies.

Contributions: use the issue templates (blank issues are disabled), and read **[#30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)** first for scope and routing. Cutting a release is documented in [docs/RELEASE.md](docs/RELEASE.md).

## Credits and license

Based on [e1547](https://github.com/clynamic/e1547) by [clragon](https://github.com/clragon) and [clynamic](https://github.com/clynamic), originally by [Perlatus](https://github.com/perlatus), with performance work by [Miyoyo](https://github.com/miyoyo) and extensive bug hunting by aza0 — see the upstream credits. The Chinese tag descriptions incorporate the community dictionary of the [e621 标签汉化&中文搜索](https://sleazyfork.org/en/scripts/554343) userscript by jcjyids (GPL-3.0-or-later).

Thanks to [icemaner](https://github.com/icemaner) for the steady feedback and [kirinouwu](https://github.com/kirinouwu) for the iOS 14 suggestion.

This fork is maintained for Android 7 and low-memory stability. Open source, without any warranty of any kind — see [LICENSE](LICENSE).
