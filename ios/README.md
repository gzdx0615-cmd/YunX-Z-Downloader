<div align="center">

<img src="docs/images/hero.png" alt="云析 YunX-Z · iOS / iPadOS" width="100%">

</div>

# 云析 YunX-Z · iOS / iPadOS

<p>
<img alt="version" src="https://img.shields.io/badge/version-2.1.2%20(8)-3B54C8"> <img alt="platform" src="https://img.shields.io/badge/iOS%20%2F%20iPadOS-17.0%2B-000000"> <img alt="swift" src="https://img.shields.io/badge/SwiftUI-%40Observable-6C4BC4"> <img alt="license" src="https://img.shields.io/badge/license-AGPL--3.0-2E7D4F">
</p>

**粘贴一个链接，剩下的交给云析。**
解析直链、真实下载、存入相册与「文件」，随时能打开、能导出、能删干净。

> 这套 iOS 端是拿来练手的：用真实项目测试 skill、给自己换一套喜欢的界面（SwiftUI，按 Apple Human Interface Guidelines 制作），并加入自己会用到的**保存为音频（真 MP3）**功能。解析与下载内核来自开源项目 Cloudn（AGPL-3.0，作者 mengangs），并非本项目从零自研。

<sub>内核仓库：[mengangs/Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0）。它不是从零自研的产品，而是一次带明确目的的移植与界面改造；相对原作者改了什么、保留了什么，见 [1.1 节](#11-相对原作者cloudn改了什么)。</sub>

---

## 目录

- [1. 这是什么](#1-这是什么)
  - [1.1 相对原作者（Cloudn）改了什么](#11-相对原作者cloudn改了什么)
  - [1.2 保留自 Cloudn 的部分](#12-保留自-cloudn-的部分)
- [2. 能力矩阵](#2-能力矩阵)
- [3. 边界：做不到什么](#3-边界做不到什么)
- [4. 界面结构](#4-界面结构)
- [5. 一条链接的完整旅程](#5-一条链接的完整旅程)
- [6. 文件到底存在哪](#6-文件到底存在哪)
- [7. 相册：什么时候进、为什么不进](#7-相册什么时候进为什么不进)
- [8. 打开、导出与清理](#8-打开导出与清理)
- [9. 平台覆盖（68 个）](#9-平台覆盖68-个)
- [10. 设计：HIG 落地细节](#10-设计hig-落地细节)
- [11. 架构](#11-架构)
- [12. 数据与持久化](#12-数据与持久化)
- [13. 安装](#13-安装)
- [14. 从源码构建](#14-从源码构建)
- [15. 发版流程](#15-发版流程)
- [16. 常见问题](#16-常见问题)
- [17. 已知限制与后续计划](#17-已知限制与后续计划)
- [18. 版本与历史说明](#18-版本与历史说明)
- [19. 许可](#19-许可)

---

## 1. 这是什么

先讲**为什么会有这个项目**：主要是练手——拿一个真实的完整项目来测试 skill，顺便给自己换一套喜欢的界面。解析下载这种事有现成的成熟实现，没必要从零造轮子，所以我选了 [**Cloudn**](https://github.com/mengangs/Cloudn) 作为基底，把它的内核接进来，界面按 Apple Human Interface Guidelines 用 SwiftUI 重做，再加一个我自己真正会用到的功能：**把解析结果保存成音频（真 MP3）**。

因此这份代码里，解析与下载能力属于 Cloudn（AGPL-3.0，作者 mengangs），界面与音频功能是本项目的改造。App 的「我的 › 开源许可」里也做了同样的署名。

它做的事很具体：**把一条链接变成本地文件，并且让用户能明确地知道文件在哪、能打开、能删掉。**

界面里的每一个组件都是真实、可交互的 SwiftUI 视图，状态由 `@Observable` 驱动，**没有用静态图片伪造任何界面效果**；本页的配图是封面与结构示意图（导航、流程、存储位置、分层架构），不是真机截图。

| 项 | 值 |
| --- | --- |
| 版本 | `2.1.2`（build `8`） |
| Bundle ID | `com.yunxz.ios` |
| 系统要求 | iOS / iPadOS 17.0+ |
| 设备 | iPhone 与 iPad 通用 |
| 架构 | arm64 |
| 包体积 | 约 9.2 MB（9,183,193 字节 / 8.8 MiB，未签名 IPA；含完整解析内核与 LAME 编码器） |
| 内核来源 | [Cloudn](https://github.com/mengangs/Cloudn) · AGPL-3.0 · 作者 mengangs |
| 签名 | 未签名，需自签侧载 |
| 语言 | 简体中文界面 |

---

## 1.1 相对原作者（Cloudn）改了什么

解析与下载内核来自 [**Cloudn**](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs），以本地 SPM 包 `CloudnKit` 引入。**下面全部是本项目在内核之上做的改动**，不是原作者的作品；App 内「我的 › 开源许可」也做了同样署名。

### A. 界面：按 Apple HIG 真正重做（2.1 → 3.0「传输控制台」）

不是换个配色，而是把布局、卡片、列表行、间距、信息密度、留白节奏、图标、字体、菜单、动效、交互逻辑、功能入口与组织顺序全部重排，**功能完整保留**：

| 维度 | 原状 | 现在 |
| --- | --- | --- |
| 导航 | 4 个标签：解析 / 平台 / 下载 / 我的 | **悬浮磨砂胶囊 4 标签**：解析 / 下载 / 我的 / 工具（选中态浅靛蓝胶囊 + 图标 + 文字 + 角标）。工具页聚合网页嗅探 / 批量 / 网盘 / 音频 / 视频 / 平台目录 / 短链 / 磁力 / 设置；解析页保留支持平台渐进披露 |
| 结果呈现 | 独立结果页 | **sheet**（带拖拽指示器），输入框与结果在同一上下文，返回即可重新粘贴 |
| 解析页 | Hero + 输入框 + 图标墙 + 最近记录 | 「控制台首屏」：`PageHeading` 页眉 + **三指标**（进行中 / 已完成 / 收藏）+ 编号「三步开始」+ 收藏两列网格 + 支持平台可展开 + 最近记录带 `StatusRail` 状态轨；链接输入框停在底部，随键盘上移 |
| 下载页 | 任务列表 | 「传输概览」**四指标**（进行中 / 已完成 / 失败 / 排队）+ 迷你趋势图 + 队列分组 + 每张任务卡左侧 `StatusRail` 状态轨 |
| 账户页 | 分组列表 | 页眉 + 网盘 / 视频平台账户行状态轨 + 容量显示 + 登录状态标识 |
| 签名视觉 | — | 新增 `StatusRail`：一条竖向色轨同时表达「排队 / 进行中 / 完成 / 失败」，配合文字与图标，不只靠颜色 |

其余重排：**全页面去掉顶部大字，改紧凑页眉**（`PageHeading` 用 `title3`）；首次启动须知 `NoticeSheet`、更新提示 `UpdateSheet`、危险操作统一 `confirmationDialog` + 二次确认、Toast 通知汇总、可调整高度 sheet 的拖拽指示器、iPad `readableWidth(720)` 居中留白。

### B. 视觉系统：重新配色 + 重新排版

| 项 | 做法 |
| --- | --- |
| 颜色 | 背景 / 分隔线 / 状态一律用系统语义色（`systemGroupedBackground`、`secondarySystemGroupedBackground`、`separator`、`systemGreen`、`systemRed`），自动适配深浅色与「增强对比」；强调色改为靛蓝（浅 `#2C5FCC` / 深 `#9CC0FF`），设置里仍可切换墨蓝、苔绿等五种主题色与自定义色 |
| 对比度 | 系统 `secondaryLabel` 在分组底色上不足 4.5:1，改用可测量的自定义动态色：`ink2` `#4B5563` / `#C7CBD1`（6.77:1 / 8.56:1）、`ink3` `#5B6473` / `#A8B0BC`（5.35:1 / 6.37:1）；实心底上的前景按 WCAG 算出，不写死 |
| 字体 | 全部 SF Pro 语义字号（`.title3 / .title2 / .body / .callout / .footnote / .caption`），**不用顶部大字**、移除内置衬线字体；数字 `.monospacedDigit()`，进度和体积不跳动 |
| 图标 | 40 个界面图标全部映射到 **SF Symbols**，随动态字号、深浅色与减弱动态效果自动适配；平台品牌图标仍用自绘资源 |
| 间距 / 圆角 | 8pt 网格 `4 / 8 / 12 / 16 / 24 / 32`；卡片 18、瓦片 14、主按钮 14；新增 `Space` / `Radius` / `Motion` 设计令牌 |
| 动效 | 内容入场用真弹簧 `.spring(response:dampingFraction:)`，60ms 递进延迟；`reduceMotion` 打开时全部降级为静态 |
| 无障碍 | 点击区不小于 44pt、图标按钮均有 `accessibilityLabel`、状态「文字 + 图标」双通道、Dynamic Type 全档位、深色模式三态（默认跟随系统） |

### C. 本项目新增的功能（原作没有）

- **LAME 真 MP3**：每个能解析出媒体的结果都可「仅保存音频」——`AVAssetExportSession` 抽完整音轨（含人声与背景声，不做人声分离）→ **LAME 真实编码为 MP3**，可选 128 / 192 / 320 kbps。iOS 内置编码器只提供 AAC，所以这不是改后缀。
- **X / Twitter 优先链路**：`YunXXParser` 让 X 公开帖子先走云析原有的公开 syndication 接口（`cdn.syndication.twimg.com/tweet-result`），不带登录 Cookie；失败自动回落 CloudnKit。
- **文件与相册闭环**：真实落盘 `Documents/Downloads`；`UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` 让「文件」App 可见；`QLPreviewController` 在 App 内预览 / 播放，`ShareLink` 导出；`PHPhotoLibrary` 仅「添加」权限写入相册，失败写明原因、可长按手动补存。
- **记录与清理策略**：解析记录、下载记录、收藏（`history.json` / `bookmarks.json`，上限 30 条）单条删 / 全清；删除任务时明确询问「保留文件 / 连文件一起删」，绝不悄悄删文件。
- **系统级扩展**：分享扩展 `YunXZShare`（其它 App 分享链接 → `yunxz://resolve`）、Live Activity / 灵动岛小组件 `YunXZWidget`、后台 `URLSession` background session 续传、下载完成通知汇总、首启须知与版本更新提示。
- **工程与标识**：Bundle ID `com.yunxz.ios`、**自有 Y 形 Logo / AppIcon**（不再使用与原作字节级相同的图片）、简体中文界面、3 个 target；`HeadlessWebExtractor`（隐藏 `WKWebView` + JS 注入处理挑战页）、`MediaTools`、`MP3Encoder` 等 22 个应用层服务文件。

### D. 打包、发版与自签修复

- GitHub Actions 在 macOS runner 上编译未签名 IPA，生成 `altstore.json` 侧载源，标签严格等于 `ios-v` + `MARKETING_VERSION`；
- 新增 `scripts/validate-ipa.sh`：打包后校验主 App、Share / Widget 扩展与 Framework 的 `CFBundleIdentifier` / `CFBundleExecutable` / `CFBundleVersion` 及可执行文件是否存在，字段缺失即让流水线失败；
- **修复自签安装报错**：早前 `ios-v2.0.0` 的包 `Info.plist` 漏了 `CFBundleExecutable`，zsign 类签名器会报 `Can't Get BundleID, BundleVersion, or BundleExecute in Info.plist!`、安装报 `MissingBundleExecutable`。该坏版本已移除，当前 `ios-v2.1.2` 补齐字段并通过校验。

---

## 1.2 保留自 Cloudn 的部分

以下能力属于 [Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs），本项目原样接入、未重写：

- `Video/`：59 个平台专用适配器 + 通用页面嗅探（媒体直链、`og:video`、`<video>` / `<source>`、内嵌 JSON）；
- `Share/`：35 个网盘 / 上传源、下载凭证与续期；
- `Download/`：`DownloadEngine` 分片传输、断点续传、任务表持久化，HLS / m3u8 的 master playlist、分片并发、AES-128 解密、TS / fMP4 重封装；
- 网盘浏览 / 转存 / 上传、Keychain 登录态；`GitHub/`、`Torrent/`（磁力 / BT：DHT、tracker、`ut_metadata`、分片 SHA1）、`Support/`（HTTP / JSON）；
- 多画质、合集、批量解析，以及 68 个平台的识别目录数据。

> 一句话：**内核是 Cloudn 的，界面、音频、文件闭环与工程改造是本项目的。** 边界见 [第 3 节](#3-边界做不到什么)；支持的能力见 [第 2 节能力矩阵](#2-能力矩阵) 与 [第 9 节平台清单](#9-平台覆盖68-个)。

---

## 2. 能力矩阵

| 能力 | 状态 | 实现要点 |
| --- | --- | --- |
| 链接识别 | ✅ | 从整段分享文案里抽出 URL；长关键词优先匹配（`x.com` 不会被误判成 `twitter.com`） |
| 直链解析 | ✅ | 响应头是媒体类型时直接用最终 URL（跟随重定向） |
| 网页媒体解析 | ✅ | `og:video`、`twitter:player:stream`、`<video src>`、`<source src>`、内嵌 JSON 里的媒体地址 |
| 真实下载 | ✅ | `URLSessionDownloadTask` 传输，落盘 `Documents/Downloads` |
| 暂停 / 续传 | ✅ | `cancel(byProducingResumeData:)`，拿不到续传数据时退化为重下 |
| 并发控制 | ✅ | 默认 3 个同时下载，设置里可调 1–5，其余排队 |
| 进度真实性 | ✅ | 进度来自 `didWriteData` 的真实字节数，不靠定时器假装 |
| 存入相册 | ✅ | 视频/图片下载完成后经 `PHPhotoLibrary`（仅「添加」权限）写入 |
| 「文件」App 可见 | ✅ | `UIFileSharingEnabled` + `LSSupportsOpeningDocumentsInPlace` |
| App 内预览 | ✅ | `QLPreviewController`：视频直接播放，PDF/文本/压缩包可预览 |
| 导出到别处 | ✅ | `ShareLink` → 存到 iCloud 云盘、其它 App |
| 仅保存音频 | ✅ | 先抽完整音轨（M4A/AAC），再用 **LAME** 真实编码为 **MP3**，可选码率 |
| 记录管理 | ✅ | 解析记录单条删/全清；下载记录左滑删、清空已完成/全部 |
| 浅色 / 深色 | ✅ | 跟随系统，也可手动指定；语义色双取值 |
| Dynamic Type | ✅ | 全部文字用语义字号，不写死点数 |
| 减弱动态效果 | ✅ | 读 `reduceMotion` 自动降级动画 |

---

## 3. 边界：做不到什么

这一节比上面那张表重要。**能拿到直链就真下载，拿不到就说明原因，绝不假装成功。**

| 链接类型 | 能解析吗 | 说明 |
| --- | --- | --- |
| 媒体直链 / 常见 CDN | ✅ | 最常见、最稳，匿名 GET 即可 |
| 网页里暴露的媒体（`og:video` / `<video>` / `<source>`） | ✅ | 内核网页嗅探处理 |
| GitHub raw / Release 资源 | ✅ | 直接可下 |
| X / Twitter | ✅ | 优先走云析原有公开 syndication 接口；需要登录的内容用登录态 |
| 抖音 / B 站 / 小红书 / 快手 / 油管等 59 类平台 | ⚠️ | 内核有专用适配器；JS 挑战页用隐藏浏览器处理。平台接口会变，失败会说明原因 |
| 网盘分享（夸克 / 百度 / 阿里 / 115 等 35 类） | ⚠️ | 有适配器与登录态；部分需要你提供 Cookie / 提取码 |
| 需要登录才能看的资源 | ⚠️ | Keychain 保存 Cookie / 账号，登录态下可解析；不破解付费或签名校验 |
| 磁力 / BT | ✅ | 内核 Torrent 模块（种子解析、peer 发现、分片下载） |

失败时界面的表现是：**一条能看懂的失败原因 + 可重试**，而不是「已完成」。平台接口变动或需要登录时会明确提示，不会假装成功。

> 换句话说：这个版本只承诺一件事——**凡是它说下载成功的，磁盘上一定有那个文件**。

---

## 4. 界面结构

<div align="center">
<img src="docs/images/navigation.png" alt="导航结构" width="100%">
</div>

顶层是 `TabView` **四个标签**（解析 / 下载 / 我的 / 工具，均用于导航），原生标签栏隐藏，改为**悬浮磨砂胶囊**导航；选中态是浅靛蓝胶囊 + 图标 + 文字，下载标签带进行中数量角标。每个标签内部一个 `NavigationStack`：

| 标签 | 主要内容 | 次级入口 |
| --- | --- | --- |
| **解析** | 控制台首屏（进行中 / 已完成 / 收藏三指标）、编号「三步开始」、收藏两列网格、支持平台默认收起可展开、最近记录状态轨、底部链接输入框 | 解析记录、从收藏打开、结果 sheet、支持平台图标墙 |
| **下载** | 传输概览四指标（进行中 / 已完成 / 失败 / 排队）+ 迷你趋势图、队列分组、每张任务卡左侧 `StatusRail` 状态轨 | 已下载文件、清空记录、系统预览、导出 |
| **我的** | 页眉、网盘 / 视频平台账户行状态轨、外观三态与强调色、音频码率、存储、关于 | 解析记录、已下载文件、登录、关于云析 / 隐私政策 / 开源许可（均为 App 内原生页） |
| **工具** | 网页嗅探 / 批量解析 / 网盘 / 音频提取 / 视频保存 / 平台目录 / 短链展开 / 磁力种子 / 全部设置九宫格 | 跳解析页粘贴、App 内平台目录、App 内设置 |

**2.1 二次重做**：底部换悬浮磨砂胶囊四标签，新增「工具」页聚合进阶能力；全 App 去掉顶部大字，改紧凑页眉；Logo / AppIcon 换成自有 Y 形标识；关于 / 许可 / 隐私重构为云析品牌页（隐私政策 App 内原生、不再跳外链）。

结果不是新页面，而是 **sheet**（带拖拽指示器）：解析完成后从底部弹出「解析结果」，选好保存方式再确认下载。这样输入框与结果在同一上下文里，返回即可重新粘贴。

---

## 5. 一条链接的完整旅程

<div align="center">
<img src="docs/images/download-flow.png" alt="下载链路" width="100%">
</div>

**① 粘贴链接**
输入框是 `TextEditor`（支持多行，整段分享文案也行）。点「粘贴」读 `UIPasteboard`。识别时按域名反查平台，抽不到 URL 会直接提示「没找到链接，检查一下是否复制完整」。

**② 解析直链**（按优先级回落，任何一步拿到结果就停）

1. **云析原有 X 解析**：X/Twitter 帖子先走自己的公开 syndication 接口（`cdn.syndication.twimg.com/tweet-result`），不带登录 Cookie；
2. **CloudnKit 平台适配器**：内核里的视频/网盘适配器处理对应平台；需要 JS 挑战的（如抖音）由隐藏 WKWebView + JS 注入拿到真实接口；
3. **网页嗅探**：以上都不行时，界面提供「网页嗅探」入口，用内置浏览器从页面里抓媒体；
4. 明确需要登录 / 付费 / 签名校验的内容不做破解，会直接给出失败原因，不假装成功。

解析结果带清晰度、文件名、大小等，由内核 `VideoMedia` / `VideoParseResult` 表达。

**③ 选择保存方式**
解析结果里最多两项：

- **源文件**：`MP4 · 24.6 MB` 这种由真实 `Content-Type` + `Content-Length` 拼出来的描述；
- **仅保存音频**：先下载完整文件，用 `AVAssetExportSession` 抽轨成 M4A，再用 LAME 编码为真正的 **MP3**。

> MP3 是真实编码：iOS 内置编码器只提供 AAC，因此接入 LAME 编码器把音轨真实编码为 MP3，不是改后缀。抽取的是**完整音轨**（含人声与背景声），不做人声分离。

**④ 队列下载**
任务进队列，`DownloadEngine` 用 `URLSessionDownloadTask` 传输，附带 `User-Agent` 与 `Referer`（来源页），绕过部分站点防盗链。**默认 3 个任务同时下载（设置里可调 1–5）**，其余排队。进度来自真实字节数；写盘做了节流（结构性变更立即写，纯进度最多 1.5 秒写一次）。

**⑤ 落盘**
下载完成的临时文件被移到 `Documents/Downloads/`，文件名取自服务端 `suggestedFilename` 或 URL 末段，清洗掉非法字符、截断到 80 字符、重名自动加序号（`名称 2.mp4`）。

**⑥ 可打开**
视频/图片按设置写入相册；同时文件在「文件」App 与 App 内「已下载文件」页都能看到。完成提示会直接说清位置，例如：

```
已保存到「文件」，并存入相册 · 产品演示.mp4
```

---

## 6. 文件到底存在哪

<div align="center">
<img src="docs/images/storage-map.png" alt="文件存在哪" width="100%">
</div>

| 位置 | 谁能看到 | 里面是什么 | 删除记录后 |
| --- | --- | --- | --- |
| `App 沙盒 / Documents/Downloads/` | App 内 + 「文件」App | **唯一副本**，所有下载都在这 | 按你的选择：保留 / 连文件一起删 |
| 「文件」App › 我的 iPhone › 云析 | 用户 + 其它 App | 与上面是同一份，不是拷贝 | 同上 |
| 「照片」App › 最近项目 | 系统相册 | 视频/图片的相册副本 | **不受影响**（删记录不删相册） |

删除时界面一定会问一句：

- **删除记录并删除文件** —— 磁盘副本一起清掉；
- **仅删除记录，保留文件** —— 列表清空，文件还在「文件」App。

不会有「悄悄删了我的文件」这种事。

---

## 7. 相册：什么时候进、为什么不进

| 情况 | 行为 |
| --- | --- |
| 视频 / 图片 + 自动存入开 | 下载完成后自动写入相册，任务上出现「相册」标记 |
| 视频 / 图片 + 自动存入关 | 只落「文件」，任务下方提示「已关闭自动存入相册，可长按任务手动存入」 |
| 相册写入失败（权限被拒等） | 文件仍在「文件」App；任务下方写明失败原因；可长按 → **存入相册** 手动补存 |
| 非媒体文件（zip / pdf / ipa / 文档） | 不进相册；任务下方直接说明「该格式不能进相册」 |
| 仅保存音频 | 音频不进相册（相册不收纯音频），留在「文件」 |

权限只要「仅添加」：`NSPhotoLibraryAddUsageDescription`，不申请读取相册。第一次写入时会弹系统授权框，拒绝后可在 设置 › 云析 › 照片 里改。

---

## 8. 打开、导出与清理

**打开**

- 「下载」页：点任意一行 → 系统预览（视频直接播放，图片可缩放，PDF/文本可读）。
- 「我的 › 已下载文件」：列出磁盘上的每个文件，点开同样预览。
- 预览页右上角有系统分享按钮，可以直接「存储到文件」到 iCloud 云盘或其它位置。

**导出**：在列表里 **右滑** 就是导出（`ShareLink`），不会复制出多余副本。

**清理**

| 操作 | 位置 | 结果 |
| --- | --- | --- |
| 左滑删除单条下载 | 下载页 | 询问「保留文件 / 连文件一起删」 |
| 清空已完成 | 下载页右上角菜单 | 同上，可按范围选保留或删除文件 |
| 清空全部下载记录 | 同上 | 进行中的会取消；同样两档选择 |
| 删除单条解析记录 | 首页「最近解析」行内 ×、记录页左滑 | 只删记录，不影响文件 |
| 清空解析记录 | 记录页右上角、我的 › 解析记录 | 二次确认，注明「已下载的文件不受影响」 |
| 删除单个文件 | 已下载文件页左滑 | 删文件，并把对应任务标成「文件已删除」 |

---

## 9. 平台覆盖（68 个）

目录与桌面端清单对齐：**47 个视频 / 图集平台 + 18 个网盘 + 3 个工具**。目录的作用是「识别链接属于哪个平台、给一个像样的入口与提示」，**不代表每个平台都能被解析**——能不能下，取决于第 3 节那张表。

**视频 / 图集（47）**

| | | | |
| --- | --- | --- | --- |
| 抖音 | 小红书 | 快手 | 微博 |
| AcFun | 哔哩哔哩 | Pixiv | 今日头条 |
| 百度贴吧 | 微信公众号 | 豆瓣 | 酷安 |
| 皮皮虾 | 最右 | 知乎 | X (Twitter) |
| TikTok | Instagram | Threads | 西瓜视频 |
| 好看视频 | 微视 | 全民K歌 | 抖音火山版 |
| 梨视频 | 绿洲 | 美拍 | 皮皮搞笑 |
| 新片场 | 虎牙 | 央视网 | Reddit |
| Pinterest | Tumblr | Imgur | Bluesky |
| Snapchat | Vimeo | Dailymotion | Twitch |
| SoundCloud | Medium | Bangumi | YouTube |
| Facebook | 小黑盒 | 微信视频号 | |

**网盘（18）**：夸克、UC、迅雷、百度、115、123 云盘、139、光鸭、蓝奏云、蓝奏优享、阿里云盘、Google 云端硬盘、OneDrive、PikPak、天翼云盘、Dropbox、城通、WebDAV。

**工具（3）**：GitHub、磁力 / BT、网页嗅探。

<details>
<summary>展开：平台 ID 与图标对照（开发者用）</summary>

| id | 名称 | 类型 | SF Symbol |
| --- | --- | --- | --- |
| douyin | 抖音 | video | `play.rectangle.fill` |
| xiaohongshu | 小红书 | video | `book.closed.fill` |
| kuaishou | 快手 | video | `play.circle.fill` |
| weibo | 微博 | video | `bubble.left.fill` |
| acfun | AcFun | video | `a.circle.fill` |
| bilibili | 哔哩哔哩 | video | `tv.fill` |
| pixiv | Pixiv | video | `photo.fill` |
| toutiao | 今日头条 | video | `newspaper.fill` |
| tieba | 百度贴吧 | video | `text.bubble.fill` |
| weixin | 微信公众号 | video | `message.fill` |
| douban | 豆瓣 | video | `ticket.fill` |
| coolapk | 酷安 | video | `app.fill` |
| pipix | 皮皮虾 | video | `waveform.circle.fill` |
| zuiyou | 最右 | video | `arrow.right.circle.fill` |
| zhihu | 知乎 | video | `questionmark.circle.fill` |
| twitter | X (Twitter) | video | `x.square.fill` |
| tiktok | TikTok | video | `music.note` |
| instagram | Instagram | video | `camera.fill` |
| threads | Threads | video | `at.circle.fill` |
| ixigua | 西瓜视频 | video | `play.square.fill` |
| haokan | 好看视频 | video | `eye.fill` |
| weishi | 微视 | video | `video.fill` |
| kge | 全民K歌 | video | `mic.fill` |
| huoshan | 抖音火山版 | video | `flame.fill` |
| lishipin | 梨视频 | video | `film.fill` |
| lvzhou | 绿洲 | video | `leaf.fill` |
| meipai | 美拍 | video | `sparkles` |
| pipigaoxiao | 皮皮搞笑 | video | `face.smiling.fill` |
| xinpianchang | 新片场 | video | `clapperboard.fill` |
| huya | 虎牙 | video | `gamecontroller.fill` |
| cctv | 央视网 | video | `tv.circle.fill` |
| reddit | Reddit | video | `bubble.right.fill` |
| pinterest | Pinterest | video | `pin.fill` |
| tumblr | Tumblr | video | `t.circle.fill` |
| imgur | Imgur | video | `photo` |
| bluesky | Bluesky | video | `bird.fill` |
| snapchat | Snapchat | video | `camera.aperture` |
| vimeo | Vimeo | video | `v.circle.fill` |
| dailymotion | Dailymotion | video | `play.rectangle.fill` |
| twitch | Twitch | video | `gamecontroller` |
| soundcloud | SoundCloud | video | `waveform` |
| medium | Medium | video | `book.pages.fill` |
| bangumi | Bangumi | video | `tv.circle.fill` |
| youtube | YouTube | video | `play.rectangle.fill` |
| facebook | Facebook | video | `f.circle.fill` |
| xiaoheihe | 小黑盒 | video | `cube.fill` |
| wxchannels | 微信视频号 | video | `video.circle.fill` |
| quark | 夸克网盘 | drive | `cloud.fill` |
| uc | UC 网盘 | drive | `cloud.fill` |
| xunlei | 迅雷网盘 | drive | `bolt.fill` |
| baidu | 百度网盘 | drive | `cloud.fill` |
| pan115 | 115 网盘 | drive | `cloud.fill` |
| pan123 | 123 云盘 | drive | `cloud.fill` |
| c139 | 139 网盘 | drive | `cloud.fill` |
| guangya | 光鸭云盘 | drive | `cloud.fill` |
| lanzou | 蓝奏云 | drive | `cloud.fill` |
| ilanzou | 蓝奏优享 | drive | `cloud.fill` |
| aliyun | 阿里云盘 | drive | `cloud.fill` |
| gdrive | Google 云端硬盘 | drive | `cloud.fill` |
| onedrive | OneDrive | drive | `cloud.fill` |
| pikpak | PikPak | drive | `cloud.fill` |
| cloud189 | 天翼云盘 | drive | `cloud.fill` |
| dropbox | Dropbox | drive | `cloud.fill` |
| ctfile | 城通网盘 | drive | `cloud.fill` |
| webdav | WebDAV | drive | `server.rack` |
| github | GitHub | utility | `link.circle.fill` |
| magnet | 磁力 / BT | utility | `magnet.fill` |
| web | 网页嗅探 | utility | `safari.fill` |

</details>

---

## 10. 设计：HIG 落地细节

这一节写给想看实现的人。设计审查记录在 [`docs/HIG_REVIEW_2.0.md`](docs/HIG_REVIEW_2.0.md)。2.1 起界面重构为**系统语义色 + SF Pro + SF Symbols + 单一可切换强调色**；3.0 在此基础上做了「传输控制台」深度重做——统一的间距/圆角/动效刻度、语义状态色与 `StatusRail` 状态轨、逐屏重排的信息架构与卡片列表，功能与导航结构不变。

**结构与层级**
标签栏只做导航，四个标签用 SF Symbols 填充变体 + 悬浮胶囊；新增内容用 push，临时结果用 sheet，可调整高度的 sheet 带拖拽指示器；危险操作用 `confirmationDialog` / 红色按钮并二次确认。

**排版**
全部使用 SF Pro 与系统文本样式：`.largeTitle / .title2 / .body / .callout / .footnote / .caption`。不再加载内置衬线字体；数字用等宽数字（`.monospacedDigit()`），进度和体积不会跳动。

**颜色**
背景、分隔线和状态优先使用系统语义色（`systemGroupedBackground` / `secondarySystemGroupedBackground` / `separator` / `systemGreen` / `systemRed`），自动适配深浅色与「增强对比」。两级文字因为系统 `secondaryLabel` 在分组底色上不足 4.5:1，改用可测量的自定义动态色：

| token | 浅色 | 深色 | 对比度（浅 / 深） | 用途 |
| --- | --- | --- | --- | --- |
| `paper` | `systemGroupedBackground` | 同左 | — | 页面底 |
| `surface` | `secondarySystemGroupedBackground` | 同左 | — | 卡片 / 分组行 |
| `fillMuted` | `tertiarySystemGroupedBackground` | 同左 | — | 输入框 / 弱填充 |
| `hairline` / `divider` / `track` | `separator` / `opaqueSeparator` / `tertiarySystemFill` | 同左 | — | 分隔线与进度轨 |
| `ink` | `label` | 同左 | — | 正文 |
| `ink2` | `#4B5563` | `#C7CBD1` | 6.77:1 / 8.56:1 | 次级文字 |
| `ink3` | `#5B6473` | `#A8B0BC` | 5.35:1 / 6.37:1 | 三级文字 |
| `clayInk` / `claySoft` | 用户强调色 / 12% 淡底 | 同左 | 默认 5.20:1 / 7.56:1 | 主操作、选中态 |
| `onInk` | `#FFFFFF` | `#10141C` | 5.81:1 / 10.01:1 | 实心底上的前景 |

默认强调色为靛蓝（浅 `#2C5FCC` / 深 `#9CC0FF`），设置页仍可切换墨蓝、苔绿等五种主题色与自定义色。强调色上的文字颜色按 WCAG 对比度算出，不写死。

**图标**
界面图标 40 个全部映射到 SF Symbols，随动态字号、深浅色与减弱动态效果自动适配；平台品牌图标仍用项目自绘资源，保持识别度。

**间距与圆角**
8pt 网格：`4 / 8 / 12 / 16 / 24 / 32`。卡片 18、瓦片 14、主按钮 14；输入框保持系统圆角，控件与内容靠系统材质区分而不是暖色描边。

**动效**
内容入场用真弹簧（`.spring(response:dampingFraction:)`），带 60 ms 递进延迟；`reduceMotion` 打开时全部降级为静态。

**无障碍**
可点区域不小于 44pt（`expandedHitArea()` 扩展）；图标按钮都有 `accessibilityLabel`；状态用「文字 + 图标」双通道表达，不只靠颜色；iOS 的 Dynamic Type 全档位跟随。

**深浅色**
默认**跟随系统**（HIG dark-mode.md 不建议 App 内独立开关），但仍提供「跟随系统 / 浅色 / 深色」三态，满足手动指定需求。

---

## 11. 架构

<div align="center">
<img src="docs/images/architecture.png" alt="分层架构" width="100%">
</div>

视图不直接做 IO：网络、磁盘、系统能力都在服务层与内核里，视图只调用 `AppModel` 的方法并把失败原因显示出来。设计审查见 [`docs/HIG_REVIEW_2.0.md`](docs/HIG_REVIEW_2.0.md)。

工程有 **3 个 target**：主 App `YunXZ`、分享扩展 `YunXZShare`、Live Activity 小组件 `YunXZWidget`。

```
YunX-Z-iOS/
├── CloudnKit/                # 本地 SPM 包：解析与下载内核（源自 Cloudn）
│   └── Sources/CloudnKit/
│       ├── Video/            # 平台适配器（59 个视频解析器）、通用页面嗅探
│       ├── Share/            # 网盘 / 上传源（35 个）、下载凭证
│       ├── Download/         # DownloadEngine、HLS 合并、分片传输、断点续传
│       ├── GitHub/ Torrent/ Support/   # GitHub、磁力、HTTP/JSON 等基础能力
├── YunXZ/
│   ├── App/
│   │   ├── CloudnApp.swift   # @main、TabView、外观
│   │   ├── AppModel.swift    # @Observable 单一数据源：解析调度 / 账号 / 设置
│   │   ├── AppDelegate.swift # 通知、后台、URL 回调
│   │   └── ScreenshotMode.swift（仅 DEBUG）
│   ├── Services/             # 应用层能力：DownloadStore、AccountStore、Keychain、
│   │                         # HeadlessWebExtractor（隐藏 WebView）、MP3Encoder（LAME）、
│   │                         # YunXXParser（X syndication）、MediaTools、下载活动等 22 个文件
│   ├── Views/                # 按功能分目录：Resolve / Downloads / Settings / Drive /
│   │                         # Accounts / GitHub / Components，主题在 Components/Theme.swift
│   └── Assets.xcassets/      # AppIcon（自有 Y 形）/ Logo / 平台品牌图标 / 界面图标
├── YunXZShare/               # 分享扩展：外部 App 分享链接 → yunxz://resolve
├── YunXZWidget/              # Live Activity：锁屏 / 灵动岛下载进度
└── Config/                   # Info.plist 与两个扩展的 Info.plist
```

| 组件 | 职责 | 关键细节 |
| --- | --- | --- |
| `CloudnKit` | 内核 | 本地 SPM 包，平台适配器 + 网盘 + HLS + 分片传输；上层只依赖它的公开接口 |
| `AppModel` | 唯一数据源 | `@Observable`；解析优先走云析原有 X 接口，失败回落内核，再失败提示网页嗅探 |
| `DownloadStore` | 队列 | 把内核的 `DownloadItem` 聚合成按 URL / 分组 / 分享源的索引，驱动界面与下载活动 |
| `HeadlessWebExtractor` | JS 挑战页 | 隐藏 WKWebView + JS 注入，处理抖音等需要浏览器内核的平台 |
| `MP3Encoder` | 音频 | `AVAssetExportPresetAppleM4A` 抽轨 + LAME 真实编码，不是改后缀 |

---

## 12. 数据与持久化

| 数据 | 存哪 | 说明 |
| --- | --- | --- |
| 下载任务（状态、进度、文件名、失败原因） | `downloads.json`（内核 baseDirectory，带 `.bak` 备份） | 重启后仍在；状态损坏会留 `downloads.damaged.json` 并回退备份 |
| 解析历史 / 收藏 | `history.json` / `bookmarks.json` | 上限 30 条，新的在最前；可单条删除与清空 |
| 账号 / Cookie | Keychain + 本地文件 | 按 bundle id `com.yunxz.ios` 隔离 |
| 外观、各类开关 | `UserDefaults` 独立键 | 立即生效 |
| 文件本体 | `Documents/Downloads` | 不写进任务文件；删除记录时可选是否一起删 |

首次安装是干净的：队列为空、记录为空、收藏为空，各页面走自己的空状态引导——你看到的每一条都来自你自己的操作。

---

## 13. 安装

包是**未签名 IPA**，必须重签才能运行。

### 方式一：AltStore / SideStore 软件源（推荐，可跟随更新）

```
https://raw.githubusercontent.com/gzdx0615-cmd/YunX-Z-Downloader/main/ios/altstore.json
```

> 不要用 `releases/latest/download/altstore.json`——Release 标记为 prerelease，GitHub 的 `releases/latest` 会跳过它，那个地址是 404。

### 方式二：直接装 IPA

从 [iOS 最新版 Release（ios-v2.1.2）](https://github.com/gzdx0615-cmd/YunX-Z-Downloader/releases/tag/ios-v2.1.2) 下载 `YunX-Z-iOS-ios-v2.1.2.ipa`，用 **Sideloadly / AltStore / SideStore / TrollStore** 安装。

推荐 Sideloadly：把 IPA 拖进去，填自己的 Apple ID，它会自动重签并安装。免费账号签名 **7 天**有效，到期需重签。

> **自签报 `Can't Get BundleID, BundleVersion, or BundleExecute in Info.plist!` / 安装报 `MissingBundleExecutable`？**
> 这是早前 `ios-v2.0.0` 的包缺少 `CFBundleExecutable` 导致的（该版本及其 Release 已移除）；当前 **v2.1.2** 已补齐字段并通过流水线校验，换用即可。校验手上的 IPA：
>
> ```bash
> unzip -p YunX-Z-iOS-ios-v2.1.2.ipa Payload/YunXZ.app/Info.plist \
>   | plutil -extract CFBundleExecutable raw -o -
> # 应输出 YunXZ
> ```
>
> 发版流水线现在会在打包后运行 `scripts/validate-ipa.sh`，字段缺失或没展开就直接失败，不会再放出这种包。

### 方式三：自己编译

见下一节。

---

## 14. 从源码构建

需要一台装有完整 Xcode（含 iOS SDK）的 Mac。

```bash
open YunXZ.xcodeproj      # 选 YunXZ scheme，目标选 iOS 17+ 真机或模拟器，Run
```

命令行打包（未签名）：

```bash
xcodebuild -project YunXZ.xcodeproj -scheme YunXZ -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO

mkdir -p Payload && cp -R build/Build/Products/Release-iphoneos/YunXZ.app Payload/
zip -qry YunX-Z-iOS.ipa Payload
```

工程用 Xcode 16 的**同步文件组**（`PBXFileSystemSynchronizedRootGroup`）：把 `.swift` 丢进 `YunXZ/` 目录即自动进 target，不用手改 `project.pbxproj`。

---

## 15. 发版流程

| 项 | 位置 | 当前值 |
| --- | --- | --- |
| `MARKETING_VERSION` | `YunXZ.xcodeproj/project.pbxproj` | `2.1.2` |
| `CURRENT_PROJECT_VERSION` | 同上 | `5` |
| 发布标签 | Git tag | `ios-v2.1.2` |

标签必须严格等于 `ios-v` + `MARKETING_VERSION`，否则工作流第一步就报错退出（刻意设的护栏）。

```bash
git tag ios-v2.1.2 && git push origin ios-v2.1.2
```

流水线（仓库根 `.github/workflows/ios.yml`，macOS runner，无需本地 Xcode）：

| 步骤 | 作用 |
| --- | --- |
| Resolve tag / Check out tag | 校验 `ios-vX.Y.Z` 格式并切到该标签 |
| Setup Xcode | 使用最新稳定版 |
| Check version consistency | 比对标签与 `MARKETING_VERSION` |
| Build unsigned IPA | `xcodebuild` 关闭签名，`Payload/` 打成 IPA |
| Upload artifact | 上传 IPA 与 `SHA256SUMS.txt` |
| Generate altstore source | 生成 `altstore.json`（版本、大小、sha256、minOS） |
| Publish release | 创建/更新 Release（prerelease） |
| Sync altstore source | 把 `altstore.json` 同步到 `main:ios/altstore.json`，commit 带 `[skip ci]` |

产物：`YunX-Z-iOS-ios-v2.1.2.ipa` + `SHA256SUMS.txt` + `altstore.json`。

校验下载：

```bash
shasum -a 256 YunX-Z-iOS-ios-v2.1.2.ipa
# 与 Release 里的 SHA256SUMS.txt 比对
```

---

## 16. 常见问题

**Q：装完打不开 / 闪退？**
未签名包必须重签。免费 Apple ID 签名 7 天过期，过期需重签；这是侧载的固有限制，不是 App 的问题。

**Q：下载完了，相册里没有？**
先看任务下方那行说明：如果是「已关闭自动存入相册」，长按任务 → 存入相册即可；如果是「相册未写入：…」，多半是照片权限被拒，去 设置 › 云析 › 照片 打开「添加照片」。文件本身始终在「文件」App 里，不会因为相册失败而丢。

**Q：网盘链接提示解析失败？**
正常。网盘分享页要登录态或带时效签名，App 不解密。可以先用浏览器打开分享页，拿到文件直链再粘贴。

**Q：MP3 是真的吗？**
是真的。iOS 内置编码器只提供 AAC，所以接入 LAME 编码器把抽出的音轨真实编码为 MP3，不是改后缀。可在设置里选码率。

**Q：「仅保存音频」是把背景音乐分离出来吗？**
不是。抽取的是**完整音轨**（人声 + 背景声），不做人声分离。

**Q：能同时下几个？**
默认 3 个，设置里可调 1–5，其余自动排队。限制并发是为了避免弱网下多个任务互相拖慢；调得太高并不保证更快。

**Q：删了下载记录，文件还在吗？**
看你选哪一档：选「仅删除记录」文件保留，选「删除记录并删除文件」才清磁盘。两个选项都写在弹窗里。

**Q：iPad 上界面会很宽吗？**
内容区有 `readableWidth(720)` 限制，iPad 上居中留白，不会铺满整屏。

---

## 17. 已知限制与后续计划

**已知限制**

- 不内置任何平台的破解逻辑：抖音、小红书、B 站分享页、多数网盘分享链接需要登录态或签名，无法保证解析；失败会说明原因。
- 磁力 / BT 由内核 `Torrent` 模块实现（DHT、tracker、`ut_metadata`、分片 SHA1），但依赖网络环境与 peer 可用性，未对各平台逐一实测。
- 仅简体中文；未做本地化。
- 后台下载已接入 `URLSession` background session：普通文件切后台由系统续传；m3u8 与分轨视频仍需留在前台。
- 真机行为（分享扩展跳转、灵动岛、各平台实际解析结果、深色模式与 Dynamic Type 实机观感）仍需在设备上验证。

**后续可能做**

- 各平台分享页的「短链展开 + 页面内媒体兜底」增强；
- 音频与图片批量转码、解析记录按平台分组与批量重下；
- 跟进上游接口变动，持续维护平台适配器。

已落地、不再列进计划：音频码率可选（128 / 192 / 320 kbps，LAME 真 MP3）、后台 session 与下载完成通知、分享扩展与 Live Activity、HIG 3.0 界面重做。

---

## 18. 版本与历史说明

本目录当前版本为 **`2.1.2`（build 8）**：

- 版本号 `2.1.2`（build `8`）对应 IPA 里真实的 `CFBundleShortVersionString` / `CFBundleVersion`，与安装后「我的 › 关于」里显示的一致；`MARKETING_VERSION` 与 `CURRENT_PROJECT_VERSION` 在 `YunXZ.xcodeproj/project.pbxproj` 中同为 `2.1.2` / `8`。
- 仓库历史已重写：早前的 iOS 迭代提交合并为一次恢复提交，旧的 `ios-v1.0.3`、`ios-v2.0.0` 标签与发布记录已从远端移除；`ios-v2.0.1`（HIG 3.0 传输控制台版）与 `ios-v2.1.2`（悬浮胶囊四标签二次重做版）为当前 iOS 发布标签，最新为 **`ios-v2.1.2`**。
- 当前最新版 **`ios-v2.1.2`**（build 8）：在 HIG 3.0 基础上做二次全 UI 重做——悬浮磨砂胶囊四标签（解析 / 下载 / 我的 / 工具）、工具页九宫格、全页面无顶部大字、自有 Y 形 Logo / AppIcon、关于 / 许可 / 隐私重构为云析品牌页（隐私政策 App 内原生，不再跳外链）。本次修复悬浮栏在 push 二级页面时遮挡底部操作按钮的问题：进入解析结果 / 网盘 / GitHub / 设置等页面时胶囊栏自动淡出下沉，返回后恢复；下载页与 GitHub 目录页补齐紧凑导航标题，全页面无顶部大字。内置 CloudnKit 解析内核、分享扩展与 Live Activity，自签校验通过。
- 包已通过 `scripts/validate-ipa.sh` 校验（主 App / 扩展 / Framework 的 Bundle ID、可执行文件与版本齐全），`SHA256SUMS.txt` 与云端构建记录一致。

> 之所以要重置，是因为早前版本的下载是「界面演示」而非真实落盘，留着会误导人；`ios-v2.0.0` 又放出过装不上的坏包。现在的版本说什么，就是什么。

---

## 19. 许可

[AGPL-3.0](../LICENSE) · 仅供个人学习与技术交流。请遵守各平台服务条款，不要用于商业抓取或二次分发他人内容。

本项目 iOS 端的解析与下载内核、界面与功能实现源自 [Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs）；本项目在其基础上重做界面并加入音频保存功能。源代码同样以 AGPL-3.0 开放，完整的第三方致谢见 App 内「我的 › 开源许可」。

<div align="center"><sub>云析 YunX-Z · 安静、专注的下载工具</sub></div>
