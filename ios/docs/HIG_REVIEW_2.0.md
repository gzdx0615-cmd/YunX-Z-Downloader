# Design review: 云析 YunX-Z 2.0

## Summary

本次不是单独审一套静态界面，而是审「完整功能落到 iOS 后，界面是否符合 Apple HIG」。基线为 SwiftUI + Observation，平台 iOS / iPadOS，产品是解析下载工具：用户粘贴链接、看真实结果、选择清晰度或音频、管理下载与账号。

设计主张（thesis）：**把多平台解析能力收进一个可预测、可撤销、能看清状态的工具界面**。语言克制、层级清楚、颜色只服务状态与主操作；品牌只出现在头图与少数关键位置。

整体评级：**Good**。当前实现使用系统导航、列表、菜单、表单、弹层与进度组件；无障碍、动态字体、深浅色与减弱动态效果均有适配。仍有一处有意的平台规范取舍：App 内提供外观三态切换（见 Platform notes）。

## Critical

无 Critical 问题。

## Improvements

- **High｜MP3 是次要操作，不能与主下载抢 prominence**
  - **What**：新增「保存 MP3」能力时，如果把按钮与「下载」并排做成同样的主按钮，会让两个操作看起来同等重要。
  - **Why**：`buttons.md › Style`：每个视图只保留一两个显眼按钮；用样式而不是尺寸区分首选操作。
  - **Fix**：`VideoResultView` 的主操作仍是「下载 / 全部下载」；MP3 作为音频图标菜单放在主按钮旁，菜单项写明「保存为 MP3（320 kbps）」，并通过 `accessibilityLabel("保存为 MP3")` 给 VoiceOver 识别。

- **Medium｜下载速度与码率是选择，不该让用户打字**
  - **What**：MP3 码率、限速、并发数若做成自由输入，容易输错且难以理解范围。
  - **Why**：`entering-data.md` 与 `pickers.md` 的原则：优先提供选择而不是输入，动态验证。
  - **Fix**：设置页用 `Picker` 提供 128 / 192 / 320 kbps 三档；速度、重试、并发沿用 Cloudn 的步进器与预设选项。

- **Medium｜解析失败的下一步必须明确**
  - **What**：平台接口失败时，如果只说「失败」会让人以为 App 坏了。
  - **Why**：`writing.md` 的原则：错误说明发生了什么、怎么补救。
  - **Fix**：错误后保留「网页嗅探」入口；解析失败文案区分登录失效、访问受限、内容不存在、格式不支持；登录失效时直接提供重新登录入口。

- **Medium｜下载文件必须能找到、能打开、能删除**
  - **What**：只提示「成功」但没有打开入口，会破坏任务闭环。
  - **Why**：`file-management.md` 与 `feedback.md`：让用户管理产生的数据，反馈留在界面里。
  - **Fix**：下载页点击条目用 QuickLook 打开；右滑导出、左滑删除；删除时确认是否连文件一起删；「已下载文件」入口能列出真实文件。

- **Medium｜动效要短、可取消、可降级**
  - **What**：解析、切换多选、Toast、 sheet 过渡若各自做长动画会显得拖沓。
  - **Why**：`motion.md › Best practices`：动效要有目的、简短、可取消，且不能是传达信息的唯一方式。
  - **Fix**：沿用 `.snappy(duration: 0.25)` 与系统 sheet 动画；所有状态同时用文字/图标表达；Reduce Motion 开启时系统自动降级，自定义弹簧由 `withAnimation` 的 `ReduceMotion` 环境处理。

- **Low｜深浅色与强调色语义不能混用**
  - **What**：音频、成功、危险、主操作若共用一个颜色，会让状态难以扫描。
  - **Why**：`color.md › Best practices`：同一颜色不能表示不同含义；关键信息不能只靠颜色。
  - **Fix**：2.1 起统一为「单一强调色 = 主操作与选中态；系统绿 = 成功、系统红 = 危险、系统灰 = 中性滑动操作」；状态行同时有文字与 SF Symbol / 资源图标。

## Craft notes

- 2.0 的「暖纸底 + 衬线标题 + 陶土强调色」接近当下生成式界面里最常见的三种模板之一（暖奶油 + 高对比衬线 + 陶土点缀），有气质但不够属于这个产品。2.1 改为系统语义色 + SF Pro + SF Symbols，把身份收敛到「链接 → 解析 → 文件」这条真实任务链上，签名元素仍是解析结果页的作品头部。
- 字体层级完全由系统文本样式承担，正文、列表、辅助信息统一 SF Pro，保证 Dynamic Type 下层级不塌。
- 一个可以持续坚持的签名元素：**解析结果页的作品头部**（平台标 + 作者 + 文案 + 媒体预览），它把「链接」变成一个可核对的对象。
- 可以再删掉的东西：设置页关于条目较多，但都属于低频设置，使用 Form 分组后没有额外装饰，暂不建议再删。

## What works

- `TabView` 三个标签（解析 / 下载 / 我的）只做导航；操作放在工具栏、结果页底部操作条与菜单里，符合 `tab-bars.md › Best practices`。
- 解析结果页把「作品信息」「媒体/画质」「字幕」「合集」分区，复杂信息用递进披露，符合 `layout.md › Visual hierarchy`。
- 下载状态用文字 + 进度 + 图标表达，失败时能重试、能删除，符合 `progress-indicators.md` 与 `feedback.md`。
- 登录、网页嗅探、分享扩展、快捷指令、Live Activity 等功能都不是假入口，功能链条完整。

