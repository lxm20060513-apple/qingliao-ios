import SwiftUI

/// Muse 风格重构（2026-12-16，用户拍板「按 Muse App 风格重构 UI、功能不动」）。
///
/// 全站**交互色**单一真源：发送键 / 用户气泡 / 链接 / 选中态同源一处。
/// 旧口径是冷蓝（浅 #2F6BFF / 深 #5B8CFF）配冷白页底 + 液态玻璃；新口径换成
/// Muse 的暖陶土色（浅 #B34A28 / 深 #E08A63），与暖象牙页底、实色圆角卡成套。
/// 浅色值在暖象牙底（#F6F3EE）上对比度 ≈5.2:1，白字压在气泡渐变上 ≥4.5:1；
/// 深色值是同色相提亮（不是换色相），在暖炭黑底上可读。
///
/// ⚠️ **只收交互色**：成功 / 失败 / 进行中的绿 / 红 / 橙、记录分类色、行首图标底的多彩
/// **一律不动**（沿用旧口径，用户取向是保留多彩）。
///
/// 同源做法：`qingliao/Assets.xcassets/AccentColor.colorset` 已同步为本品牌色
/// （浅色 #B34A28 / 深色 #E08A63）—— 全站 200+ 处 `.accentColor`（链接、选中态、开关、
/// 光标）因此**自动与发送键同源**，不必逐处改调用点。改这两个色值必须**两处一起改**
/// （本枚举 + colorset），check_swift.sh「第 105 组」有断言钉这份同源。
enum BrandColor {
    /// 品牌交互色（浅色 #B34A28 陶土 / 深色 #E08A63 同色相提亮）
    static func interactive(_ scheme: ColorScheme) -> Color {
        scheme == .dark
            ? Color(red: 0xE0 / 255, green: 0x8A / 255, blue: 0x63 / 255)
            : Color(red: 0xB3 / 255, green: 0x4A / 255, blue: 0x28 / 255)
    }

    /// 交互渐变的两端（发送键 / 用户气泡）：**同一陶土色相的两端**，
    /// 保留一点纵深但不跨色相。两端都保证白字可读（浅端不亮于 #C65F3A）。
    static func interactiveGradientColors(_ scheme: ColorScheme) -> [Color] {
        scheme == .dark
            ? [Color(red: 0xC9 / 255, green: 0x6A / 255, blue: 0x44 / 255),
               Color(red: 0xA8 / 255, green: 0x54 / 255, blue: 0x34 / 255)]
            : [Color(red: 0xC6 / 255, green: 0x5F / 255, blue: 0x3A / 255),
               Color(red: 0x9E / 255, green: 0x45 / 255, blue: 0x26 / 255)]
    }
}
