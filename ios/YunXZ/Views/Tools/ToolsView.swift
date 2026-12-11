// 云析 YunX-Z · 工具页：把散落在各处的进阶能力聚合到一个九宫格。
// 每个入口都通往已有功能（切换标签或 present 现有视图），不重复实现，保证功能完整。
import CloudnKit
import SwiftUI

struct ToolsView: View {
    @Environment(AppModel.self) private var app

    private struct Tool: Identifiable {
        let id = UUID()
        let title: String
        let glyph: Icon
        let tint: Color
        let action: Action
        enum Action: Equatable {
            case sniffer, batch, drive, audio, video, platforms, shortlink, magnet, settings
        }
    }

    private let tools: [Tool] = [
        .init(title: "网页嗅探", glyph: .search, tint: .statusActive, action: .sniffer),
        .init(title: "批量解析", glyph: .squareGrid, tint: .statusWarn, action: .batch),
        .init(title: "我的网盘", glyph: .cloud, tint: .statusDone, action: .drive),
        .init(title: "音频提取", glyph: .music, tint: .statusActive, action: .audio),
        .init(title: "视频保存", glyph: .video, tint: .statusDone, action: .video),
        .init(title: "平台目录", glyph: .dotGrid, tint: .clayInk, action: .platforms),
        .init(title: "短链展开", glyph: .link, tint: .statusWarn, action: .shortlink),
        .init(title: "磁力 / 种子", glyph: .magnet, tint: .statusActive, action: .magnet),
        .init(title: "全部设置", glyph: .gear, tint: .ink2, action: .settings),
    ]

    @State private var showingSettings = false
    @State private var showingPlatforms = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Space.lg) {
                    // 紧凑页眉：无顶部大字
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("工具")
                                .font(.title3.weight(.semibold)).foregroundStyle(Color.ink)
                            Text("进阶能力，一屏直达").font(.footnote).foregroundStyle(Color.ink2)
                        }
                        Spacer(minLength: 0)
                    }

                    // 九宫格：3 列，图标井 + 标题，点按区充足
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.md), count: 3),
                              spacing: Space.md) {
                        ForEach(tools) { tool in
                            Button { activate(tool) } label: {
                                VStack(spacing: Space.sm) {
                                    IconView(tool.glyph, size: 26)
                                        .foregroundStyle(tool.tint)
                                        .frame(width: 46, height: 46)
                                        .background(tool.tint.opacity(0.12),
                                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                                    Text(tool.title)
                                        .font(.footnote.weight(.medium))
                                        .foregroundStyle(Color.ink)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, Space.lg)
                                .background(Color.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: Radius.card, style: .continuous)
                                        .strokeBorder(Color.hairline.opacity(0.5), lineWidth: 0.5)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(tool.title)
                        }
                    }

                    // 说明：这些入口通往哪里，讲清楚，不藏功能
                    VStack(alignment: .leading, spacing: Space.sm) {
                        SectionLabel(title: "使用说明")
                        VStack(alignment: .leading, spacing: Space.md) {
                            tip("网页嗅探", "在解析页粘贴链接，解析失败时会自动提供「网页嗅探」入口。")
                            tip("批量与磁力", "一次粘贴多个链接自动批量；磁力链接粘贴到解析页即可选择文件下载。")
                            tip("音频提取", "解析视频后在结果页选择「仅保存音频」，用 LAME 编码为真 MP3。")
                            tip("网盘登录", "在「我的」页登录网盘 / 视频平台，凭据只保存在本机钥匙串。")
                        }
                        .font(.footnote)
                        .foregroundStyle(Color.ink2)
                    }
                    .card(padding: Space.md)
                }
                .padding(.horizontal, Space.lg)
                .padding(.top, Space.sm)
                .padding(.bottom, Space.xl)
                .readableWidth()
            }
            .scrollContentBackground(.hidden)
            .background(Color.paper)
            .navigationTitle("工具")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingSettings) { SettingsView() }
            .sheet(isPresented: $showingPlatforms) { PlatformDirectorySheet() }
        }
    }

    private func tip(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
            Text(text)
        }
    }

    private func activate(_ tool: Tool) {
        switch tool.action {
        case .settings:
            showingSettings = true
        case .platforms:
            showingPlatforms = true
        case .sniffer:
            app.selectedTab = .resolve
            app.show("粘贴网址后解析，失败时可选「网页嗅探」")
        case .batch:
            app.selectedTab = .resolve
            app.show("一次粘贴多个链接即可批量下载")
        case .shortlink:
            app.selectedTab = .resolve
            app.show("把短链粘贴到解析页，会自动展开")
        case .magnet:
            app.selectedTab = .resolve
            app.show("把磁力链接粘贴到解析页即可")
        case .audio:
            app.selectedTab = .resolve
            app.show("解析视频后选「仅保存音频」得到真 MP3")
        case .video, .drive:
            app.selectedTab = (tool.action == .drive) ? .me : .resolve
        }
    }
}

/// 平台目录：只读列出 App 支持的平台，数据来自内核，不重复维护清单
private struct PlatformDirectorySheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("网盘") {
                    ForEach(SharePlatform.allCases) { platform in
                        Text(platform.displayName).foregroundStyle(Color.ink)
                    }
                }
                Section("视频") {
                    ForEach(VideoPlatform.allCases) { platform in
                        Text(platform.displayName).foregroundStyle(Color.ink)
                    }
                }
            }
            .paperList()
            .navigationTitle("支持平台")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("完成") { dismiss() } }
            }
        }
    }
}
