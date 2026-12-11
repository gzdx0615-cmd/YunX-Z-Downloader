// Cloudn · SPDX-License-Identifier: AGPL-3.0-or-later
import CloudnKit
import SwiftUI
import UIKit

// MARK: - 色彩：系统语义色 + 单一强调色
//
// 依据 Apple HIG：
// - color.md › Best practices：优先系统语义色，避免硬编码系统色值，深浅色与增强对比都要成立
// - accessibility.md › Vision：17pt 以下文字 4.5:1，18pt 以上或粗体 3:1
// - dark-mode.md › Dark Mode colors：自定义色必须提供明暗两套取值
// 界面不再使用暖纸/衬线/陶土模板色；强调色由用户在设置里选择，默认靛蓝。

/// 浅色 / 深色两套取值的动态颜色
private func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
    dynamic(UIColor(hex: light), UIColor(hex: dark))
}

private func dynamic(_ light: UIColor, _ dark: UIColor) -> Color {
    Color(UIColor { $0.userInterfaceStyle == .dark ? dark : light })
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }

    /// 正文色（给亮度比较用，取值与 Color.ink 一致）
    static let cloudnInk = UIColor.label
}

extension Color {
    /// 页面底色：分组列表的系统底层背景
    static let paper = Color(uiColor: .systemGroupedBackground)
    /// 卡片 / 分组行：系统抬升背景
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    /// 图标底、输入框底等弱填充
    static let fillMuted = Color(uiColor: .tertiarySystemGroupedBackground)
    /// 1pt 细线：系统分隔符（随增强对比自动变化）
    static let hairline = Color(uiColor: .separator)
    /// 卡片内分隔线
    static let divider = Color(uiColor: .opaqueSeparator)
    /// 进度条 / 进度环底轨
    static let track = Color(uiColor: .tertiarySystemFill)
    static let ink = Color(uiColor: .label)
    /// 次级文字：#4B5563 / #C7CBD1，对分组底色 6.77:1 / 8.56:1
    /// 系统 secondaryLabel 在分组底色上不足 4.5:1，故这里给可测量的自定义动态色
    static let ink2 = dynamic(0x4B5563, 0xC7CBD1)
    /// 三级文字：#5B6473 / #A8B0BC，对分组底色 5.35:1 / 6.37:1
    static let ink3 = dynamic(0x5B6473, 0xA8B0BC)
    /// 强调色淡底：只用于选中态、媒体标记，不承载正文
    static let claySoft = Color.accentColor.opacity(0.12)
    /// 强调色文字 / 图标：跟随用户选择的主题色
    static let clayInk = Color.accentColor
    /// 画在系统 label 色实心底上的前景（Toast、选中筛选项）
    static let onInk = dynamic(0xFFFFFF, 0x10141C)
    /// 滑动操作：系统语义色，不自定义红绿
    static let swipeDestructive = Color(uiColor: .systemRed)
    static let swipeNeutral = Color(uiColor: .systemGray)
    static let swipePositive = Color(uiColor: .systemGreen)
    static let success = Color(uiColor: .systemGreen)

    // MARK: 重做：统一的语义状态色
    // 一种颜色只表达一种状态；四处（列表、筛选、汇总、卡片轨）共用同一套，扫一眼就能读出全局状态
    /// 进行中 / 主操作：跟随用户强调色
    static let statusActive = Color.accentColor
    /// 完成：系统绿
    static let statusDone = Color(uiColor: .systemGreen)
    /// 失败：系统红
    static let statusFailed = Color(uiColor: .systemRed)
    /// 暂停 / 排队：系统灰
    static let statusIdle = Color(uiColor: .systemGray)
    /// 提醒（失效、需登录）：系统橙
    static let statusWarn = Color(uiColor: .systemOrange)
    /// 凹陷底面（徽章、图标井、未选中筛选）
    static let recess = Color(uiColor: .tertiarySystemGroupedBackground)
    /// 卡片下的极淡投影，替代满屏 1pt 描边
    static let panelShadow = Color(UIColor { $0.userInterfaceStyle == .dark
        ? UIColor(white: 0, alpha: 0.25)
        : UIColor(white: 0.08, alpha: 0.06) })
}