## Platform notes

- **iPadOS**：内容区使用 `.readableWidth()`；表单与列表使用系统组件，在宽屏下自然拉伸但不铺满文字。
- **iPhone**：关键操作放在底部安全区内，Toast 会抬到浮动操作条上方，避免遮挡。
- **Appearance trade-off**：HIG 更建议 App 跟随系统外观；云析此前已有「跟随系统 / 浅色 / 深色」三态，用户也明确要求过，因此保留。默认值仍是跟随系统，避免破坏系统体验。

## 2.1 界面重构记录

按用户「保留全部功能、只重做界面与配色」的要求执行，改动集中在设计层，未删任何功能或导航入口：

- **配色**：`paper / surface / fillMuted / hairline / divider / track / ink / success / swipe*` 全部改为 UIKit 系统语义色；`ink2 / ink3` 用实测对比度的自定义动态色（6.77:1 / 5.35:1 起）；`onInk` 专供实心底前景。默认强调色由陶土改为靛蓝（浅 `#2C5FCC`、深 `#9CC0FF`），设置页五种主题色与自定义色照旧可用。
- **字体**：移除内置思源宋体与导航栏自定义字体，全部走 SF Pro + Dynamic Type。
- **图标**：`Icon` 的 40 个用例全部映射到 SF Symbols，平台品牌图标保留自绘资源。
- **组件**：主按钮从暖色胶囊改为 44pt 系统圆角按钮；筛选选中态改为「实心底 + 反色文字」；Toast 改为系统圆角与反色前景；三个标签使用 SF Symbols 填充变体；可调整高度的 sheet 增加拖拽指示器。
- **依据**：`color.md › Best practices`、`accessibility.md › Vision`、`typography.md › Using system fonts`、`sf-symbols.md › Weights and scales`、`tab-bars.md › Best practices`、`sheets.md › Mobile (iOS, iPadOS)`、`dark-mode.md › Dark Mode colors`。
- **未做**：App 图标未改（属于品牌资产，不是界面）；App 内外观三态按用户要求保留；无 Xcode / iOS SDK 环境，无法做真机截图与 Accessibility Inspector 复核。

## 3.0 深度界面重做记录（传输控制台）

2.1 只换了视觉皮肤、保留原有骨架；3.0 按用户「真正意义的重做」要求，重排了信息架构、卡片、列表行、间距、密度、留白、动效与组织顺序，功能入口一个未减。

**设计论点**：这是一个传输控制台——用户打开它只关心「东西下好了没」。让状态成为最响亮的信息，其余退到安静的灰度层。签名元素是 `StatusRail`：每张任务卡左侧一条 3pt 竖轨，颜色即状态（进行中=强调色、完成=绿、失败=红、暂停/排队=灰、无=分隔线），扫一眼列表即可读出全局进度。依据 `layout.md › Visual hierarchy`（按重要性排序）与 `color.md › Best practices`（一种颜色一种含义）。

**新设计系统**（`Views/Components/Theme.swift`）
- `Space`（4/8/12/16/20/24/32）、`Radius`（10/16/22/胶囊）、`Motion`（quick/standard/entrance/stagger）三套刻度，消除此前 10/11/13/14 混用。
- 语义状态色 `statusActive / statusDone / statusFailed / statusIdle / statusWarn`，四处（列表轨、指标块、登录态、汇总卡）共用同一套。
- 数据字体 `.metric / .metricSmall / .data`（圆体 + 等宽数字，读数气质）、眉题 `.eyebrow`（字距拉开）。
- 新组件：`StatusRail`、`MetricBlock`、`PageHeading`、`AppearIn`（按序号递进的入场，尊重减弱动态）。
- 卡片由满屏 1pt 描边改为「抬升底色 + 极淡投影 + 0.5pt 弱描边」；筛选胶囊选中态改用强调色（一种颜色=一个动作）。

**逐屏重排**
- **解析**：新增顶部控制台（PageHeading + 进行中/已完成/收藏三指标）；首次使用改为带编号的三步引导；收藏由横向卡片改两列网格（长标题可两行）；最近记录加状态轨；支持平台墙默认收起、点开展开（渐进披露）。
- **下载**：任务卡加状态轨；汇总卡重做为眉题 + 唯一大速度读数（圆体等宽数字）+ 曲线 + 进行中/已完成/失败/排队四指标。
- **我的**：新增账户页眉（网盘/平台/总数三指标）；网盘卡片加状态轨与统一最小高度；视频平台行加状态轨；失效态统一用系统橙。
- **解析结果 / 分享浏览 / 须知**：标题改用圆体粗字并允许换行；失效/警告统一语义色；封面与 Logo 用统一圆角刻度。

**依据**：`layout.md › Visual hierarchy / Progressive disclosure`、`motion.md › Best practices / Providing feedback`、`menus.md › Labels / Organization`、`typography.md`、`color.md`、`accessibility.md`（减弱动态与动态字号全程保留）。

**功能完整性核对**：四个主视图的 `navigationDestination / sheet / alert / contextMenu / fullScreenCover / Menu` 数量改前改后完全一致（解析页按钮 41→42，新增的是支持平台展开）；69 个 Swift 文件语法校验通过；内核 `swift build` 通过。

**仍未做**：App 图标属品牌资产未动；真机截图与 Accessibility Inspector 需在有 Xcode 的机器上复核。
