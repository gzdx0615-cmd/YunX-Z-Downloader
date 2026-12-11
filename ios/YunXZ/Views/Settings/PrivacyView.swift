// 云析 YunX-Z · App 内原生隐私政策：不跳外链，内容随 App 一起走。
// 与 ios/PRIVACY.md 保持一致；更新政策时两处同步。
import SwiftUI

struct PrivacyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.lg) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("隐私政策")
                        .font(.title3.weight(.semibold)).foregroundStyle(Color.ink)
                    Text("生效日期：2026-12-10")
                        .font(.footnote).foregroundStyle(Color.ink3)
                }

                // 一句话概括
                HStack(alignment: .top, spacing: Space.md) {
                    IconView(.lock, size: 20).foregroundStyle(Color.statusDone)
                    Text("云析没有自己的服务器，不收集、不上传、不出售任何个人信息。解析与下载都在你的设备上完成，由设备直接与对应平台通信。")
                        .font(.subheadline.weight(.medium)).foregroundStyle(Color.ink)
                }
                .card(padding: Space.md)

                section("保存在你设备上的数据", rows: [
                    ("账号凭证", "你登录的网盘 / 视频平台 Cookie、令牌只保存在 iOS 系统钥匙串，不发送给开发者或第三方。退出登录即从钥匙串删除。"),
                    ("本地文件与记录", "下载文件、解析记录、收藏与设置只保存在 App 沙盒内；下载文件位于「文件」App 中云析的目录下。删除 App 会一并删除。"),
                    ("照片", "只有你开启「自动存入相册」或手动点「存入相册」时，才以「仅添加」权限写入；App 不读取你已有的照片。"),
                ])

                section("与第三方的通信", rows: [
                    ("各平台服务器", "解析、下载、管理网盘时直接访问对应平台接口，只传输该操作必需的信息（分享链接、提取码、登录凭证）。"),
                    ("X（Twitter）", "公开帖子优先调用 X 自己的 syndication 接口，不向媒体 CDN 转发账号 Cookie。"),
                    ("GitHub", "「检查更新」读取本项目的公开发布信息并下载 IPA；侧载源也托管在 GitHub。"),
                    ("星海口令服务", "仅解析夸克 / UC 中文口令时把口令文字发给该服务换取分享 ID，不发送账号信息；首次使用会询问，可在设置中关闭。"),
                    ("网页嗅探", "只在你主动使用内置浏览器时运行，脚本在你的设备上执行。"),
                    ("无追踪", "不含广告、统计分析或崩溃上报 SDK，也没有云端账号体系。"),
                ])

                section("Google / Microsoft 用户数据", rows: [
                    ("最小权限", "登录 Google 云端硬盘或 OneDrive 时，只请求完成你主动发起操作所需的权限。令牌只存钥匙串，不发送给开发者或第三方，不用于广告、不出售，也不用于训练 AI 模型。"),
                    ("撤销授权", "Google：myaccount.google.com/permissions；Microsoft：account.live.com/consent/Manage。"),
                ])

                section("儿童", rows: [
                    ("适用范围", "云析不面向 13 岁以下儿童，也不会有意收集儿童信息。"),
                ])

                VStack(alignment: .leading, spacing: 4) {
                    Text("政策变更与联系").font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
                    Text("政策如有变更，会更新本页与仓库中的 PRIVACY.md 并修改生效日期。如有疑问，请在 GitHub 仓库提交 Issue。")
                        .font(.footnote).foregroundStyle(Color.ink2)
                }
                .card(padding: Space.md)
            }
            .padding(.horizontal, Space.lg)
            .padding(.vertical, Space.md)
            .readableWidth()
        }
        .scrollContentBackground(.hidden)
        .background(Color.paper)
        .navigationTitle("隐私政策")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func section(_ title: String, rows: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: Space.md) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
            ForEach(rows, id: \.0) { key, value in
                VStack(alignment: .leading, spacing: 2) {
                    Text(key).font(.footnote.weight(.semibold)).foregroundStyle(Color.clayInk)
                    Text(value).font(.footnote).foregroundStyle(Color.ink2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Space.md)
    }
}
