//
//  ContentView+Overview.swift
//  Xiaote Box 2.0
//
//  总览页：照 P4 固件 dashboard 的排布 —— 车辆主视觉 / 三栏状态 / 蓝色仪表卡 /
//  快捷控制磁贴 / 实时数据表。数据全部来自盒子主动推送（见 Core/XTTelemetry.swift）。
//
//  这一页只读：开关的读写仍然在「开关」页，避免两套写入口互相打架。
//

import SwiftUI
import Foundation
import UIKit

extension ContentView {

    struct OverviewTile: Identifiable {
        let id: String
        let title: String
        let icon: String
        let hint: String
    }

    // MARK: - 总览

    var overviewSection: some View {
        ScrollView {
            VStack(spacing: 18) {
                overviewCarBanner
                if ble.state != .ready {
                    overviewConnectHint
                }
                overviewStrip
                overviewSpeedCard
                P4SectionLabel(text: "快捷控制")
                overviewQuickTiles
                overviewDataCard
                overviewNoteCard
            }
            .padding(.horizontal, AppLayout.pageInset)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
    }

    // MARK: - 车辆主视觉

    private var overviewCarBanner: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if let ui = UIImage(named: "car") {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                } else {
                    LinearGradient(colors: [Theme.card2, Theme.card],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 190)
            .clipped()

            LinearGradient(colors: [Color.black.opacity(0.42), Color.black.opacity(0.02)],
                           startPoint: .top, endPoint: .center)
                .frame(height: 120)
                .frame(maxWidth: .infinity)

            HStack(alignment: .center, spacing: 8) {
                P4HeroKicker(text: "小特盒子 · 车辆总览")
                Spacer(minLength: 8)
                overviewStatusPill
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        }
        .frame(height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Theme.line, lineWidth: 1)
        )
        .accessibilityElement(children: .contain)
    }

