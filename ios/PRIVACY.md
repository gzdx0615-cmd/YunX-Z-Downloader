# 云析 YunX-Z · iOS / iPadOS 隐私政策

生效日期：2026-12-10

云析 iOS 是 [YunX-Z-Downloader](https://github.com/gzdx0615-cmd/YunX-Z-Downloader) 仓库中的独立 iOS / iPadOS 端。解析与下载内核来自开源项目 [Cloudn](https://github.com/mengangs/Cloudn)（AGPL-3.0，作者 mengangs），界面与 MP3 保存功能为本项目的改造。

## 一句话概括

**云析没有自己的服务器，不收集、不上传、不出售任何个人信息。** 解析与下载都在你的设备上完成，由设备直接与对应平台通信。

## 1. 保存在你设备上的数据

- **账号凭证**：你登录的网盘 / 视频平台 Cookie、令牌，只保存在 iOS 系统钥匙串，不发送给开发者或第三方。退出登录即从钥匙串删除。
- **下载文件、解析记录、收藏与设置**：只保存在 App 沙盒内；下载文件位于「文件」App 中云析的目录下。删除 App 会一并删除。
- **照片**：只有你开启「自动存入相册」或手动点「存入相册」时，才会以「仅添加」权限写入视频 / 图片；App 不读取你已有的照片。

## 2. 与第三方的通信

- **各平台服务器**：解析链接、下载文件、管理网盘时，App 直接访问对应平台接口，只传输完成该操作所必需的信息（分享链接、提取码、登录凭证等）。这些平台按各自的隐私政策处理数据。
- **X（Twitter）公开帖子**：优先调用 X 自己的公开 syndication 接口，不向媒体 CDN 转发账号 Cookie。
- **GitHub**：「检查更新」读取本项目的公开发布信息并下载 IPA；侧载源也托管在 GitHub。
- **星海口令服务**：只有解析夸克 / UC 中文口令时，才会把**口令文字**发给该第三方服务换取分享 ID，不发送账号信息；首次使用会询问，可在「设置 › 解析」中关闭。
- **网页嗅探 / 隐藏浏览器**：只在你主动使用内置浏览器时运行，脚本在你的设备上执行。
- 云析不含广告、统计分析或崩溃上报 SDK，也没有云端账号体系。

## 3. Google / Microsoft 用户数据

当你用 Google 账号登录管理自己的 Google 云端硬盘，或用微软账号登录 OneDrive 时，云析只请求实现你主动发起的浏览、下载、上传、分享等操作所需的权限。令牌只存在钥匙串，不发送给开发者或第三方，不用于广告、不出售，也不用于训练 AI 模型。对 Google API 数据的使用遵守 [Google API Services User Data Policy](https://developers.google.com/terms/api-services-user-data-policy) 的有限使用要求。

可随时撤销授权：

- Google：<https://myaccount.google.com/permissions>
- Microsoft：<https://account.live.com/consent/Manage>（工作或学校账号：<https://myapps.microsoft.com>）

## 4. 儿童

云析不面向 13 岁以下儿童，也不会有意收集儿童信息。

## 5. 政策变更与联系

本政策如有变更，会更新本文件并修改顶部生效日期。如有疑问，请在 GitHub 提交 Issue：<https://github.com/gzdx0615-cmd/YunX-Z-Downloader/issues>
