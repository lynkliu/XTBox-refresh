//
//  ContentView+Components.swift
//  小特盒子2.0 · build26
//  公共视觉组件：语义色板、布局常量、Card、四个按钮样式、StatusLabel、
//  Sheet 定尺、日志滚动锚点，以及预览。
//

import SwiftUI
import Foundation
import UIKit

// MARK: - Semantic appearance

enum Theme {
    // P4 固件 dashboard 令牌：浅色 #f3f3f1 暖底 / 白色卡片 / #171717 墨色 / #3478f6 主色
    // 深色 #151515 底 / #202020 卡片 / #343434 线条；高对比沿用加深或提亮后的同色系
    private static func adaptive(_ light: UInt32, _ dark: UInt32,
                                 highLight: UInt32? = nil, highDark: UInt32? = nil) -> Color {
        Color(UIColor { traits in
            let darkMode = traits.userInterfaceStyle == .dark
            let high = traits.accessibilityContrast == .high
            let hex = darkMode ? (high ? highDark ?? dark : dark)
                               : (high ? highLight ?? light : light)
            return UIColor(red: CGFloat((hex >> 16) & 255) / 255,
                           green: CGFloat((hex >> 8) & 255) / 255,
                           blue: CGFloat(hex & 255) / 255, alpha: 1)
        })
    }

    static let bg = adaptive(0xF3F3F1, 0x151515)
    static let card = adaptive(0xFFFFFF, 0x202020)
    static let card2 = adaptive(0xE9E9E3, 0x2A2A2A)
    static let line = adaptive(0xDEDED9, 0x343434, highLight: 0x8F8F88, highDark: 0x8A8A84)
    static let text = adaptive(0x171717, 0xF2F2F0, highLight: 0x000000, highDark: 0xFFFFFF)
    static let textBody = adaptive(0x3C3C3A, 0xD5D5D1, highLight: 0x000000, highDark: 0xFFFFFF)
    static let dim = adaptive(0x777777, 0xA2A29D, highLight: 0x4A4A46, highDark: 0xC9C9C4)
    static let accent = adaptive(0x3478F6, 0x6C9CFF, highLight: 0x1B54C4, highDark: 0xA8C6FF)
    static let button = Color(red: 52 / 255, green: 120 / 255, blue: 246 / 255)
    static let soft = adaptive(0xEFEFEA, 0x2A2A2A)
    static let ok = adaptive(0x278353, 0x35C08A)
    static let okBg = adaptive(0xE8F2EC, 0x12241A)
    static let warn = adaptive(0xAD7719, 0xE0A94A)
    static let warnBg = adaptive(0xF8F0E1, 0x2A2214)
    static let err = adaptive(0xC8423A, 0xF07A72)
    static let errBg = adaptive(0xF8E8E6, 0x2B1614)
    static let purple = adaptive(0x7A5FD0, 0xB49CFF)
    /// P4 panelHero：浅色模式下也保持深色暖面板，深色模式再压暗一档。
    static let heroTop = adaptive(0x2B2B29, 0x232322)
    static let heroBottom = adaptive(0x141413, 0x121211)

    /// P4 面板投影：0 3px 12px rgba(51,81,130,.05)
    static let lift = Color.black.opacity(0.05)
    static let liftRadius: CGFloat = 12
    static let liftY: CGFloat = 3
    static let cardRadius: CGFloat = 18
    static let controlRadius: CGFloat = 14
}

enum AppLayout {
    static let pageInset: CGFloat = 20
    static let cardInset: CGFloat = 18
    static let maximumWidth: CGFloat = 760
    static let minimumHitSize: CGFloat = 44
}

struct Card<Content: View>: View {
    let title: String
    var badge: String? = nil
    private let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    init(title: String, badge: String? = nil, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.badge = badge
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 6) { heading; badgeView }
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    heading
                    Spacer(minLength: 0)
                    badgeView
                }
            }
            content()
        }
        .padding(AppLayout.cardInset)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
        .shadow(color: Theme.lift, radius: Theme.liftRadius, x: 0, y: Theme.liftY)
    }

    private var heading: some View {
        Text(title)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Theme.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var badgeView: some View {
        if let badge {
            Text(badge).font(.footnote.weight(.medium)).foregroundStyle(Theme.dim)
                .monospacedDigit()
                .padding(.horizontal, 10).padding(.vertical, 5)
                .background(Capsule().fill(Theme.card2))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - P4 仪表盘组件

/// P4 的分区小标：小字、灰、略加字距。
struct P4SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(Theme.dim)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// P4 的深色英雄面板（panelHero）：用来承载「当前主体状态」，浅色模式下也是深底。
struct P4Hero<Content: View>: View {
    private let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }

    var body: some View {
        VStack(alignment: .leading, spacing: 16, content: content)
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [Theme.heroTop, Theme.heroBottom],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.white.opacity(0.10), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.16), radius: 18, x: 0, y: 10)
    }
}