// MARK: - 重做：8pt 网格 / 圆角 / 动效刻度
//
// 全 App 所有边距只允许取 Space 里的值，避免各处 10/11/13/14 混用造成节奏不一。
enum Space {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
}

enum Radius {
    static let control: CGFloat = 10
    static let card: CGFloat = 16
    static let panel: CGFloat = 22
    static let capsule: CGFloat = 999
}

/// 动效统一从这几个刻度取：短促、可取消；各组件自行响应「减弱动态效果」
enum Motion {
    static let quick = Animation.snappy(duration: 0.2)
    static let standard = Animation.spring(response: 0.35, dampingFraction: 0.82)
    static let entrance = Animation.spring(response: 0.45, dampingFraction: 0.86)
    static let stagger: Double = 0.045
}

// MARK: - 字体

extension Font {
    /// 兼容旧调用：统一映射到 SF Pro 语义字号，跟随动态字号。
    /// 注意：SwiftUI 没有 `system(size:weight:design:relativeTo:)` 重载，
    /// `system(_ style:weight:design:)` 也不接受 design 之外的 size 语义混用；
    /// 这里只用绝对稳定的「语义字号 + modifier」组合，避免重载歧义。
    static func serif(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        Font.system(style).weight(.semibold)
    }

    /// typography.md › Using system fonts：系统字体自带动态字号与粗细
    static let pageTitle = Font.largeTitle.weight(.bold)
    static let cardTitle = Font.title3.weight(.semibold)
    /// 链接、提取码、直链、哈希、分支名这类「原样照抄」的字符串。数字不用它：等宽字体排中文字距很松
    static let mono = Font.footnote.monospaced()
    static let monoSmall = Font.caption.monospaced()
    /// 大小、速度、时长、计数：系统字体 + 等宽数字（变化时不跳动），和中文排在一起字距正常
    static let figures = Font.footnote.monospacedDigit()
    static let figuresSmall = Font.caption.monospacedDigit()

    // MARK: 重做：清晰的字号阶梯
    // 语义字号 + 等宽数字，让读数有「仪表」气质并与正文拉开层次；全部跟随动态字号。
    // 不用 `system(_:weight:design:)`：该重载在部分 SDK 上会与 `system(size:)` 产生歧义。
    static let metric = Font.largeTitle.weight(.bold).monospacedDigit()
    static let metricSmall = Font.title2.weight(.semibold).monospacedDigit()
    static let data = Font.body.weight(.semibold).monospacedDigit()
    /// 眉题：分组上方的小号标签，字距拉开
    static let eyebrow = Font.caption2.weight(.bold)
}

enum Typeface {
    /// 交还系统默认导航栏字体（SF Pro + Dynamic Type）
    static func applyNavigationBarFonts() {
        let bar = UINavigationBar.appearance()
        bar.largeTitleTextAttributes = nil
        bar.titleTextAttributes = nil
    }
}

// MARK: - 图标

enum Icon: String {
    case link, arrowUp = "arrow-up", plus, paste, download, folder, file, video, image, music, archive, doc, text, cloud, star
    case save, user, gear, search, clock, check, checkCircle = "check-circle", chevronRight = "chevron-right", pause, play
    case close, trash, lock, refresh, pencil, folderPlus = "folder-plus", move, share, eye, warning, filter, branch, tag, more, magnet
    case sparkles, bolt, wave, arrowUpRight = "arrow-up-right", dotGrid = "dot-grid", squareGrid = "square-grid", list
}

