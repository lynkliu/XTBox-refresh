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
    // P4-CAN 设计令牌：浅色 #f3f6fa 底 / 白色面板 / #176bfa 主色；深色 #0d121b 底 / #191f2b 面板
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

    static let bg = adaptive(0xF3F6FA, 0x0D121B)
    static let card = adaptive(0xFFFFFF, 0x191F2B)
    static let card2 = adaptive(0xEDF1F6, 0x222A38)
    static let line = adaptive(0xE9EDF3, 0x2B3547, highLight: 0x9BA7B9, highDark: 0x8A9AB5)
    static let text = adaptive(0x131C2B, 0xF4F7FC, highLight: 0x000000, highDark: 0xFFFFFF)
    static let textBody = adaptive(0x2B3A50, 0xD6DEEA, highLight: 0x000000, highDark: 0xFFFFFF)
    static let dim = adaptive(0x6D7B91, 0x9AA9BF, highLight: 0x45536B, highDark: 0xCBD5E1)
    static let accent = adaptive(0x176BFA, 0x4C8DFF, highLight: 0x0B4FD1, highDark: 0x9CC2FF)
    static let button = Color(red: 23 / 255, green: 107 / 255, blue: 250 / 255)
    static let soft = adaptive(0xEAF2FF, 0x17243C)
    static let ok = adaptive(0x0CAD79, 0x35D39A)
    static let okBg = adaptive(0xE8F8F1, 0x10261F)
    static let warn = adaptive(0xEC852E, 0xF2A45C)
    static let warnBg = adaptive(0xFDF1E5, 0x2A1F12)
    static let err = adaptive(0xE2454D, 0xFF7A80)
    static let errBg = adaptive(0xFDECEE, 0x2B1619)
    static let purple = adaptive(0x8563ED, 0xA98CFF)
    /// P4 panelHero：浅色模式下也保持深色面板，深色模式再压暗一档。
    static let heroTop = adaptive(0x1A2634, 0x1C2431)
    static let heroBottom = adaptive(0x0E1520, 0x0B1017)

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
