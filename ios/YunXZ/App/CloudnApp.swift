// Cloudn · SPDX-License-Identifier: AGPL-3.0-or-later
import SwiftUI

@main
struct CloudnApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = AppModel.shared
    @Environment(\.scenePhase) private var scenePhase

    init() {
        Typeface.applyNavigationBarFonts()
        // 清理 MKV 转换缓存：超过 7 天没看的、总量超过 2GB 的旧文件
        Task.detached(priority: .background) { ConvertedCache.trim() }
    }

    var body: some Scene {
        WindowGroup {
            Group {
                #if DEBUG
                // 截图模式（仅 Debug 构建）：直接停在指定页面，不弹须知 / 更新提示。见 ScreenshotMode.swift
                if let screen = ScreenshotMode.screen {
                    ScreenshotRootView(screen: screen)
                } else {
                    RootView()
                }
                #else
                RootView()
                #endif
            }
            .environment(model)
            .onOpenURL { model.handle(url: $0) }
            .preferredColorScheme(model.settings.appearance.colorScheme)
            .tint(model.settings.accentColor)
            .environment(\.accentTint, model.settings.accentUIColor)
        }
        .onChange(of: scenePhase) { _, phase in
            model.scenePhaseChanged(phase)
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        AppTabView { ResolveView() } me: { AccountsView() }
        .acceptsLinkDrop()
        .background(Color.paper)
        .background(WindowSceneReader { ToastWindowPresenter.shared.install(in: $0, model: model) })
        .background(WindowTint(color: model.settings.accentUIColor))
        .sheet(isPresented: Binding(get: { !model.settings.acceptedNotice }, set: { _ in })) {
            NoticeSheet { model.settings.acceptedNotice = true }
                .interactiveDismissDisabled()
        }
        // 首次启动先看完须知，再提示更新（两个 sheet 不能同时弹）
        .sheet(item: Binding(get: { model.settings.acceptedNotice ? model.availableUpdate : nil },
                             set: { model.availableUpdate = $0 })) {
            UpdateSheet(release: $0)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
    }
}

/// 四个标签页的悬浮胶囊导航。
/// 依据 Apple HIG：液态玻璃只用于浮动功能层（这里是标签栏），内容层仍用标准材质。
/// 隐藏系统 TabView 原生栏，改用一个悬浮在底部的磨砂胶囊；选中态是可读的浅靛蓝胶囊 + 文字 + 图标，不只靠颜色。
struct AppTabView<Resolve: View, Me: View>: View {
    @ViewBuilder var resolve: Resolve
    @ViewBuilder var me: Me
    @Environment(AppModel.self) private var model

    var body: some View {
        let selection = Bindable(model).selectedTab
        ZStack(alignment: .bottom) {
            TabView(selection: selection) {
                resolve
                    .tabItem { resolveLabel }
                    .tag(AppTab.resolve)
                DownloadsView()
                    .tabItem { downloadsLabel }
                    .tag(AppTab.downloads)
                me
                    .tabItem { meLabel }
                    .tag(AppTab.me)
                ToolsView()
                    .tabItem { toolsLabel }
                    .tag(AppTab.tools)
            }
            .toolbar(.hidden, for: .tabBar)
            // 给悬浮胶囊留出空间：内容区整体上移，悬浮栏正好落在这段留白里，不遮挡输入框与工具栏
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: 76)
            }

            // push 二级页面时收起悬浮栏：淡出 + 下沉，避免盖住二级页自己的底部操作条。
            // 整体从最外层移除命中，隐藏后底下的列表/按钮可正常点按。
            FloatingTabBar(selection: selection)
                .opacity(model.hidesFloatingTabBar ? 0 : 1)
                .offset(y: model.hidesFloatingTabBar ? 90 : 0)
                .animation(Motion.quick, value: model.hidesFloatingTabBar)
                .allowsHitTesting(!model.hidesFloatingTabBar)
                .padding(.horizontal, Space.xl)
                .padding(.bottom, Space.md)
        }
    }

    /// tab-bars.md › Best practices：单字标签 + SF Symbols，随动态字号与深浅色自动适配
    private var resolveLabel: some View { Label("解析", systemImage: "link") }
    private var downloadsLabel: some View { Label("下载", systemImage: "tray.and.arrow.down.fill") }
    private var meLabel: some View { Label("我的", systemImage: "person.crop.circle.fill") }
    private var toolsLabel: some View { Label("工具", systemImage: "square.grid.2x2.fill") }
}