extension Icon {
    /// sf-symbols.md › Weights and scales：SF Symbols 与 SF Pro 同字重，自动适配动态字号、深浅色与减弱动态效果。
    /// 保留少量自绘资源名作兜底（新增符号在旧系统不可用时）
    var symbolName: String? {
        switch self {
        case .link: return "link"
        case .arrowUp: return "arrow.up"
        case .plus: return "plus"
        case .paste: return "doc.on.doc"
        case .download: return "square.and.arrow.down"
        case .folder: return "folder"
        case .file: return "doc"
        case .video: return "video"
        case .image: return "photo"
        case .music: return "music.note"
        case .archive: return "archivebox"
        case .doc: return "doc.text"
        case .text: return "text.alignleft"
        case .cloud: return "cloud"
        case .star: return "star"
        case .save: return "square.and.arrow.down.on.square"
        case .user: return "person.crop.circle"
        case .gear: return "gearshape"
        case .search: return "magnifyingglass"
        case .clock: return "clock"
        case .check: return "check"
        case .checkCircle: return "checkmark.circle"
        case .chevronRight: return "chevron.right"
        case .pause: return "pause"
        case .play: return "play"
        case .close: return "xmark"
        case .trash: return "trash"
        case .lock: return "lock"
        case .refresh: return "arrow.clockwise"
        case .pencil: return "pencil"
        case .folderPlus: return "folder.badge.plus"
        case .move: return "arrow.up.and.down.and.arrow.left.and.right"
        case .share: return "square.and.arrow.up"
        case .eye: return "eye"
        case .warning: return "exclamationmark.triangle"
        case .filter: return "line.3.horizontal.decrease"
        case .branch: return "arrow.triangle.branch"
        case .tag: return "tag"
        case .more: return "ellipsis"
        case .magnet: return "magnet"
        case .sparkles: return "sparkles"
        case .bolt: return "bolt"
        case .wave: return "waveform.path.ecg"
        case .arrowUpRight: return "arrow.up.right"
        case .dotGrid: return "square.grid.2x2"
        case .squareGrid: return "square.grid.3x3"
        case .list: return "list.bullet"
        }
    }
}

extension Image {
    /// 应用内图标：优先 SF Symbols，必要时回落到自绘资源
    init(icon: Icon) {
        if let name = icon.symbolName {
            self.init(systemName: name)
        } else {
            self.init("i.\(icon.rawValue)")
        }
    }
}

/// 统一尺寸的线性图标
struct IconView: View {
    let icon: Icon
    var size: CGFloat = 20

    init(_ icon: Icon, size: CGFloat = 20) {
        self.icon = icon
        self.size = size
    }

    var body: some View {
        Image(icon: icon).resizable().scaledToFit().frame(width: size, height: size)
    }
}

// MARK: - 平台标识

/// 平台图标资源名与类别（网盘暖灰底 / 视频平台陶土浅底）
struct PlatformMark: Equatable {
    let name: String
    let isVideo: Bool

    static func share(_ p: SharePlatform) -> PlatformMark { PlatformMark(name: p.rawValue, isVideo: false) }
    static func video(_ p: VideoPlatform) -> PlatformMark { PlatformMark(name: p.rawValue, isVideo: true) }
    static let github = PlatformMark(name: "github", isVideo: false)
    static let magnet = PlatformMark(name: "magnet", isVideo: false)

    static func account(_ kind: AccountKind) -> PlatformMark {
        PlatformMark(name: kind.rawValue, isVideo: !kind.isDrive)
    }

    /// 线性在 Platforms/p.*，实心在 PlatformsSolid/ps.*
    func asset(_ style: PlatformIconStyle) -> String { (style == .solid ? "ps." : "p.") + name }
}

/// 平台图标方块
struct PlatformTile: View {
    let mark: PlatformMark
    var size: CGFloat = 36
    var dimmed = false
    var badge = false
    @AppStorage(PlatformIconStyle.key) private var style: PlatformIconStyle = .line

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.29, style: .continuous)
            .fill(mark.isVideo ? Color.claySoft : Color.fillMuted)
            .frame(width: size, height: size)
            .overlay {
                // 实心图形视觉上更重，略缩一点与线性对齐
                Image(mark.asset(style))
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * (style == .solid ? 0.54 : 0.58), height: size * (style == .solid ? 0.54 : 0.58))
                    .foregroundStyle(mark.isVideo ? Color.clayInk : (dimmed ? Color.ink3 : Color.ink))
            }
            .overlay(alignment: .bottomTrailing) {
                if badge {
                    Circle()
                        .fill(Color.success)
                        .frame(width: size * 0.34, height: size * 0.34)
                        .overlay { Image(icon: .check).resizable().scaledToFit().padding(size * 0.08).foregroundStyle(Color.surface) }
                        .overlay { Circle().stroke(Color.surface, lineWidth: 2) }
                        .offset(x: size * 0.08, y: size * 0.08)
                }
            }
            .accessibilityHidden(true)
    }
}