/// 英雄面板顶部小标：白字、低透明度、加字距。
struct P4HeroKicker: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .tracking(1.6)
            .foregroundStyle(Color.white.opacity(0.55))
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// 键值对：上小标下数值，对应 P4 的 fieldgrid 口径。
/// 控制中心式磁贴网格：默认两列，xxLarge 及以上自动退单列。
/// 用自定义 Layout 而不是 LazyVGrid —— 网格里每一项都要被立刻实例化，
/// 否则滚出屏幕的磁贴在无障碍树里不存在，UI 用例按标识/文案断言会失败。
struct P4TileGrid<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }

    var body: some View {
        let columns = (typeSize.isAccessibilitySize || typeSize >= .xxLarge) ? 1 : 2
        P4TileLayout(columns: columns, spacing: 12) { content() }
    }
}

struct P4TileLayout: Layout {
    var columns: Int
    var spacing: CGFloat

    private func columnWidth(total: CGFloat) -> CGFloat {
        let gaps = spacing * CGFloat(max(columns - 1, 0))
        return max((total - gaps) / CGFloat(max(columns, 1)), 0)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        let colWidth = columnWidth(total: width)
        var height: CGFloat = 0
        var index = 0
        while index < subviews.count {
            var rowHeight: CGFloat = 0
            for offset in 0..<columns where index + offset < subviews.count {
                let size = subviews[index + offset]
                    .sizeThatFits(ProposedViewSize(width: colWidth, height: nil))
                rowHeight = max(rowHeight, size.height)
            }
            height += rowHeight + (index == 0 ? 0 : spacing)
            index += columns
        }
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        let colWidth = columnWidth(total: bounds.width)
        var y = bounds.minY
        var index = 0
        while index < subviews.count {
            var rowHeight: CGFloat = 0
            for offset in 0..<columns where index + offset < subviews.count {
                let size = subviews[index + offset]
                    .sizeThatFits(ProposedViewSize(width: colWidth, height: nil))
                rowHeight = max(rowHeight, size.height)
            }
            for offset in 0..<columns where index + offset < subviews.count {
                let x = bounds.minX + CGFloat(offset) * (colWidth + spacing)
                subviews[index + offset].place(
                    at: CGPoint(x: x, y: y),
                    proposal: ProposedViewSize(width: colWidth, height: rowHeight)
                )
            }
            y += rowHeight + spacing
            index += columns
        }
    }
}

struct P4Metric: View {
    let label: String
    let value: String
    var onDark = false
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(onDark ? Color.white.opacity(0.55) : Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
            Text(value)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(onDark ? Color.white : Theme.text)
                .fixedSize(horizontal: false, vertical: true)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// 两列键值网格，窄屏或超大字号时自动退回单列。
struct P4MetricGrid<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }

    var body: some View {
        let columns = typeSize >= .xxxLarge
            ? [GridItem(.flexible(), alignment: .leading)]
            : [GridItem(.flexible(), spacing: 12, alignment: .leading),
               GridItem(.flexible(), spacing: 12, alignment: .leading)]
        LazyVGrid(columns: columns, alignment: .leading, spacing: 14, content: content)
    }
}