    private var overviewStatusPill: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(ble.state == .ready ? Theme.ok : Color.white.opacity(0.55))
                .frame(width: 6, height: 6)
            Text(overviewPillText)
                .font(.system(size: 11, weight: .semibold))
                .fixedSize()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Color.white.opacity(0.92)))
        .foregroundStyle(Color.black.opacity(0.72))
        .accessibilityLabel("连接状态 \(overviewPillText)")
    }

    private var overviewPillText: String {
        switch ble.state {
        case .ready: return "已连接"
        case .scanning: return "搜索中"
        case .connecting, .discovering: return "连接中"
        case .bluetoothOff: return "蓝牙未开"
        case .unauthorized: return "无蓝牙权限"
        case .unsupported: return "不支持 BLE"
        default: return "未连接"
        }
    }

    private var overviewConnectHint: some View {
        Button {
            tab = .link
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "dot.radiowaves.left.and.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                Text("还没连上盒子，去「连接」页扫描")
                    .font(.footnote)
                    .foregroundStyle(Theme.textBody)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Theme.dim)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: AppLayout.minimumHitSize)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.soft))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("overview.connectHint")
    }

    // MARK: - 三栏状态（P4 的 field row）

    private var overviewStrip: some View {
        HStack(spacing: 0) {
            overviewStripItem("当前档位", tlm.hasGear ? tlm.gear : "—", emphasized: true)
            Rectangle().fill(Theme.line).frame(width: 1, height: 30)
            overviewStripItem("车外温度", "—")
            Rectangle().fill(Theme.line).frame(width: 1, height: 30)
            overviewStripItem("电池均温", "—")
        }
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }

    private func overviewStripItem(_ label: String, _ value: String, emphasized: Bool = false) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: emphasized ? 22 : 17, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Theme.text)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Theme.dim)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 蓝色仪表卡

    private var overviewSpeedCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "speedometer")
                    .font(.system(size: 14, weight: .semibold))
                Text("驾驶仪表")
                    .font(.system(size: 14, weight: .semibold))
                Spacer(minLength: 8)
                Text(tlm.hasMotion ? "\(tlm.soc)%" : "—")
                    .font(.system(size: 13, weight: .semibold))
                    .monospacedDigit()
            }
            .foregroundStyle(Color.white)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(tlm.hasMotion ? "\(tlm.speed)" : "—")
                    .font(.system(size: 46, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(Color.white)
                Text("km/h")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.72))
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(tlm.hasGear ? tlm.gear : "—")
                        .font(.system(size: 26, weight: .heavy, design: .rounded))
                        .foregroundStyle(Color.white)
                    Text("档位")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.66))
                }
            }

            overviewBatteryBar

            HStack(spacing: 16) {
                overviewSpeedMetric("驱动", tlm.hasMotion ? "\(tlm.power)%" : "—")
                overviewSpeedMetric("回收", tlm.hasMotion ? "\(tlm.regen)%" : "—")
                overviewSpeedMetric("限速", tlm.hasGear && tlm.speedLimit > 0 ? "\(tlm.speedLimit)" : "—")
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(colors: [Theme.accent, Theme.accent.opacity(0.72)],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
        )
        .accessibilityElement(children: .contain)
    }

    private var overviewBatteryBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.22))
                Capsule()
                    .fill(Color.white.opacity(0.9))
                    .frame(width: max(6, geo.size.width * CGFloat(tlm.soc) / 100))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }

    private func overviewSpeedMetric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color.white)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.66))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 快捷控制（只读入口，写操作在开关页）

    private var overviewTileItems: [OverviewTile] {
        [
            OverviewTile(id: "highBeam", title: "远光爆闪", icon: "lightbulb.fill", hint: "开关页可调"),
            OverviewTile(id: "rearFog", title: "后雾灯爆闪", icon: "cloud.fog.fill", hint: "开关页可调"),
            OverviewTile(id: "popDoor", title: "弹开车门", icon: "rectangle.portrait.and.arrow.right", hint: "开关页可调"),
            OverviewTile(id: "batteryHeat", title: "电池加热", icon: "bolt.fill", hint: "开关页可调")
        ]
    }

    private var overviewQuickTiles: some View {
        P4TileGrid(items: overviewTileItems) { item in
            Button {
                tab = .switches
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: item.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.accent)
                    Text(item.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.text)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(item.hint)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.dim)
                }
                .frame(maxWidth: .infinity, minHeight: AppLayout.minimumHitSize, alignment: .topLeading)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.card))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Theme.line, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("overview.tile.\(item.id)")
        }
    }

    // MARK: - 实时数据表

    private var overviewDataCard: some View {
        Card(title: "实时数据", badge: tlm.hasAny ? "盒子推送" : "等待数据") {
            P4MetricGrid {
                P4Metric(label: "电量 SOC", value: tlm.hasMotion ? "\(tlm.soc)%" : "—")
                P4Metric(label: "驱动功率", value: tlm.hasMotion ? "\(tlm.power)%" : "—")
                P4Metric(label: "能量回收", value: tlm.hasMotion ? "\(tlm.regen)%" : "—")
                P4Metric(label: "限速", value: tlm.hasGear && tlm.speedLimit > 0 ? "\(tlm.speedLimit)" : "—")
                P4Metric(label: "总里程", value: tlm.hasMileage ? "\(tlm.mileage.formatted()) \(tlm.mileageUnit)" : "—")
                P4Metric(label: "方向盘", value: tlm.hasGear ? "\(tlm.steering)" : "—")
                P4Metric(label: "自动转向", value: tlm.hasGear ? (tlm.autoSteer ? "开启" : "关闭") : "—")
                P4Metric(label: "领航模式", value: tlm.hasGear ? (tlm.pilotMode ? "开启" : "关闭") : "—")
                P4Metric(label: "充电", value: tlm.hasPack ? (tlm.charging ? "充电中" : "未充电") : "—")
                P4Metric(label: "电池加热", value: tlm.hasPack ? (tlm.batteryHeating ? "开启" : "关闭") : "—")
                P4Metric(label: "座椅按摩", value: tlm.hasSeat ? (tlm.seatMassage ? "开启" : "关闭") : "—")
                P4Metric(label: "车型", value: tlm.carModel > 0 ? "#\(tlm.carModel)" : "—")
            }
        }
    }

    private var overviewNoteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("数据说明")
                .font(.system(size: 12, weight: .semibold))
                .tracking(0.8)
                .foregroundStyle(Theme.dim)
            Text("车辆数据由盒子连上后主动推送（约 10Hz），不需要订阅或轮询，所以这一页在熄火状态下也是空的。")
                .font(.footnote)
                .foregroundStyle(Theme.textBody)
                .fixedSize(horizontal: false, vertical: true)
            Text("盒子不上报任何温度，车外温度与电池均温只能是 —；这是固件没有的字段，不是没做完。")
                .font(.footnote)
                .foregroundStyle(Theme.textBody)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.soft))
    }

    // MARK: - 便捷取数

    private var tlm: XTTelemetry { engine.telemetry }
}