/// 行内小图标（标签、说明文字里）
struct PlatformGlyph: View {
    let mark: PlatformMark
    var size: CGFloat = 14
    @AppStorage(PlatformIconStyle.key) private var style: PlatformIconStyle = .line

    var body: some View {
        Image(mark.asset(style)).resizable().scaledToFit().frame(width: size, height: size).accessibilityHidden(true)
    }
}

typealias Glyph = Icon

extension Label where Title == Text, Icon == Image {
    /// 用线性图标集的 Label（菜单、按钮）
    init(_ title: String, glyph: Glyph) {
        self.init { Text(title) } icon: { Image(icon: glyph) }
    }
}

// MARK: - 卡片与列表

extension View {
    /// 卡片：抬升底色 + 极淡阴影，轻于描边；颜色/圆角走统一刻度
    func card(radius: CGFloat = Radius.card, padding: CGFloat? = nil) -> some View {
        self
            .padding(padding ?? 0)
            .background(Color.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Color.hairline.opacity(0.5), lineWidth: 0.5) }
            .shadow(color: Color.panelShadow, radius: 6, y: 2)
    }

    /// List / Form 放到纸色底上
    func paperList() -> some View {
        self.scrollContentBackground(.hidden).background(Color.paper)
    }

    /// 列表分组行：卡片底色 + 淡分隔线
    func paperRow() -> some View {
        self.listRowBackground(Color.surface).listRowSeparatorTint(Color.divider)
    }

    /// iPad 等宽屏上把主内容收窄并居中，避免一行拉得过长；iPhone 宽度不到上限，不受影响
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        self.frame(maxWidth: maxWidth).frame(maxWidth: .infinity)
    }

    /// 点按区域上下（左右）各扩出一截、外观与布局不变：小胶囊、文字按钮也有 44pt 高的点按区域
    func expandedHitArea(_ vertical: CGFloat, horizontal: CGFloat = 0) -> some View {
        self
            .padding(.vertical, vertical)
            .padding(.horizontal, horizontal)
            .contentShape(Rectangle())
            .padding(.vertical, -vertical)
            .padding(.horizontal, -horizontal)
    }

    /// 浮层阴影（菜单、操作栏、Toast）：浅色是淡淡的暖棕，深色底上暖棕看不出来，改用更深的黑影把浮层托起来
    func floatingShadow() -> some View {
        self.shadow(color: Color.floatingShadow, radius: 12, y: 6)
    }

    /// 底部悬浮栏纸色衬底：向上柔化过渡、向下铺满底部安全区，避免滚动列表与平台图标穿透到悬浮标签栏后面
    func bottomBarBackdrop() -> some View {
        self.background(alignment: .top) {
            VStack(spacing: 0) {
                LinearGradient(colors: [Color.paper.opacity(0), Color.paper], startPoint: .top, endPoint: .bottom)
                    .frame(height: 16)
                Color.paper
            }
            .padding(.top, -12)
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)
        }
    }
}

private extension Color {
    static let floatingShadow = Color(UIColor {
        $0.userInterfaceStyle == .dark
            ? UIColor(white: 0, alpha: 0.45)
            : UIColor(red: 0.24, green: 0.18, blue: 0.12, alpha: 0.10)
    })
}

extension View {
    /// 确认框挂在触发它的那一行 / 那张卡片上：iOS 26 起确认框是指向来源视图的气泡，挂在整页上会跑到屏幕顶部
    func rowDialog<A: View>(_ title: String, isPresented: Binding<Bool>, message: String? = nil,
                            @ViewBuilder actions: () -> A) -> some View {
        let content = actions()
        return confirmationDialog(title, isPresented: isPresented, titleVisibility: .visible) {
            content
        } message: {
            if let message { Text(message) }
        }
    }
}

/// 可选状态「正好是这一项」时为 true；关闭时清空
func presenting<T>(_ value: Binding<T?>, _ matches: @escaping (T) -> Bool) -> Binding<Bool> {
    Binding(get: { value.wrappedValue.map(matches) ?? false }, set: { if !$0 { value.wrappedValue = nil } })
}

