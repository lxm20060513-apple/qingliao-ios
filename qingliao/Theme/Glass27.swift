import SwiftUI

// MARK: - Muse 风格卡面口径（自绘面的**唯一**调参面板 · 2026-12-16 重构）
//
// 用户拍板「按 Muse App 风格重构 UI、功能不动」：旧口径是 iOS 27 液态玻璃
//（半透明叠层 + 1.2pt 渐变厚边 + 内侧暗边 + 顶部内高光 + 重柔影），
// 新口径是 Muse 的**实色暖卡**：
//   ① 卡面实色（浅 纯白 / 深 暖灰 #262320），不再透出页底光晕，文字对比稳定；
//   ② 边界靠一条暖色发丝线（Tint.line 同档），不再靠渐变厚边/高光撑厚度；
//   ③ 阴影克制（浅 黑 0.05/r12/y4），卡只是轻轻浮在暖象牙页底上；
//   ④ 选中底改陶土淡底（与 BrandColor 同源），不再是蓝色重底。
//
// 分工不变（别把参数散回调用点）：
//   · 本文件 = **数值**（浅深两套、边/影/选中底各一档）
//   · `EnvironmentGradient` = **语义出口**（cardGlassFill / cardEdgeGradient / …… 只做转发）
//   · `LiquidGlass` = **组件**（GlassEdgeSurface 等按语义出口组装，调用点只选修饰符）
//
// ⚠️ 枚举名 `Glass27` 与各函数名是历史命名（改名要动 25+ 文件且本机无编译器兜底），
//    沿用旧名只换口径 —— 与仓内 `dashboardCard` / `pastelCard` 名不变只换卡底是同一种做法。
// ⚠️ 改这里任何一个数都要同批改 `scripts/ql_themegrad/truth_table_themegrad.swift` 的断言
//    （它钉的是真值，不是注释），否则预检当场红。

enum Glass27 {

    // MARK: - ① 卡面实色（Muse 暖卡）

    /// 常规卡：浅 纯白 #FFFFFF / 深 暖灰 #262320（压在暖炭黑页底 #1B1917 上有明确一档差）。
    static func fill(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0x26 / 255, green: 0x23 / 255, blue: 0x20 / 255)
            : Color.white
    }

    /// 实一档：AI 气泡本体 / 渲染在气泡内的卡。浅 暖灰 #F3EEE6（与白卡拉开，
    /// 气泡内卡仍是白底不融）/ 深 #2C2824（比常规卡再亮一档）。
    static func denseFill(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0x2C / 255, green: 0x28 / 255, blue: 0x24 / 255)
            : Color(red: 0xF3 / 255, green: 0xEE / 255, blue: 0xE6 / 255)
    }

    // MARK: - ② 卡边（发丝线，不再渐变厚边）

    /// 卡边渐变出口保留（调用点签名不变），取值收敛为近乎均匀的暖发丝线：
    /// 浅 黑 0.07→0.05 / 深 白 0.10→0.07。真正的线宽在 GlassEdgeSurface（0.8pt）。
    static func edge(_ scheme: ColorScheme) -> LinearGradient {
        scheme == .dark
            ? LinearGradient(colors: [Color.white.opacity(0.10), Color.white.opacity(0.07)],
                             startPoint: .topLeading, endPoint: .bottomTrailing)
            : LinearGradient(colors: [Color.black.opacity(0.07), Color.black.opacity(0.05)],
                             startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    /// 边宽：发丝线 0.8pt（与 Tint.line 全站描边同档，不再 1.2pt 厚边）
    static let edgeWidth: CGFloat = 0.8

    // MARK: - ③ 内侧暗边（已退役，出口保留返回透明）

    static func innerShade(_ scheme: ColorScheme) -> Color {
        .clear
    }

    // MARK: - ④ 顶部内高光（已退役，出口保留返回透明）

    static func topHighlight(_ scheme: ColorScheme) -> LinearGradient {
        LinearGradient(colors: [.clear, .clear],
                       startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.30))
    }

    // MARK: - ⑤ 柔影（克制一档）

    /// 浅 黑 0.05/r12/y4 · 深 黑 0.35/r12/y4。边界主要靠发丝线，影只给一点浮起感。
    static func shadow(_ scheme: ColorScheme) -> (color: Color, radius: CGFloat, y: CGFloat) {
        scheme == .dark
            ? (Color.black.opacity(0.35), 12, 4)
            : (Color.black.opacity(0.05), 12, 4)
    }

    // MARK: - ⑥ 条状件（dock 条 / 输入栏）

    /// 条比卡片更贴：半径 8、y 2，浓淡同步收克制。
    static func barShadow(_ scheme: ColorScheme) -> (color: Color, radius: CGFloat, y: CGFloat) {
        scheme == .dark
            ? (Color.black.opacity(0.40), 8, 2)
            : (Color.black.opacity(0.08), 8, 2)
    }

    /// tab / dock 选中底：陶土淡底（accent 已同步 BrandColor），
    /// 浅 0.12 / 深 0.20 + 同色细线定形 —— Muse 的选中态是「淡底 + 深色字/图标」，不压重色。
    static func tabSelectionFill(_ scheme: ColorScheme) -> Color {
        Color.accentColor.opacity(scheme == .dark ? 0.20 : 0.12)
    }

    static func tabSelectionStroke(_ scheme: ColorScheme) -> Color {
        Color.accentColor.opacity(scheme == .dark ? 0.28 : 0.18)
    }

    // MARK: - ⑦ 页头滚动收窄（几何口径不变，只换视觉不换行为）

    /// 滚动过阈值后标题 24 → 20、副标题让位。
    static let compactTitleSize: CGFloat = 20

    /// 进/出双阈值（滞回）：60 以上收、8 以下才放，中间 8~60 保持现状。
    static let compactEnterOffset: CGFloat = 60
    static let compactExitOffset: CGFloat = 8
}
