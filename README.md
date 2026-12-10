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

这套 iOS 端是拿来**练手**的：用真实项目测试 skill、给自己换一套喜欢的界面（SwiftUI，按 [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) 制作），并加入自己会用到的**保存为音频（真 MP3）**功能。解析与下载内核来自开源项目 [**Cloudn**](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs），并非本项目从零自研。

| 项 | 值 |
| --- | --- |
| 版本 | **2.0.1 (build 3)** |
| 内核来源 | [Cloudn](https://github.com/mengangs/Cloudn) · AGPL-3.0 · 作者 mengangs |
| 系统要求 | iOS / iPadOS **17.0+**，同一个 IPA 同时适配 iPhone 与 iPad |
| 界面框架 | SwiftUI + Observation，无第三方依赖 |
| 平台覆盖 | 47 视频 + 18 网盘 + 3 工具，共 **68** 个平台 |
| 包信息 | `com.yunxz.ios` · arm64 · `UIDeviceFamily = 1,2` · 未签名 IPA |
| 分发方式 | 自签侧载（AltStore / SideStore / Sideloadly / TrollStore） |

### 能做什么

基于 Cloudn 的解析内核，界面按 Apple HIG 用 SwiftUI 重做，并加入自用音频功能：

- **完整解析内核**：内置 CloudnKit，59 个平台专用适配器 + 隐藏 WebView/JS 嗅探；X/Twitter 优先走云析原有 syndication 接口，失败自动回落。
- **HLS / m3u8**：master playlist、分片并发下载、AES-128 解密、TS 重封装 MP4。
- **网盘与登录态**：网盘浏览/转存/上传，Keychain 保存 Cookie 与账号。
- **批量 / 多画质 / 合集 / Live Activity**。
- **真实下载**：`URLSession` 传输，落盘 `Documents/Downloads`；暂停可续传，并发 2。
- **真实存相册**：视频/图片下载完成后经 `PHPhotoLibrary`（仅「添加」权限）写入；失败会写明原因，可手动补存。
- **「文件」App 可见**：`UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace`，文件在「我的 iPhone › 云析」下。
- **App 内能打开**：「已下载文件」页把磁盘上的每个文件列出来，`QLPreviewController` 预览/播放，右滑导出，左滑删除。
- **记录能删干净**：解析记录单条删/全清；下载记录左滑删、清空已完成/全部，删除时会问「保留文件还是连文件一起删」。
- **真正的 MP3**：每个视频平台都可「仅保存音频」，先抽完整音轨再用 **LAME** 真实编码为 MP3（可选码率），不是改后缀。

### 边界（重要）

能解析的是直链、网页中暴露的媒体（`og:video` / `<video>` / `<source>`）、GitHub raw 与常见 CDN。**抖音 / 小红书 / B 站等分享页、多数网盘分享链接需要登录态或签名，不做破解**——这类链接会明确给出失败原因，而不是假装成功。

### 安装

**AltStore / SideStore 软件源**（推荐，可跟随更新）：

```
https://raw.githubusercontent.com/gzdx0615-cmd/YunX-Z-Downloader/main/ios/altstore.json
```

**直接装 IPA**：从 [iOS 最新版 Release（ios-v2.0.1）](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/ios-v2.0.1) 下载 `YunX-Z-iOS-ios-v2.0.1.ipa`，用 Sideloadly 填入自己的 Apple ID 重签安装（免费账号签名 7 天有效）。

> iOS 包标记为 `Pre-release`，不会出现在 Release 列表的「Latest」位置；侧载源因此走仓库固定路径，而非 `releases/latest`（后者会跳过 prerelease 并返回 404）。

### 文档

| 文档 | 内容 |
| --- | --- |
| [`ios/README.md`](ios/README.md) | iOS 端完整说明：能力矩阵、解析链路、存储位置、平台清单、设计 token、构建与发版 |
| [`ios/docs/HIG_REVIEW_2.0.md`](ios/docs/HIG_REVIEW_2.0.md) | Apple HIG 审查报告，含逐条改进与平台规范取舍 |

### 发版

IPA 由 [iOS 打包工作流](.github/workflows/ios.yml)在 GitHub 的 macOS runner 上编译，标签用 `ios-v*` 前缀，与 macOS 的 `v*` 版本线互不影响；标签必须严格等于 `ios-v` + `MARKETING_VERSION`，否则第一步即报错退出。

```bash
git tag ios-v2.0.1 && git push origin ios-v2.0.1
```

产物：`YunX-Z-iOS-ios-v2.0.1.ipa` + `SHA256SUMS.txt` + `altstore.json`（同步到 `main:ios/altstore.json` 供 AltStore 长期引用）。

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

[YunX-Z v1.3.6-beta1 测试版](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/v1.3.6-beta1)：M 系列 Mac 选择 `arm64.dmg`，Intel Mac 选择 `x86_64.dmg`。

iOS / iPadOS 端为未签名 IPA：从 [iOS 最新版 Release（ios-v2.0.1）](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/ios-v2.0.1) 下载 `YunX-Z-iOS-ios-v2.0.1.ipa`，用 AltStore / SideStore / Sideloadly 安装到 iOS 17+ 设备；或在 AltStore 中添加侧载源 `https://raw.githubusercontent.com/gzdx0615-cmd/YunX-Z-Downloader/main/ios/altstore.json`。同一个包同时适配 iPhone 与 iPad，校验值见 Release 内的 `SHA256SUMS.txt`。

2026-11-30 的两种 Mac 架构构建均完成原生测试、从 DMG 安装和启动检查。系统读取的图标在 128 像素画布上为 102 像素，对照 Finder 的 104 像素，比例检查通过。截图、图标报告与 SHA-256 随 Release 提供；X 公开视频解析及视频数据读取另经线上测试。

## 验证范围

Linux 可验证 Kotlin/JVM 编译、数据库迁移、下载器与本地桥接测试。
Mac 启动界面和钥匙串兼容测试已经 CI 验证；JCEF 登录、JavaFX 解码、Dock/菜单栏实际交互、Gopeed 下载及用户机器上的安装仍需逐项实测。
各平台线上解析与实际下载需要可用链接，部分需要本人登录账号；本次没有使用用户的账号。

iOS / iPadOS 端在云端 macOS runner 上编译通过（`BUILD SUCCEEDED`），产物为 arm64 未签名 IPA，`UIDeviceFamily` 含 iPhone 与 iPad；2.0 起内置 CloudnKit 解析内核，具备真实解析、下载、HLS 合并、网盘与音频保存能力。由于本地无 Xcode / iOS SDK，真机行为（分享扩展跳转、灵动岛、各平台实际解析结果）仍需装机验证。

## 开源协议

永久免费开源，保留 [GNU AGPL-3.0](LICENSE)。FFmpeg 私有安装器使用 `eugeneware/ffmpeg-static` 的固定版本 `b6.1.1`，校验固定 SHA-256，并保存相应架构的许可证。