/// 悬浮磨砂胶囊标签栏：四等分，选中态浅靛蓝胶囊 + 加粗文字 + 填充图标；
/// 下载标签带进行中数量的角标。符合 liquid-glass.md › The two layers（玻璃只用于浮动层）。
private struct FloatingTabBar: View {
    @Binding var selection: AppTab
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private struct Item {
        let tab: AppTab
        let title: String
        let icon: String
    }
    private let items: [Item] = [
        .init(tab: .resolve, title: "解析", icon: "link"),
        .init(tab: .downloads, title: "下载", icon: "tray.and.arrow.down.fill"),
        .init(tab: .me, title: "我的", icon: "person.crop.circle.fill"),
        .init(tab: .tools, title: "工具", icon: "square.grid.2x2.fill"),
    ]

    var body: some View {
        HStack(spacing: 2) {
            ForEach(items, id: \.tab) { item in
                button(for: item)
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 7)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
        .overlay {
            Capsule(style: .continuous)
                .strokeBorder(Color.hairline.opacity(0.5), lineWidth: 0.5)
        }
        .shadow(color: Color.panelShadow, radius: 18, y: 8)
        .accessibilityLabel("主导航")
    }

    @ViewBuilder
    private func button(for item: Item) -> some View {
        let on = selection == item.tab
        Button {
            withAnimation(Motion.quick) { selection = item.tab }
        } label: {
            VStack(spacing: 3) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: item.icon)
                        .font(.system(size: typeSize.isAccessibilitySize ? 19 : 20, weight: on ? .semibold : .regular))
                        .frame(width: 26, height: 26)
                    if item.tab == .downloads, model.downloads.activeCount > 0 {
                        Text("\(model.downloads.activeCount)")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Color.onInk)
                            .padding(.horizontal, 4).padding(.vertical, 1)
                            .background(Color.statusFailed, in: Capsule())
                            .offset(x: 8, y: -5)
                    }
                }
                Text(item.title)
                    .font(.caption2.weight(on ? .semibold : .medium))
            }
            .foregroundStyle(on ? Color.accentColor : Color.ink2)
            .frame(maxWidth: .infinity, minHeight: 46)
            .contentShape(Rectangle())
            .background(on ? Color.accentColor.opacity(0.12) : Color.clear, in: Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(on ? [.isSelected] : [])
    }
}

/// 首次启动的使用须知
struct NoticeSheet: View {
    let onAccept: () -> Void

    var body: some View {
        // 内容放进滚动视图：大字号、横屏或小屏上也能滚到底；「我已了解」固定在底部，始终点得到
        ScrollView {
            VStack(alignment: .leading, spacing: Space.xl) {
                Image("Logo")
                    .resizable()
                    .frame(width: 60, height: 60)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .shadow(color: Color.panelShadow, radius: 8, y: 3)
                    .padding(.top, 28)
                VStack(alignment: .leading, spacing: 4) {
                    Text("云析 YUNX-Z")
                        .font(.eyebrow).foregroundStyle(Color.accentColor).kerning(1)
                    Text("使用前请了解")
                        .font(.title3.weight(.semibold)).foregroundStyle(Color.ink)
                    Text("几件事先说清楚，用起来更安心")
                        .font(.footnote).foregroundStyle(Color.ink2)
                }

                VStack(alignment: .leading, spacing: 0) {
                    NoticeRow(icon: .bolt, tint: .statusActive, title: "能做什么", text: "粘贴网盘分享、短视频或 GitHub 链接，浏览内容并直接下载。")
                    RowDivider(leading: 52)
                    NoticeRow(icon: .lock, tint: .statusDone, title: "凭据在哪", text: "登录凭据只保存在本机钥匙串，只发给对应平台，不经过任何第三方服务器。")
                    RowDivider(leading: 52)
                    NoticeRow(icon: .warning, tint: .statusWarn, title: "使用边界", text: "仅供个人学习与技术交流。请只解析你有权访问的内容，遵守各平台服务条款与当地法律。")
                }
                .card()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Space.xl)
            .padding(.bottom, Space.lg)
            .readableWidth()
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: onAccept) {
                Text("我已了解").frame(maxWidth: .infinity)
            }
            .buttonStyle(PillButtonStyle(kind: .primary))
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .readableWidth()
            .background(Color.paper)
        }
        .background(Color.paper)
        .presentationDetents([.large])
    }
}

private struct NoticeRow: View {
    let icon: Icon
    var tint: Color = .accentColor
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: Space.md) {
            IconView(icon, size: 19)
                .foregroundStyle(tint)
                .frame(width: 24, height: 24)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .padding(.top, 1)
            VStack(alignment: .leading, spacing: Space.xs) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Color.ink)
                Text(text)
                    .font(.footnote)
                    .foregroundStyle(Color.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(Space.md)
    }
}
