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

**e1547 Plus** 是 [e1547](https://github.com/clynamic/e1547) 的增强分支 —— 由 clragon 与 clynamic 维护、最早由 Perlatus 编写的 e621/e926 参考客户端。它保留上游的应用与界面，并在其之上继续开发：断点续传的下载、可整理的订阅、设备端翻译、面向老旧低配设备的稳定构建，以及一批安全修复。

- **基线：** 上游 e1547 21.2.0，在本分支自己的 `22.x` 发布线上继续演进
- **许可：** GPL-3.0，与上游一致
- **平台：** Android 7.0+、iOS、Windows、Linux
- **语言：** 13 种界面语言，另附中文与日文离线标签词典

> [!IMPORTANT]
> 本分支使用自己的签名密钥，并沿用上游的应用包名（`net.e1547`），因此 Android 不允许它覆盖安装官方版本。参见[升级](#升级)一节。

## 目录

- [本分支新增了什么](#本分支新增了什么)
  - [经得起中断的下载](#经得起中断的下载)
  - [可整理的订阅](#可整理的订阅)
  - [翻译](#翻译)
  - [老旧低配设备上的稳定性](#老旧低配设备上的稳定性)
  - [安全](#安全)
  - [日常小改进](#日常小改进)
- [继承自上游的能力](#继承自上游的能力)
- [与上游的关系](#与上游的关系)
- [桌面端还缺什么](#桌面端还缺什么)
- [本地化](#本地化)
- [截图](#截图)
- [下载](#下载)
- [安装](#安装)
- [从源码编译](#从源码编译)
- [参与贡献](#参与贡献)
- [致谢与许可](#致谢与许可)

## 本分支新增了什么

以下每一项改动都按版本记录在[变更日志](CHANGELOG.md)中。

### 经得起中断的下载

- 大文件下载拆成 **四路并行的 range 分段**，每一段都能各自续传；服务端中途忽略 range 时自动退回单流下载。
- 中断的传输从稳定的 `.part` 文件续传，而不是从头再来。
- 服务端的 `ETag`/`Last-Modified` 校验器会被保存，并通过 `If-Range` 续传：部分下载期间内容被改动的部分会被丢弃而不是追加；响应长度短于自身声明长度时判定下载失败，而不是存下一个截断文件。
- 完成的下载会保留一份**本地副本**。下载页拆成两个标签页 ——「下载中」（进行中、失败、已取消）与「本地」（保留的文件，含大小、一键分享、删除时同时移除任务记录，以及一键清空整个缓存）。
- 保留的文件默认存放在应用私有目录，系统相册无法索引；「本地」页的导出操作可以把单个文件以原始文件名导出。
- 下载进度、完成与失败会以**系统通知**呈现，并使用专用的状态栏图标。下载通知与关注通知使用相互独立的通知 ID 空间，互不覆盖；权限提示每次安装最多询问一次 —— 已经拒绝过通知的用户不会再被询问。
- 加载失败的视频会从上次播放位置重载，而不是直接闪出失败卡片；mpv 的属性警告不再误判视频失败。

### 可整理的订阅

- 订阅管理分为**图集**、**画师**与**标签查询**三组，并带一行统计各组数量的标签按钮（[#5](https://github.com/purrfecto114-lgtm/e1547_plus/issues/5)）。
- 关注的更新会在首页与抽屉上显示红点。
- 在黑名单页可以一键屏蔽 AI 生成内容。

### 翻译

- 按需翻译帖子描述、评论与标签标签为应用语言（Beta）。
- 页级开关覆盖整个页面及其展开的评论区；关闭时在途请求立即取消。
- 翻译引擎可选：内置引擎，或**你自己的 OpenAI 兼容端点**。
- 离线标签词典：**3,999** 条简体中文说明（繁体版本由简体生成）与 **373** 条日文说明；也可导入自定义词典。

### 老旧低配设备上的稳定性

- 图片缓存按解码尺寸限额，视频播放器池按设备内存封顶，缓存数据库访问带异常防护，默认值随内存自适应。
- Android 最低版本锁定为 **API 24（Android 7.0）**，而不是跟随 Flutter 的默认值。
- 缩略图质量档位加大余量，高画质档直接解码原尺寸图。

### 安全

- 数据库导出不再包含保存的登录凭据，并可选 **AES-256-GCM** 加密（导入时要求输入密码）；导入流程已加固。
- Cookie WebView 锁定为仅本站可用。
- 数据库文件排除在系统备份之外。
- 请求超时；应用锁使用加盐 PBKDF2 并保留防暴力猜测的回退间隔；生物识别锁兼容 Android 7 的指纹 API。
- 日志脱敏器把未知对象替换为占位符，携带鉴权头的模型不会泄漏进日志。
- TLS 上下文同时保留系统信任根与内置信任根。

### 日常小改进

- 抽屉新增上传区，可把本地图片与视频直接上传到站点：评分、标签、来源、父贴与描述，带上传进度与取消按钮。
- 收藏集详情页新增**滑动阅读器**，记住上次读到的位置，下次可以继续。
- 全屏视频新增**防误翻锁**：屏幕边缘的按钮会冻结帖子滑动，播放控制仍然可用；设置中可让该保护自动生效。
- 横版视频全屏播放时自动转为横屏。
- 首页网格与画师页显示点赞、收藏角标。
- 20 分钟护眼眨眼提醒。
- 设置内的搜索结果按分组归类。

## 继承自上游的能力

上游已有的功能全部保留：

- 浏览、编辑、评论帖子，浏览图集，阅读论坛：主题、回复、分类筛选与发帖。
- 通过任务管理器下载图片与视频，支持传输中途取消与失败重试。
- 收藏、点赞、点踩与关注帖子；关注标签并接收通知；本地黑名单。
- DText 解析；视频支持，可选清晰度、按需加载，以及打开视频时预取相邻视频。
- 多身份登录（各身份数据独立）与账号切换；AMOLED 等应用主题；应用内日志查看器。
- 多语言界面，首次启动引导与设置中可选择语言与画质。
- PIN 锁与生物识别锁，切换器中显示隐私遮罩（默认关闭）。
- 无痕键盘模式；登录前的 18 周岁确认。
- 稳定的游标分页，带页脚与跳页。
- 特殊搜索词筛选（排序、评级、文件类型等），元标签自动补全并按组分类。

## 与上游的关系

- 本分支基于**上游 21.2.0**，维护自己的 `22.x` 发布线。截至 2026-12-27，本分支比上游 `master` 领先约 700 个提交，落后 98 个提交。
- 分支的改动曾以 Pull Request 的形式回馈上游（[#190](https://github.com/clynamic/e1547/pull/190)–[#193](https://github.com/clynamic/e1547/pull/193)），未在上游合并，因此由本分支自己的发布线提供。
- **尚未合入本分支的上游修复**（截至 2026-12-27）：
  - [21.2.1](https://github.com/clynamic/e1547/releases/tag/21.2.1%2B109) —— 旧 e6 API 兼容
  - [21.2.2](https://github.com/clynamic/e1547/releases/tag/21.2.2%2B110) —— 垃圾关注标签导致死循环
  - [21.2.3](https://github.com/clynamic/e1547/releases/tag/21.2.3%2B111) —— iOS 存图、视频播放器崩溃
- 该把问题报到哪里：
  - **本分支的 issue tracker** —— 与分支本身相关的问题：下载管理、翻译层、Android 7 适配与安全批次。
  - **[上游 issue tracker](https://github.com/clynamic/e1547/issues)** —— 官方版本同样能复现的缺陷，以及应当归属上游的功能。
  - **[Discord](https://discord.gg/MRwKGqfmUz)** —— 使用问题、账号帮助与一般讨论。
- 提交 issue 前请先阅读 **[#30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)**，其中说明了提交规则与上述分流方式。

## 桌面端还缺什么

桌面版与移动端出自同一份代码，但属于较年轻的平台。已知差距按影响排序：

- **桌面端无法解决 Cloudflare 质询** —— Cookie WebView 仅移动端可用，桌面用户只能重试等待。
- **Windows/Linux 无截屏保护** —— 安全显示设置会自动隐藏（Windows 有原生等价物，尚未接入）。
- **桌面端无后台同步与通知** —— 关注更新仅在前台刷新。
- **更新器打开发布页**（按平台过滤），而不是就地下载。

其余功能 —— 浏览、视频、自适应宽窗口布局、数据库导入导出、完整界面 —— 与移动端一致。

## 本地化

界面提供 **13 种语言**，首次启动的欢迎界面或设置中均可选择。日语与俄语已经过母语审校；韩语、意大利语、波兰语和越南语为机器翻译，尚未经母语审校。

应用内置两份离线标签词典 —— 3,999 条简体中文说明（繁体版本由简体生成）与 373 条日文说明 —— 因为站点的标签 wiki 只有英文。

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

APK、IPA、Windows 与 Linux 安装包发布在 [releases 页面](https://github.com/purrfecto114-lgtm/e1547_plus/releases)。

- **正式版**标记为 “latest”。截至 2026-12-27，最新正式版为 **22.13.3**。
- **`rc` 预发布版**跟踪开发进展，可在同一周期内覆盖安装此前的 rc 构建。22.14.0 周期目前处于预发布阶段，最新的是 **22.14.0-rc.4**。
- 应用内更新器检查的是**本仓库**的新版本。

更新可用 [obtainium](https://github.com/ImranR98/Obtainium) 管理，应用源填 <https://github.com/purrfecto114-lgtm/e1547_plus/releases/>。

**不在 F-Droid 上架：** F-Droid 已在 NSFW 清理中下架本应用（上游 [issue #182](https://github.com/clynamic/e1547/issues/182)），因此无论上游还是本分支，都没有 F-Droid 包可安装或更新。请从 [releases 页面](https://github.com/purrfecto114-lgtm/e1547_plus/releases) 获取安装包。

### 证书指纹

如需验证下载的 APK 是否为本仓库所发布，可以核对签名证书指纹：

- **SHA1：** `29:85:3D:AC:C5:EC:58:A2:7F:2B:AC:8D:C0:E7:5A:A6:67:7C:91:73`
- **SHA256：** `10:71:32:BE:71:8B:99:BC:04:1B:0C:56:85:49:BB:89:26:3B:87:92:4F:67:97:FE:07:0E:F4:E0:90:E5:9F:B9`

可使用 [AppVerifier](https://github.com/soupslurpr/AppVerifier) 之类的工具。

## 安装

### 在 Android 上安装

需要 **Android 7.0（API 24）** 或更高版本。

1. 下载[最新 APK](https://github.com/purrfecto114-lgtm/e1547_plus/releases)。
2. 在 Android 设备上用文件管理器打开。
3. 点击安装。

#### 应该下载哪个 APK？

| 你的设备 | 文件 |
| --- | --- |
| 支持 64 位（2016 年以后的几乎所有机型） | `e1547-arm64.apk` |
| 仅支持 32 位 | `e1547-armv7.apk` |
| 都不行 | `e1547-universal.apk` |

只要设备支持，请优先选择 arm64 版本：32 位进程的内存上限小得多，在老旧低内存设备上应用更容易被系统杀掉。

### 在 iOS 上安装

应用未上架 App Store —— 按照 [Sideloadly](https://sideloadly.io/) 的说明操作，或越狱后直接安装 [releases 页面](https://github.com/purrfecto114-lgtm/e1547_plus/releases) 上的 `e1547.ipa`。

### 升级

本分支内的更新可直接覆盖安装旧的分支版本。从官方版本或其他签名不同的构建升级时，Android 会拒绝覆盖安装（应用包名相同，均为 `net.e1547`）：先在旧应用的设置中导出数据库，卸载旧应用，安装本构建后再导入数据库。

## 从源码编译

1. 安装 [Flutter](https://flutter.dev/docs/get-started/install) **3.47.4 或更新版本**（stable）。该版本取自 `pubspec.yaml` 中 `environment.flutter` 的下界，CI 会原样 pin 这个值以保证可复现构建。
2. 克隆本仓库。
3. `flutter pub get --enforce-lockfile`
4. `flutter build apk` 或 `flutter build ipa`

构建桌面安装包还需要 `fastlane` 以及 `.github/workflows/deployment.yml` 中列出的各平台额外要求 —— Windows 上的 InnoSetup、Linux 上的 GTK 与 mpv 开发库。

推送前请运行 [AGENTS.md](AGENTS.md) 中列出的检查：

```bash
python3 tool/check_translations.py
flutter gen-l10n && git diff --exit-code lib/l10n
python3 tool/check_release_metadata.py
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

CI（`.github/workflows/validation.yml`）在每次 push 与 pull request 上运行同样的检查，外加对锁定版本的 Ruby 与 Pub 依赖做 OSV 扫描。

## 参与贡献

- **提交 issue 前请先阅读 [#30](https://github.com/purrfecto114-lgtm/e1547_plus/issues/30)**，其中说明了本仓库的范围、提交规则，以及某个问题该报给哪个 tracker。
- 请使用 issue 模板：Bug 报告、功能建议、性能/网络、翻译报告。仓库已禁用空白 issue。
- 修改界面文案需要同时更新所有 `lib/l10n/app_*.arb` 并重新生成本地化文件 —— 生成结果已提交进仓库，CI 会在检出内容过期时失败。
- 提升 `pubspec.yaml` 版本号时，请同步维护 `CHANGELOG.md` 与 `fastlane/metadata/android/en-US/changelogs/<build>.txt`；发布流水线会读取这三处，不一致时会直接失败。
- 发版流程写在 [docs/RELEASE.md](docs/RELEASE.md)。

## 致谢与许可

基于 [clragon](https://github.com/clragon) 与 [clynamic](https://github.com/clynamic) 的 [e1547](https://github.com/clynamic/e1547)，最早由 [Perlatus](https://github.com/perlatus) 编写、[Miyoyo](https://github.com/miyoyo) 进行性能优化、aza0 深度测试 —— 完整致谢见上游 credits。中文离线标签说明融合了 [e621 标签汉化&中文搜索](https://sleazyfork.org/en/scripts/554343) 用户脚本（jcjyids，GPL-3.0-or-later）的社区词典。

功能方向与问题报告来自本仓库的 issue —— 感谢 [icemaner](https://github.com/icemaner) 的持续反馈，以及 [kirinouwu](https://github.com/kirinouwu) 的 iOS 14 建议。

本分支为 Android 7 与低内存稳定性而维护。

本软件以开源形式提供，不附带任何形式的保证 —— 详见[GNU 通用公共许可证](LICENSE)。