/// 刷写进度环（P4 的圆环口径），中心显示百分比。
struct P4ProgressRing: View {
    let progress: Double
    var size: CGFloat = 46
    var body: some View {
        let clamped = min(max(progress, 0), 1)
        ZStack {
            Circle().stroke(Theme.line, lineWidth: 5)
            Circle()
                .trim(from: 0, to: clamped <= 0 ? 0.001 : clamped)
                .stroke(Theme.accent, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int((clamped * 100).rounded()))%")
                .font(.system(size: 11, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Theme.text)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("固件刷写进度")
        .accessibilityValue("\(Int((clamped * 100).rounded()))%")
    }
}

/// 英雄面板内的主按钮：白底深字，对应 P4 深色面板上的主操作。
struct P4HeroPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(enabled ? Theme.heroBottom : Color.white.opacity(0.45))
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 14).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .fill(enabled ? Color.white : Color.white.opacity(0.16)))
            .opacity(configuration.isPressed ? 0.92 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.985 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

/// 英雄面板内的次按钮：半透明白底 + 白字。
struct P4HeroSecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(Color.white.opacity(enabled ? 0.92 : 0.4))
            .frame(maxWidth: .infinity, minHeight: AppLayout.minimumHitSize)
            .padding(.horizontal, 12).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .fill(Color.white.opacity(configuration.isPressed && enabled ? 0.22 : 0.12)))
            .overlay(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.86 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

/// 发丝分割线：卡片内行与行之间的 P4 口径分隔。
struct P4Hairline: View {
    var body: some View {
        Rectangle().fill(Theme.line).frame(height: 1)
    }
}

// MARK: - Haptics
// 触觉生成器按需创建，调用点都位于主线程的视图/反馈回调。

/// 与视觉结果同一帧触发的触觉反馈；克制使用，只用于操作结果与破坏性确认。
@MainActor
enum AppHaptics {
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }

    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
}

/// iOS 16 起为进度百分比提供数字滚动过渡；旧系统保持纯文本更新。
struct NumericTextTransition: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.contentTransition(.numericText())
        } else {
            content
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(enabled ? Color.white : Theme.dim)
            .frame(maxWidth: .infinity, minHeight: AppLayout.minimumHitSize)
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .fill(enabled ? Theme.button.opacity(configuration.isPressed ? 0.88 : 1) : Theme.card2))
            .shadow(color: enabled ? Theme.button.opacity(0.22) : .clear,
                    radius: configuration.isPressed ? 4 : 10, x: 0, y: configuration.isPressed ? 1 : 4)
            .opacity(configuration.isPressed ? 0.94 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(enabled ? Theme.accent : Theme.dim)
            .frame(maxWidth: .infinity, minHeight: AppLayout.minimumHitSize)
            .padding(.horizontal, 12).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .fill(configuration.isPressed && enabled ? Theme.line.opacity(0.8) : Theme.soft))
            .opacity(configuration.isPressed ? 0.86 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct DestructiveButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(enabled ? Theme.err : Theme.dim)
            .frame(maxWidth: .infinity, minHeight: AppLayout.minimumHitSize)
            .padding(.horizontal, 12).padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .fill(enabled ? (configuration.isPressed ? Theme.err.opacity(0.18) : Theme.errBg) : Theme.card2))
            .overlay(RoundedRectangle(cornerRadius: Theme.controlRadius, style: .continuous)
                .stroke(enabled ? Theme.err.opacity(0.42) : Theme.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.9 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
            .contentShape(Rectangle())
    }
}

struct RowButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(configuration.isPressed ? Theme.card2.opacity(0.75) : Color.clear))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.72 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.99 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// 仅图标按钮（如删除）：保留 44pt 热区，同时给出按压底色与轻微缩放。
struct IconButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(!enabled ? 0.4 : (configuration.isPressed ? 0.62 : 1))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.9 : 1)
            .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(configuration.isPressed ? Theme.errBg : Color.clear))
            .contentShape(Rectangle())
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct StatusLabel: View {
    let text: String
    let symbol: String
    let color: Color
    var body: some View {
        Label(text, systemImage: symbol)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 11).padding(.vertical, 6)
            .background(Capsule().fill(color.opacity(0.10)))
            .overlay(Capsule().stroke(color.opacity(0.22), lineWidth: 1))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .combine)
    }
}

struct SheetSizing: ViewModifier {
    var fullHeight = false
    @ViewBuilder func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            if fullHeight {
                content.presentationDetents([.large]).presentationDragIndicator(.visible)
            } else {
                content.presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
            }
        } else {
            content
        }
    }
}

struct LogTailPositionKey: PreferenceKey {
    static let defaultValue: CGFloat = .greatestFiniteMagnitude
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ContentView(initialTab: .firmware)
                .preferredColorScheme(.light)
                .previewDevice(PreviewDevice(rawValue: "iPhone 13 Pro Max"))
                .previewDisplayName("build26 · 浅色固件")
            ContentView(initialTab: .switches)
                .preferredColorScheme(.dark)
                .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
                .previewDisplayName("build26 · 小屏开关")
            ContentView(initialTab: .firmware)
                .environment(\.dynamicTypeSize, .accessibility3)
                .previewDevice(PreviewDevice(rawValue: "iPhone 13 Pro Max"))
                .previewDisplayName("build26 · 辅助功能字号")
        }
    }
}