/// 平时横排、辅助字号（AX1 以上）下改为竖排：免得按钮和文字被挤成一字一行
struct AdaptiveStack<Content: View>: View {
    var spacing: CGFloat?
    var rowAlignment: VerticalAlignment
    var columnAlignment: HorizontalAlignment
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    init(spacing: CGFloat? = nil, rowAlignment: VerticalAlignment = .center, columnAlignment: HorizontalAlignment = .leading,
         @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.rowAlignment = rowAlignment
        self.columnAlignment = columnAlignment
        self.content = content()
    }

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: columnAlignment, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: rowAlignment, spacing: spacing))
        layout { content }
    }
}

/// 卡片内行与行之间的分隔线（从图标右侧开始）
struct RowDivider: View {
    var leading: CGFloat = 62

    var body: some View {
        Rectangle().fill(Color.divider).frame(height: 1).padding(.leading, leading)
    }
}

/// 分组眉题：小号大写次要色，用字距拉开，作为一组内容的标签
struct SectionLabel: View {
    let title: String
    var trailing: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title.uppercased())
                .font(.eyebrow)
                .foregroundStyle(Color.ink3)
                .kerning(0.8)
            Spacer(minLength: Space.sm)
            if let trailing { Text(trailing).font(.figuresSmall).foregroundStyle(Color.ink3) }
        }
        .padding(.horizontal, Space.sm)
    }
}

// MARK: - 重做：签名组件
//
// 这一组是本次界面重做的核心语汇：状态轨、指标块、眉题标题、入场动效。
// 目标是把「状态」变成最响亮的信息，其余退到安静的灰度层级。

/// 状态轨：卡片左侧一条 3pt 竖轨，颜色即状态。扫一眼列表就知道哪些在跑、哪些完成、哪些卡住。
struct StatusRail: View {
    enum State {
        case active, done, failed, paused, queued, idle
    }
    let state: State

    var body: some View {
        Capsule()
            .fill(color)
            .frame(width: 3)
    }

    private var color: Color {
        switch state {
        case .active: return .statusActive
        case .done: return .statusDone
        case .failed: return .statusFailed
        case .paused, .queued: return .statusIdle
        case .idle: return .divider
        }
    }
}

/// 指标块：一个大数 + 一个标签，用于解析页/下载页的概览带
struct MetricBlock: View {
    let value: String
    let label: String
    var tint: Color? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.metricSmall)
                .foregroundStyle(tint ?? Color.ink)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label.uppercased())
                .font(.eyebrow)
                .foregroundStyle(Color.ink3)
                .kerning(0.5)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// 眉题 + 紧凑标题：不用大标题（用户偏好——任何页面都不要顶部大字），
/// 只做一行眉题 + 一行标题 + 可选副标题，把首屏空间留给可交互内容。
struct PageHeading: View {
    let eyebrow: String
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(eyebrow.uppercased())
                .font(.eyebrow)
                .foregroundStyle(Color.accentColor)
                .kerning(1)
            Text(title)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color.ink)
            if let subtitle {
                Text(subtitle).font(.footnote).foregroundStyle(Color.ink2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 内容入场：轻微上移淡入，按序号递进；减弱动态效果时直接静态呈现
struct AppearIn: ViewModifier {
    let index: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    func body(content: Content) -> some View {
        content
            .opacity(reduceMotion || appeared ? 1 : 0)
            .offset(y: reduceMotion || appeared ? 0 : 12)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(Motion.entrance.delay(Double(index) * Motion.stagger)) { appeared = true }
            }
    }
}

extension View {
    /// 列表/网格逐项入场的统一入口
    func appearIn(_ index: Int) -> some View { modifier(AppearIn(index: index)) }
}

/// 二级页面 push 时收起最外层的悬浮胶囊栏，pop 回去时恢复。
/// 悬浮栏浮在 TabView 的 ZStack 顶层，若不隐藏会盖住二级页自己的底部操作条。
/// 用计数而非布尔：多个二级页叠加时，只有全部退出后才恢复悬浮栏。
private struct FloatingTabBarHider: ViewModifier {
    @Environment(AppModel.self) private var app

    func body(content: Content) -> some View {
        content
            .onAppear { app.floatingBarHideCount += 1 }
            .onDisappear { app.floatingBarHideCount = max(0, app.floatingBarHideCount - 1) }
    }
}

extension View {
    /// 应用到被 push 的二级页面根节点，收起悬浮标签栏避免遮挡底部按钮。
    func hidesFloatingTabBar() -> some View { modifier(FloatingTabBarHider()) }
}

// MARK: - 按钮

/// 主按钮（系统强调色实底）/ 次按钮（抬升背景 + 细线）
/// layout.md › Visual hierarchy：控件与内容区分靠系统材质，不再用暖色胶囊
struct PillButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary, dark }
    var kind: Kind = .primary
    var height: CGFloat = 44

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(kind == .secondary ? .medium : .semibold))
            .padding(.horizontal, 20)
            .frame(minHeight: height)
            .modifier(OnAccentForeground(fallback: kind == .secondary ? Color.ink : (kind == .dark ? Color.onInk : nil)))
            .background(background, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay {
                if kind == .secondary {
                    RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.hairline, lineWidth: 1)
                }
            }
            // 矮按钮（30pt 的「登录」等）点按区域补到 44pt
            .expandedHitArea(max(0, (44 - height) / 2))
            .modifier(PressScale(pressed: configuration.isPressed, scale: 0.98))
            .opacity(configuration.isPressed ? 0.9 : 1)
            .modifier(DimWhenDisabled())
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }

    private var background: AnyShapeStyle {
        switch kind {
        case .primary: return AnyShapeStyle(.tint)
        case .secondary: return AnyShapeStyle(Color.surface)
        case .dark: return AnyShapeStyle(Color.ink)
        }
    }
}

