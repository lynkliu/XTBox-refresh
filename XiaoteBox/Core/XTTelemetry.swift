//
//  XTTelemetry.swift
//  Xiaote Box 2.0
//
//  盒子主动推送的车辆数据。不需要订阅、不需要轮询：连上之后盒子以约 10Hz 自己发，
//  字段偏移来自 com.xiaote.box 1.7.6 的 dashboard 分包（pages/dashboard）。
//
//   0xA0/0  [0..3] 总里程（32 位大端）  [6] 单位（1 = km，其它 = miles）
//   0xA1/0  [0..1] 车速（大端 km/h）    [4] 电量 SOC   [6] 驱动功率（×5 %）  [8] 回收（×5 %）
//   0xA3/0  [0] 档位（1 P / 2 R / 3 N / 4 D）  [7] 位域 bit0 自动转向 · bit5 领航
//           [8] 限速  [12] 方向盘位置  [13] 车型编号
//   0xA6/0  [0] >1 表示正在充电  [3] 电池加热
//   0xA7/0  [10] 主驾座椅按摩
//   0x90/4  [0] == 1 表示链路已建立
//
//  注意：盒子不上报任何温度。全包检索 temperature / 温度 无有效字段，
//  所以界面上的「车外温度 / 电池均温」只能是 —，这不是没做完。
//

import Foundation

struct XTTelemetry: Equatable {

    var speed: Int = 0
    var gear: String = "P"
    var soc: Int = 0
    var power: Int = 0            // 0…100 %
    var regen: Int = 0            // 0…100 %
    var speedLimit: Int = 0
    var carModel: Int = 0
    var steering: Int = 0
    var pilotMode: Bool = false
    var autoSteer: Bool = false
    var mileage: Int = 0
    var mileageUnit: String = "km"
    var charging: Bool = false
    var batteryHeating: Bool = false
    var seatMassage: Bool = false

    // 各字段是否已经收到过：没收到就显示 —，而不是假装是 0
    private(set) var hasMotion = false      // 0xA1
    private(set) var hasGear = false        // 0xA3
    private(set) var hasMileage = false     // 0xA0
    private(set) var hasPack = false        // 0xA6
    private(set) var hasSeat = false        // 0xA7

    var hasAny: Bool { hasMotion || hasGear || hasMileage || hasPack }

    mutating func apply(cmd: UInt8, sub: UInt8, payload: [UInt8]) {
        func byte(_ i: Int) -> UInt8 {
            (i >= 0 && i < payload.count) ? payload[i] : 0
        }

        switch (cmd, sub) {
        case (0xA1, 0):
            speed = (Int(byte(0)) << 8) | Int(byte(1))
            soc = min(max(Int(byte(4)), 0), 100)
            power = min(Int(byte(6)) * 5, 100)
            regen = min(Int(byte(8)) * 5, 100)
            hasMotion = true

        case (0xA3, 0):
            switch byte(0) {
            case 1: gear = "P"
            case 2: gear = "R"
            case 3: gear = "N"
            case 4: gear = "D"
            default: gear = "—"
            }
            let bits = byte(7)
            autoSteer = (bits & 0b0000_0001) == 1
            pilotMode = ((bits >> 5) & 1) == 1
            speedLimit = Int(byte(8))
            steering = Int(byte(12))
            carModel = Int(byte(13))
            hasGear = true

        case (0xA0, 0):
            mileage = (Int(byte(0)) << 24) | (Int(byte(1)) << 16) | (Int(byte(2)) << 8) | Int(byte(3))
            mileageUnit = byte(6) == 1 ? "km" : "mi"
            hasMileage = true

        case (0xA6, 0):
            charging = byte(0) > 1
            batteryHeating = byte(3) != 0
            hasPack = true

        case (0xA7, 0):
            seatMassage = byte(10) == 1
            hasSeat = true

        default:
            break
        }
    }

    /// 断开连接后清空，避免界面继续显示上一次的数字。
    mutating func reset() {
        self = XTTelemetry()
    }
}

/// 从蓝牙层往业务层递的原始帧（蓝牙层不做业务判断，只搬运）
struct XTInboundFrame {
    let cmd: UInt8
    let sub: UInt8
    let payload: [UInt8]
}