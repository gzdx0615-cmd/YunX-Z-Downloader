<div align="center">
<img src="desktop/src/main/resources/icon.png" width="100" alt="云析 YunX-Z" />

# 云析 YunX-Z · 多平台解析下载工具

<p>
<img alt="license" src="https://img.shields.io/badge/license-AGPL--3.0-2E7D4F"> <img alt="macOS" src="https://img.shields.io/badge/macOS-12.0%2B-000000"> <img alt="iOS" src="https://img.shields.io/badge/iOS%20%2FiPadOS-17.0%2B-3B54C8"> <img alt="platforms" src="https://img.shields.io/badge/platforms-68-6C4BC4">
</p>

macOS 与 iOS / iPadOS 双端：网盘、视频作品、GitHub、磁力 / BT / ed2k 解析下载。

</div>

YunX-Z 是一款持续完善的 macOS 下载工具，由 [gzdx0615-cmd](https://github.com/gzdx0615-cmd) 维护，专注多平台解析、媒体下载和 Mac 原生体验。

本项目以补齐既有 macOS 版本的桌面功能为起点，对照 Windows 桌面版的功能体系完成代码整合与平台适配，并新增 X（Twitter）公开帖子解析、浏览器下载入口及双架构构建交付。

## 本项目的工作

- **功能补齐与整合**：将视频解析与媒体下载、多账号管理、浏览器助手、GitHub 镜像、P2P 和下载器增强流程整合到 macOS 版本。
- **macOS 适配**：处理 Apple Silicon / Intel 原生依赖、FFmpeg 私有安装、JavaFX 预览、系统代理、Keychain 及旧凭证兼容，衔接 Finder、Dock、通知和下载保活。
- **解析与音频扩展**：新增 X 公开帖子的视频、动图和图片解析、清晰度选择及浏览器快捷下载入口；支持抖音视频解析后仅保存 MP3 音频。
- **测试与交付**：补充数据库迁移、下载器、本地桥接与解析测试，建立两种 Mac 架构的测试、打包、启动检查与 Release 校验流程。

上述工作包含对成熟功能的移植整合，也包含本项目新增实现；具体范围见 [适配说明](docs/MACOS-PARITY.md)。项目沿用 YunX 开源体系，作者与来源见 [项目沿革与致谢](docs/ACKNOWLEDGEMENTS.md)。

## 功能

更新摘要见 [更新记录](CHANGELOG.md)。

- 网盘：夸克、UC、迅雷、百度、139、123、115、光鸭、蓝奏云、蓝奏云优享版。各平台受接口、登录和分享限制影响；识别链接不等于所有类型都能下载。
- 视频及作品解析：B站、抖音、快手、微博、小红书、AcFun、Pixiv、X（Twitter）。支持清晰度选择、图集、HLS、DASH 合轨、Live Photo 等上游流程；部分平台需要登录。
- Mac 默认内嵌 JavaFX 预览，支持播放、暂停、拖动、倍速、静音、全屏；HLS 使用上游的本地预览会话。FFmpeg 原生 ARM64 / Intel 引擎可在线安装到应用私有目录，用于合轨及 MP4 转封装。
- FFplay 可作为独立窗口预览（需另行安装，如 `brew install ffmpeg`），使用播放窗口自己的键盘控制。Mac 不使用 Win32 嵌窗与按键转发。
- Chrome / Edge 浏览器助手：资源嗅探、浏览器下载接管、右键下载、视频页快捷下载。扩展位于 [`browser-extension/`](browser-extension/README.md)。先启动客户端，再加载未打包扩展。
- 多账号：每个平台多个账号、主账号、备注、逐个删除；旧单账号表自动补列迁移。加密认证备份包含网盘和视频平台账号。
- GitHub：浏览仓库、账号和 Releases，README 渲染；镜像并发测速、自动选择、固定或自定义前缀。
- P2P：磁力 / ed2k、本地 `.torrent`、Tracker 列表、DHT 开关、连接信息；需要安装并启用 Gopeed 内核。
- 内置下载器：分片并发、断点续传、限速、校验、慢连接抢占；实验性单线程 / 多线程直写。
- Mac 集成：Finder 定位、原生文件选择、菜单栏托盘、下载期间防休眠、Dock 进度、完成通知、窗口位置选择与恢复。
- 安全存储：普通档使用机器指纹派生密钥，保留旧 Mac 密钥格式读取；较为严格档使用 macOS Keychain。整体数据库 SQLCipher 加密仍与上游一样未实现。

完整功能与平台差异见 [功能清单](docs/FEATURES.md) 和 [本次移植与验证说明](docs/MACOS-PARITY.md)。

## 抖音 MP3 音频下载

解析抖音视频后，点击下载可选择“保存视频”或“仅保存音频（MP3）”。MP3 保存视频中的完整音轨，包含人声与背景声，不进行人声分离。请先在引擎管理中安装 FFmpeg；缺少引擎时会明确提示，失败时不会把原视频伪装成 MP3。图集及 Live Photo 继续使用原下载流程。

## X（Twitter）解析

支持 `x.com` / `twitter.com` 的公开帖子链接、`/i/status/`、`/i/web/status/`、`/i/videos/` 及 `t.co` 短链。视频可选清晰度，动图按 MP4 保存，图片取原图，多媒体帖可批量下载。浏览器助手已加入 X 帖子快捷下载卡片。

使用 X 自己的公开 syndication 接口，不使用第三方解析站，也不向媒体 CDN 转发账号 Cookie。部分帖子在公开接口中不可见；私密、登录受限、直播和外部站点视频暂不支持。接口变化或限流可能影响可用性。

## iOS / iPadOS 端

除 macOS 客户端外，本仓库还包含一套独立的 iOS / iPadOS 端，位于 [`ios/`](ios/README.md)。

<img src="ios/docs/images/hero.png" alt="云析 YunX-Z · iOS / iPadOS" width="100%">

粘贴一个链接，剩下的交给云析：**解析直链、真实下载、存入相册与「文件」、随时打开**。

这套 iOS 端是拿来练手的：用真实项目测试 skill、给自己换一套喜欢的界面（SwiftUI，按 Apple Human Interface Guidelines 制作），并加入自己会用到的**保存为音频（真 MP3）**功能。解析与下载内核来自开源项目 Cloudn（AGPL-3.0，作者 mengangs），并非本项目从零自研。

### 相对于原作者（Cloudn）改了什么

解析与下载内核沿用 [Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs），作为本地 SPM 包 `CloudnKit` 引入；**下面这些是本项目在内核之上做的改动**，不是原作者的作品：

| 层面 | 变更 | 具体内容 |
| --- | --- | --- |
| 界面架构 | **整体重做（2.1 再升级）** | 用 SwiftUI 按 Apple HIG 从零重排全部页面：底部为**悬浮磨砂胶囊四标签**（解析 / 下载 / 我的 / 工具），选中态浅靛蓝胶囊 + 图标 + 文字 + 角标；新增独立工具页九宫格。解析结果用 **sheet**（带拖拽指示器），输入框与结果保持同一上下文 |
| 设计语言 | 新增「传输控制台」 | 签名元素 `StatusRail` 状态轨 + `MetricBlock` 指标块 + `PageHeading` 页眉。解析页改为「控制台首屏」（进行中 / 已完成 / 收藏三指标 + 编号三步开始 + 收藏两列网格 + 支持平台默认收起 + 最近记录状态轨）；下载页改为「传输概览」四指标 + 迷你趋势图 + 任务卡状态轨；账户页加页眉与网盘 / 视频平台行状态轨。卡片、列表行、间距、信息密度、留白节奏、功能入口与组织顺序全部重排 |
| 视觉系统 | **重新配色与排版** | 系统语义色 + 靛蓝强调色（浅 `#2C5FCC` / 深 `#9CC0FF`），五种主题色与自定义色；修正次级 / 三级文字的自定义动态色对比度（浅 6.77:1 / 5.35:1，深 8.56:1 / 6.37:1）；SF Pro 语义字号 + 等宽数字，移除内置衬线字体；40 个界面图标全部映射 SF Symbols；8pt 网格、圆角刻度、真弹簧入场动效 |
| 无障碍 | 补齐 HIG 要求 | **所有页面无顶部大字**，改用紧凑页眉，把首屏让给可交互内容；深色模式三态（默认跟随系统）、Dynamic Type 全档位、44pt 最小点击区、图标按钮 `accessibilityLabel`、状态用「文字 + 图标」双通道、`reduceMotion` 自动降级、iPad `readableWidth(720)` |
| 新增功能 | **LAME 真 MP3** | 每个能解析出媒体的结果都可「仅保存音频」：`AVAssetExportSession` 抽完整音轨（含人声与背景声，不做人声分离）→ **LAME 真实编码为 MP3**，可选 128 / 192 / 320 kbps。iOS 内置编码器只提供 AAC，因此不是改后缀 |
| 新增功能 | X / Twitter 优先链路 | `YunXXParser` 让 X 公开帖子优先走云析原有的 syndication 接口，失败自动回落 CloudnKit；不向媒体 CDN 转发账号 Cookie |
| 新增功能 | 文件与相册闭环 | 真实落盘 `Documents/Downloads`；`UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` 让「文件」App 可见；`QLPreviewController` App 内预览 / 播放、`ShareLink` 导出；`PHPhotoLibrary` 仅「添加」权限写入相册，失败写明原因并可手动补存 |
| 新增功能 | 记录与清理策略 | 解析记录、下载记录、收藏（`history.json` / `bookmarks.json`，上限 30 条）单条删 / 全清；删除任务时明确询问「保留文件 / 连文件一起删」，不会悄悄删文件 |
| 新增功能 | 系统级扩展 | 分享扩展 `YunXZShare`（其它 App 分享链接 → `yunxz://resolve`）、Live Activity / 灵动岛小组件 `YunXZWidget`、首启须知与更新提示、`URLSession` background session 后台续传、完成通知汇总 |
| 工程与标识 | 本地化改造 | Bundle ID `com.yunxz.ios`、**自有 Y 形品牌标识**（Logo 与 AppIcon 不再使用与原作字节级相同的图片）、简体中文界面、3 个 target；SwiftUI + Observation，**无第三方界面依赖** |
| 打包与发版 | 新增 | GitHub Actions 在 macOS runner 编译未签名 IPA、生成 `altstore.json` 侧载源、标签版本护栏；新增 `scripts/validate-ipa.sh` 校验 `Info.plist` 必备字段，**修复了自签报 `MissingBundleExecutable` 的坏包** |

**保留自 Cloudn、未改动的部分**：59 个平台专用适配器与隐藏 `WKWebView` / JS 嗅探、35 个网盘 / 上传源；HLS / m3u8 的 master playlist、分片并发、AES-128 解密与 TS / fMP4 重封装；`DownloadEngine` 的分片传输、断点续传与任务持久化；网盘浏览 / 转存 / 上传、Keychain 登录态；GitHub、Torrent（磁力 / BT：DHT、tracker、`ut_metadata`、分片 SHA1）与 HTTP / JSON 基础能力；多画质、合集与批量解析。

### 支持什么功能（2.1.0 / build 5）

| 类别 | 能力 |
| --- | --- |
| 链接解析 | 从整段分享文案抽 URL（长域名优先匹配）；媒体直链跟随重定向直接用；网页媒体嗅探 `og:video` / `twitter:player:stream` / `<video>` / `<source>` / 内嵌 JSON；68 个平台目录（47 视频图集 + 18 网盘 + 3 工具）；X 公开帖子走云析原接口；需要 JS 挑战的平台由隐藏 WebView 处理；必要时提供「网页嗅探」兜底 |
| 真实下载 | `URLSessionDownloadTask` 传输并落盘，进度来自真实字节数；暂停 / 续传（`cancel(byProducingResumeData:)`，拿不到续传数据则重下）；**默认并发 3，可在设置里调 1–5**，其余排队；附带 `User-Agent` / `Referer` 绕过防盗链；HLS 分片并发下载后合并；磁力 / BT 走内核 Torrent 模块；后台 session 续传普通文件 |
| 保存与打开 | 文件名取服务端建议名并清洗非法字符、截断、重名加序号；「文件」App › 我的 iPhone › 云析 可见；App 内「已下载文件」用 QuickLook 预览 / 播放，右滑导出到 iCloud 或其它 App；视频 / 图片按设置写入相册（仅「添加」权限） |
| 音频 | 「仅保存音频」→ 抽完整音轨 → LAME 编码为**真 MP3**（128 / 192 / 320 kbps），不进相册，留在「文件」 |
| 记录与清理 | 解析记录单条删 / 全清；下载记录左滑删、清空已完成 / 全部；收藏两列网格；删除时「保留文件 / 连文件一起删」二选一 |
| 界面与系统 | **悬浮磨砂胶囊四标签导航**（解析 / 下载 / 我的 / 工具）、工具页九宫格、**全页面无顶部大字**、sheet 结果页、浅色 / 深色 / 跟随系统三态、五种强调色、Dynamic Type、SF Symbols、状态轨与指标块、iPad 通用（`UIDeviceFamily = 1,2`）、iOS 17.0+ |
| 扩展 | 分享扩展接收外部链接、Live Activity / 灵动岛显示下载进度、首启须知、更新提示、通知汇总 |

| 项 | 值 |
| --- | --- |
| 版本 | **2.1.0（build 5）** |
| 内核来源 | [Cloudn](https://github.com/mengangs/Cloudn) · AGPL-3.0 · 作者 mengangs |
| 系统要求 | iOS / iPadOS **17.0+**，同一个 IPA 同时适配 iPhone 与 iPad |
| 界面框架 | SwiftUI + Observation，无第三方依赖 |
| 平台覆盖 | 47 视频 / 图集 + 18 网盘 + 3 工具，共 **68** 个平台目录 |
| 工程结构 | 3 个 target：`YunXZ` / `YunXZShare` / `YunXZWidget` |
| 包信息 | `com.yunxz.ios` · arm64 · 约 10.3 MB（10,346,638 字节）· 未签名 IPA |
| 分发方式 | 自签侧载（AltStore / SideStore / Sideloadly / TrollStore） |

### 边界（重要）

能解析的是直链、网页中暴露的媒体（`og:video` / `<video>` / `<source>`）、GitHub raw 与常见 CDN。**抖音 / 小红书 / B 站等分享页、多数网盘分享链接需要登录态或签名，不做破解**——这类链接会明确给出失败原因，而不是假装成功。凡是它说下载成功的，磁盘上一定有那个文件。

### 安装

**AltStore / SideStore 软件源**（推荐，可跟随更新）：

```
https://raw.githubusercontent.com/gzdx0615-cmd/YunX-Z-Downloader/main/ios/altstore.json
```

**直接装 IPA**：从 [iOS 最新版 Release（ios-v2.1.0）](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/ios-v2.1.0) 下载 `YunX-Z-iOS-ios-v2.1.0.ipa`，用 Sideloadly 填入自己的 Apple ID 重签安装（免费账号签名 7 天有效）。

> iOS 包标记为 `Pre-release`，不会出现在 Release 列表的「Latest」位置；侧载源因此走仓库固定路径，而非 `releases/latest`（后者会跳过 prerelease 并返回 404）。
>
> 早前 `ios-v2.0.0` 的包因 `Info.plist` 缺 `CFBundleExecutable`，自签会报 `Can't Get BundleID, BundleVersion, or BundleExecute in Info.plist!` / `MissingBundleExecutable`。该版本已移除，请用 **v2.1.0**；发版流水线现在会运行 `scripts/validate-ipa.sh`，字段缺失即失败，不会再放出这种包。

### 文档

| 文档 | 内容 |
| --- | --- |
| [`ios/README.md`](ios/README.md) | iOS 端完整说明：相对 Cloudn 的变更、能力矩阵、解析链路、存储位置、68 平台清单、HIG 设计 token、构建与发版 |
| [`ios/docs/HIG_REVIEW_2.0.md`](ios/docs/HIG_REVIEW_2.0.md) | Apple HIG 审查报告，含逐条改进与平台规范取舍 |

### 发版

IPA 由 [iOS 打包工作流](.github/workflows/ios.yml)在 GitHub 的 macOS runner 上编译，标签用 `ios-v*` 前缀，与 macOS 的 `v*` 版本线互不影响；标签必须严格等于 `ios-v` + `MARKETING_VERSION`，否则第一步即报错退出。

```bash
git tag ios-v2.1.0 && git push origin ios-v2.1.0
```

产物：`YunX-Z-iOS-ios-v2.1.0.ipa` + `SHA256SUMS.txt` + `altstore.json`（同步到 `main:ios/altstore.json` 供 AltStore 长期引用）。

## 构建

要求 macOS 12+、对应架构的 JDK 17。Apple Silicon 和 Intel 安装包须在相应架构上分别构建。

```bash
./gradlew :desktop:test
./gradlew :desktop:run
./gradlew :desktop:packageDmg
```

产物位于 `desktop/build/compose/binaries/main/dmg/`。当前 Release 提供两种架构的 DMG 与 PKG；后续构建以实际发布资产为准。
首次运行 Wrapper 会下载 Gradle 8.13。未签名 / 未公证的应用需要通过 macOS 的正常安全设置允许打开。

仓库附带 [macOS 双架构 CI](.github/workflows/macos.yml)：运行测试后生成 DMG / PKG，并上传构建产物。已完成构建与验证的记录见 [验证说明](docs/VALIDATION.md)。

## 安装包下载

macOS 桌面版安装包请到 [Releases 页](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases) 下载：M 系列 Mac 选择 `arm64.dmg`，Intel Mac 选择 `x86_64.dmg`（`v1.3.6-beta1` 为历史测试版，其标签与发布记录在仓库历史整理时已移除，故不再直链到具体 tag）。

iOS / iPadOS 端为未签名 IPA：从 [iOS 最新版 Release（ios-v2.1.0）](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/ios-v2.1.0) 下载 `YunX-Z-iOS-ios-v2.1.0.ipa`，用 AltStore / SideStore / Sideloadly 安装到 iOS 17+ 设备；或在 AltStore 中添加侧载源 `https://raw.githubusercontent.com/gzdx0615-cmd/YunX-Z-Downloader/main/ios/altstore.json`。同一个包同时适配 iPhone 与 iPad，校验值见 Release 内的 `SHA256SUMS.txt`。

2026-11-30 的两种 Mac 架构构建均完成原生测试、从 DMG 安装和启动检查。系统读取的图标在 128 像素画布上为 102 像素，对照 Finder 的 104 像素，比例检查通过。截图、图标报告与 SHA-256 随 Release 提供；X 公开视频解析及视频数据读取另经线上测试。

## 验证范围

Linux 可验证 Kotlin/JVM 编译、数据库迁移、下载器与本地桥接测试。
Mac 启动界面和钥匙串兼容测试已经 CI 验证；JCEF 登录、JavaFX 解码、Dock/菜单栏实际交互、Gopeed 下载及用户机器上的安装仍需逐项实测。
各平台线上解析与实际下载需要可用链接，部分需要本人登录账号；本次没有使用用户的账号。

iOS / iPadOS 端在云端 macOS runner 上编译通过（`BUILD SUCCEEDED`），产物为 arm64 未签名 IPA，`UIDeviceFamily = [1,2]` 同时含 iPhone 与 iPad。当前 `ios-v2.1.0`（build 5）已用 `scripts/validate-ipa.sh` 校验：主 App、Share / Widget 扩展的 `CFBundleIdentifier` / `CFBundleExecutable` / `CFBundleVersion` 齐全，可执行文件存在，SHA256 与云端构建记录完全一致（`9a3946cd…fa2917`）。2.1 是 Apple HIG 二次全 UI 重做版：**悬浮磨砂胶囊四标签**（解析 / 下载 / 我的 / 工具）、工具页九宫格、**全页面无顶部大字**、自有 Y 形 Logo / AppIcon、关于 / 许可 / 隐私重构为云析品牌页（隐私政策 App 内原生）。解析内核沿用 CloudnKit，具备真实解析、下载、HLS 合并、网盘与 LAME 真 MP3 能力。由于本地无 Xcode / iOS SDK，真机行为（分享扩展跳转、灵动岛、各平台实际解析结果、深色模式与 Dynamic Type 实机观感）仍需装机验证。

## 开源协议

永久免费开源，保留 [GNU AGPL-3.0](LICENSE)。FFmpeg 私有安装器使用 `eugeneware/ffmpeg-static` 的固定版本 `b6.1.1`，校验固定 SHA-256，并保存相应架构的许可证。