/// 当前强调色（浅色 / 深色各一份的动态 UIColor，由根视图注入）
private struct AccentTintKey: EnvironmentKey {
    static let defaultValue = UIColor(named: "AccentColor") ?? .systemOrange
}

extension EnvironmentValues {
    var accentTint: UIColor {
        get { self[AccentTintKey.self] }
        set { self[AccentTintKey.self] = newValue }
    }
}

/// fallback 为 nil 时用强调色底上的前景色（按对比度选白色或深墨色），否则用 fallback
struct OnAccentForeground: ViewModifier {
    let fallback: Color?
    @Environment(\.accentTint) private var accentTint
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content.foregroundStyle(fallback ?? Self.readable(on: accentTint, dark: colorScheme == .dark))
    }

    /// 按当前浅色 / 深色显式取出强调色再按对比度选字色。
    /// 不能交给动态颜色自己解析：Color(uiColor:) 的动态回调拿到的常是浅色特征，
    /// 深色模式提亮的陶土色上就成了看不清的白字
    static func readable(on accent: UIColor, dark: Bool) -> Color {
        let resolved = accent.resolvedColor(with: UITraitCollection(userInterfaceStyle: dark ? .dark : .light))
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
        func lin(_ c: CGFloat) -> CGFloat { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        let l = 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
        let onWhite = 1.05 / (l + 0.05), onDark = (l + 0.05) / 0.0575
        return onWhite >= onDark ? .white : Color(red: 0x16 / 255, green: 0x15 / 255, blue: 0x13 / 255)
    }
}

/// 文字按钮（分组标题旁的「全部」「清空」「多选」等）：强调色文字。
/// 强调色和正文墨色几乎一样时（墨黑主题）加粗，免得和普通文字分不开
struct TextLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        TextLinkLabel(configuration: configuration)
    }
}

private struct TextLinkLabel: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.accentTint) private var accentTint
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .foregroundStyle(.tint)
            .bold(Self.looksLikeInk(accentTint, dark: colorScheme == .dark))
            .expandedHitArea(12, horizontal: 8)
            .opacity(configuration.isPressed ? 0.5 : (isEnabled ? 1 : 0.45))
    }

    /// 强调色与正文墨色对比不到 1.6:1
    static func looksLikeInk(_ accent: UIColor, dark: Bool) -> Bool {
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        func luminance(_ color: UIColor) -> CGFloat {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a)
            func lin(_ c: CGFloat) -> CGFloat { c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
            return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)
        }
        let a = luminance(accent), b = luminance(.cloudnInk)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05) < 1.6
    }
}

