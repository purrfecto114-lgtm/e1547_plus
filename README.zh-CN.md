<table>
  <tr>
    <td width="20%">
      <img src="assets/icon/app/round.png"/>
    </td>
    <td width="80%">
      <h1>e1547 Plus</h1>
      <h4>精致的 e621 浏览器 —— e1547 的增强分支</h4>
      <a href="README.md"><img src="https://img.shields.io/badge/README-English-orange" alt="English"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/commits/master"><img src="https://img.shields.io/github/commit-activity/m/purrfecto114-lgtm/e1547_plus"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/commits/master"><img src="https://img.shields.io/github/last-commit/purrfecto114-lgtm/e1547_plus"></a>
      <a href="blob/master/LICENSE"><img src="https://img.shields.io/github/license/purrfecto114-lgtm/e1547_plus"></a>
      <a href="https://github.com/purrfecto114-lgtm/e1547_plus/releases"><img src="https://img.shields.io/github/downloads/purrfecto114-lgtm/e1547_plus/total"></a>
    </td>
  </tr>
</table>

本文档也提供 [English](README.md) 版本。

**e1547 Plus** 是 [e1547](https://github.com/clynamic/e1547) 的增强分支 —— 由 clragon 与 clynamic 维护的 e621/e926 参考客户端。它保留上游的应用，并补上上游尚缺的部分：经得起中断的下载、可整理的订阅、设备端翻译、面向老旧设备的稳定构建，以及一批安全修复。

- **基线：** 上游 21.2.0，在本分支自己的 `22.x` 发布线上继续演进
- **许可：** GPL-3.0
- **平台：** Android 7.0+、iOS、Windows、Linux
- **语言：** 13 种界面语言，另附中文与日文离线标签词典

> [!IMPORTANT]
> 本分支使用自己的签名密钥，并沿用上游的应用包名（`net.e1547`），因此 Android 不允许它覆盖安装官方版本 —— 参见[安装](#安装)一节。

## 目录

- [本分支新增了什么](#本分支新增了什么)
- [继承自上游的能力](#继承自上游的能力)
- [与上游的关系](#与上游的关系)
- [桌面端还缺什么](#桌面端还缺什么)
- [本地化](#本地化)
- [下载](#下载)
- [安装](#安装)
- [编译与贡献](#编译与贡献)
- [致谢与许可](#致谢与许可)

## 本分支新增了什么

每一项改动都按版本记录在[变更日志](CHANGELOG.md)中。

**经得起中断的下载**

- 大文件下载拆成四路并行的 range 分段，每一段都能各自续传。
- 中断的传输从 `.part` 文件续传，而不是从头再来。
- `ETag`/`Last-Modified` 校验器通过 `If-Range` 续传，部分下载期间被改动的内容会被丢弃而不是追加。
- 完成的下载保留一份本地副本：「本地」标签页列出文件、大小、分享与删除，并可一键清空缓存。文件存放在应用私有目录，系统相册无法索引。
- 下载进度、完成与失败会以系统通知呈现。
- 加载失败的视频会从上次播放位置重载，而不是闪出失败卡片。

**可整理的订阅**

- 关注按图集、画师与标签查询分组，并带一行统计各组数量的标签按钮（[#5](https://github.com/purrfecto114-lgtm/e1547_plus/issues/5)）。
- 关注的更新会在首页与抽屉上显示红点。
- 在黑名单页可以一键屏蔽 AI 生成内容。

**翻译**

- 按需翻译帖子描述、评论与标签（Beta）。
- 页级开关覆盖整个页面及其评论区；关闭时在途请求立即取消。
- 可选内置引擎，或你自己的 OpenAI 兼容端点。
- 离线标签词典：中文 3,999 条、日文 373 条；也可导入自定义词典。

**老旧低配设备上的稳定性**

- 图片缓存按解码尺寸限额，视频播放器池按设备内存封顶，默认值随内存自适应。
- Android 最低版本锁定为 API 24（Android 7.0），而不是跟随 Flutter 默认值。
- 缩略图质量档位加大余量，高画质档直接解码原尺寸图。

**安全**

- 数据库导出不再包含保存的登录凭据，可选 AES-256-GCM 加密，导入流程已加固。
- Cookie WebView 锁定为仅本站可用；数据库文件排除在系统备份之外。
- 请求超时；应用锁使用加盐 PBKDF2 并保留防暴力回退间隔；生物识别锁兼容 Android 7 的指纹 API。
- 日志脱敏器把未知对象替换为占位符，携带鉴权头的模型不会泄漏进日志。

**日常小改进**

- 抽屉里可把本地图片与视频上传到站点，带标签、评分与上传进度。
- 收藏集新增滑动阅读器，记住上次读到的位置。
- 全屏视频新增防误翻锁，并在播放时转为自身比例。
- 首页网格与画师页显示点赞、收藏角标；20 分钟护眼眨眼提醒；设置搜索结果按组归类。

## 继承自上游的能力

浏览、编辑、评论帖子与图集、阅读论坛；通过任务管理器下载图片与视频；收藏、点赞、点踩与关注；DText 解析；带清晰度选择与按需加载的视频；多身份登录与账号切换；AMOLED 等主题；应用内日志查看器；首次启动与设置中的语言、画质选择；PIN 锁与生物识别锁；无痕键盘模式与 18 周岁确认；带页脚与跳页的游标分页；搜索词筛选与元标签自动补全。

## 与上游的关系

本分支基于**上游 21.2.0**，维护自己的 `22.x` 发布线，比上游 `master` 领先约 700 个提交、落后 98 个。分支的改动曾以 [PR #190–#193](https://github.com/clynamic/e1547/pull/190) 回馈上游但未获合并，因此由本分支自行提供。上游 21.2.1–21.2.3（旧 e6 API 兼容、关注标签死循环、iOS 存图与视频崩溃）**尚未回合**。

- **本分支的 issue tracker** —— 分支自身的问题：下载、翻译、Android 7、安全。
- **[上游 issue tracker](https://github.com/clynamic/e1547/issues)** —— 官方版本同样受影响的缺陷，以及应归属上游的功能。
- **[Discord](https://discord.gg/MRwKGqfmUz)** —— 使用问题与账号帮助。

提交 issue 前请先阅读 **[#30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)**。

## 桌面端还缺什么

同一份代码，但桌面版是较年轻的平台。已知差距按影响排序：

- 桌面端无法解决 Cloudflare 质询 —— Cookie WebView 仅移动端可用。
- Windows/Linux 无截屏保护。
- 桌面端无后台同步与通知。
- 更新器打开发布页，而不是就地下载。

其余功能 —— 浏览、视频、宽窗口布局、数据库导入导出 —— 与移动端一致。

## 本地化

界面提供 13 种语言，首次启动或设置中均可选择。日语与俄语已经过母语审校；韩语、意大利语、波兰语和越南语为机器翻译。应用内置两份离线标签词典：中文 3,999 条（繁体由简体生成）与日文 373 条。

添加新语言：在 `lib/l10n` 下创建 `app_<locale>.arb`（含 `app_en.arb` 全部键的翻译），将语言加入 `lib/settings/data/language.dart` 的 `appLanguages`，再运行 `flutter gen-l10n`。

## 截图

<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/1_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/2_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/3_en-US.png" width="30%">
</p>
<p align="center">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/4_en-US.png" width="30%">
  <img src="fastlane/metadata/android/en-US/images/phoneScreenshots/5_en-US.png" width="30%">
</p>

## 下载

安装包发布在 [releases 页面](https://github.com/purrfecto114-lgtm/e1547_plus/releases)。

- **正式版**标记为 “latest”，当前是 **22.14.0**。
- **`rc` 预发布版**跟踪开发进展，可在同一周期内覆盖安装此前的 rc 构建。
- 应用内更新器检查的是本仓库。

更新可用 [obtainium](https://github.com/ImranR98/Obtainium) 管理，应用源填 <https://github.com/purrfecto114-lgtm/e1547_plus/releases/>。

**不在 F-Droid 上架** —— 已在 NSFW 清理中下架（上游 [#182](https://github.com/clynamic/e1547/issues/182)），上游与本分支皆然。

### 证书指纹

- **SHA1：** `29:85:3D:AC:C5:EC:58:A2:7F:2B:AC:8D:C0:E7:5A:A6:67:7C:91:73`
- **SHA256：** `10:71:32:BE:71:8B:99:BC:04:1B:0C:56:85:49:BB:89:26:3B:87:92:4F:67:97:FE:07:0E:F4:E0:90:E5:9F:B9`

可用 [AppVerifier](https://github.com/soupslurpr/AppVerifier) 之类的工具核对下载的 APK。

## 安装

**Android** —— 需要 Android 7.0（API 24）或更高版本。下载[最新 APK](https://github.com/purrfecto114-lgtm/e1547_plus/releases)，用文件管理器打开，点击安装。

| 你的设备 | 文件 |
| --- | --- |
| 支持 64 位（2016 年以后的几乎所有机型） | `e1547-arm64.apk` |
| 仅支持 32 位 | `e1547-armv7.apk` |
| 都不行 | `e1547-universal.apk` |

请优先选择 arm64：32 位进程的内存上限小得多，在老旧设备上应用更容易被系统杀掉。

**iOS** —— 未上架 App Store。按 [Sideloadly](https://sideloadly.io/) 的说明操作，或越狱后安装 releases 页面上的 `e1547.ipa`。

**升级** —— 本分支内的更新可直接覆盖安装旧的分支版本。从官方版本或其他签名不同的构建升级时，Android 会拒绝覆盖（包名相同，均为 `net.e1547`）：先在旧应用导出数据库，卸载，安装本构建后再导入。

## 编译与贡献

使用 Flutter **3.47.4 或更新版本**（取自 `pubspec.yaml` 的下界，CI 原样 pin 这个值）：

```bash
flutter pub get --enforce-lockfile
flutter build apk   # 或 ipa
```

构建桌面安装包还需要 `fastlane` 以及 `.github/workflows/deployment.yml` 中列出的各平台额外要求（Windows 上的 InnoSetup、Linux 上的 GTK 与 mpv 开发库）。

推送前请运行 [AGENTS.md](AGENTS.md) 中列出的检查 —— 本地化同步、发布元数据、`dart format`、`flutter analyze`、`flutter test`。CI 会跑同样的检查，外加对锁定依赖做 OSV 扫描。

参与贡献请使用 issue 模板（仓库已禁用空白 issue），并先阅读 **[#30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)** 了解范围与分流。发版流程写在 [docs/RELEASE.md](docs/RELEASE.md)。

## 致谢与许可

基于 [clragon](https://github.com/clragon) 与 [clynamic](https://github.com/clynamic) 的 [e1547](https://github.com/clynamic/e1547)，最早由 [Perlatus](https://github.com/perlatus) 编写、[Miyoyo](https://github.com/miyoyo) 进行性能优化、aza0 深度测试 —— 完整致谢见上游 credits。中文标签说明融合了 [e621 标签汉化&中文搜索](https://sleazyfork.org/en/scripts/554343) 用户脚本（jcjyids，GPL-3.0-or-later）的社区词典。

感谢 [icemaner](https://github.com/icemaner) 的持续反馈，以及 [kirinouwu](https://github.com/kirinouwu) 的 iOS 14 建议。

本分支为 Android 7 与低内存稳定性而维护。以开源形式提供，不附带任何形式的保证 —— 详见 [LICENSE](LICENSE)。