/// 圆形图标按钮（细线）
struct CircleIconButtonStyle: ButtonStyle {
    var size: CGFloat = 36
    var filled = false
    /// 细线样式的图标颜色（默认墨色）
    var foreground: Color?

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .frame(width: size, height: size)
            .modifier(OnAccentForeground(fallback: filled ? nil : (foreground ?? Color.ink)))
            .background(filled ? AnyShapeStyle(.tint) : AnyShapeStyle(Color.clear), in: Circle())
            .overlay { if !filled { Circle().strokeBorder(Color.hairline, lineWidth: 1) } }
            // 视觉上小一些，点按区域不小于 44pt
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .modifier(PressScale(pressed: configuration.isPressed, scale: 0.92))
            .modifier(DimWhenDisabled())
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// 按下时略微缩小；打开了「减弱动态效果」就不缩放（按下变淡的反馈仍在）
private struct PressScale: ViewModifier {
    let pressed: Bool
    let scale: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.scaleEffect(pressed && !reduceMotion ? scale : 1)
    }
}

/// 按钮不可用时统一变淡（各按钮样式共用，调用处不用再各自写透明度）
private struct DimWhenDisabled: ViewModifier {
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content.opacity(isEnabled ? 1 : 0.45)
    }
}

/// 筛选胶囊：选中态用强调色实底（一种颜色=一个动作），未选中用凹陷底，层级一眼可分
struct FilterChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(selected ? .semibold : .medium))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Space.md)
                .frame(minHeight: 36)
                .modifier(OnAccentForeground(fallback: selected ? nil : Color.ink2))
                .background(
                    (selected ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(Color.recess)),
                    in: Capsule()
                )
                .expandedHitArea(Space.sm)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .sensoryFeedback(.selection, trigger: selected)
    }
}

// MARK: - 进度

/// 3pt 进度细线
struct ProgressLine: View {
    let value: Double?
    var tint: Color?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.track)
                if let value {
                    Capsule()
                        .fill(tint.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.tint))
                        .frame(width: max(3, geo.size.width * min(1, max(0, value))))
                        .animation(.easeOut(duration: 0.4), value: value)
                } else {
                    IndeterminateBar(tint: tint)
                }
            }
        }
        .frame(height: 3)
        .accessibilityElement()
        .accessibilityValue(value.map { "\(Int($0 * 100))%" } ?? "进行中")
    }
}

private struct IndeterminateBar: View {
    var tint: Color?

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { context in
                // 1.1 秒从左滑到右，用缓动曲线算位置
                let p = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.1) / 1.1
                let eased = p < 0.5 ? 2 * p * p : 1 - pow(-2 * p + 2, 2) / 2
                Capsule()
                    .fill(tint.map { AnyShapeStyle($0) } ?? AnyShapeStyle(.tint))
                    .frame(width: geo.size.width * 0.3)
                    .offset(x: geo.size.width * (-0.3 + 1.3 * eased))
            }
        }
        .clipShape(Capsule())
    }
}

/// 圆环进度（下载按钮原地变成它）
struct ProgressRing: View {
    let value: Double?
    var size: CGFloat = 26
    var lineWidth: CGFloat = 2.4
    var paused = false
    /// 中间是否画暂停 / 继续符号（只表示「正在处理」时关掉）
    var glyph = true

    var body: some View {
        ZStack {
            Circle().stroke(Color.track, lineWidth: lineWidth)
            if let value {
                Circle()
                    .trim(from: 0, to: max(0.04, min(1, value)))
                    .stroke(.tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.4), value: value)
            } else {
                // 进度未知：按时间转，不用 repeatForever（放在列表里会带着整行漂移）
                TimelineView(.animation) { context in
                    let t = context.date.timeIntervalSinceReferenceDate
                    Circle()
                        .trim(from: 0, to: 0.25)
                        .stroke(.tint, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                        .rotationEffect(.degrees(t.truncatingRemainder(dividingBy: 1) * 360))
                }
            }
            if glyph {
                Image(icon: paused ? .play : .pause)
                    .resizable()
                    .scaledToFit()
                    .frame(width: size * 0.36, height: size * 0.36)
                    .foregroundStyle(.tint)
            }
        }
        .frame(width: size, height: size)
    }
}
