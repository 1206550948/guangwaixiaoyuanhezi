import Foundation

enum HotWaterBLECommand {
    static let rateOrder = 0x21
    static let closeValve = 0x22
    static let queryState = 0x23
    static let collectUsage = 0x85
    static let writebackSettlement = 0x86
}

struct HotWaterBLEFrame: Equatable {
    let cmd: Int
    let frameType: Int
    let payload: [UInt8]
    let raw: [UInt8]

    var payloadHex: String {
        HotWaterBLEProtocol.hex(payload).uppercased()
    }
}

/// KLCXKJ-Water 公寓水控 BLE 文本帧协议，与旧版已抓包验证的 `bleProtocol.ts` 一致。
enum HotWaterBLEProtocol {
    static func hex(_ bytes: [UInt8]) -> String {
        bytes.map { String(format: "%02x", $0) }.joined()
    }

    static func bytes(fromHex raw: String) throws -> [UInt8] {
        let hex = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !hex.isEmpty,
              hex.count % 2 == 0,
              hex.range(of: "^[0-9a-fA-F]+$", options: .regularExpression) != nil else {
            throw HotWaterError("BLE_BAD_FRAME", "水表帧不是有效的 HEX 数据")
        }
        var result: [UInt8] = []
        result.reserveCapacity(hex.count / 2)
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2)
            guard let byte = UInt8(hex[index..<next], radix: 16) else {
                throw HotWaterError("BLE_BAD_FRAME", "水表帧不是有效的 HEX 数据")
            }
            result.append(byte)
            index = next
        }
        return result
    }

    static func buildFrame(cmd: Int, data: [UInt8] = []) throws -> [UInt8] {
        guard (0...255).contains(cmd) else {
            throw HotWaterError("BLE_BAD_COMMAND", "蓝牙命令号无效")
        }
        guard data.count <= 252 else {
            throw HotWaterError("BLE_TOO_LONG", "单条蓝牙命令过长")
        }
        // 官方 App 对无参数命令仍下发一个 0x00 字节，必须与真实抓包保持一致。
        let payload = data.isEmpty ? [UInt8(0x00)] : data
        var frame: [UInt8] = [
            0x60, 0x00, UInt8(payload.count + 3), 0x80, UInt8(cmd), 0x00
        ]
        frame.append(contentsOf: payload)
        let checksum = (0x80 + cmd + payload.reduce(0) { $0 + Int($1) }) & 0xFF
        frame.append(UInt8(checksum))
        frame.append(0x16)
        return frame
    }

    static func encodeRequest(cmd: Int, dataHex: String = "") throws -> String {
        let data = dataHex.isEmpty ? [] : try bytes(fromHex: dataHex)
        return "#\(hex(try buildFrame(cmd: cmd, data: data)).uppercased())\n"
    }

    static func parseResponse(_ line: String) throws -> HotWaterBLEFrame {
        var hex = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        let raw = try bytes(fromHex: hex)
        guard raw.count >= 8 else {
            throw HotWaterError("BLE_BAD_FRAME", "水表回帧过短")
        }
        guard raw[0] == 0x60, raw[1] == 0x00, raw[raw.count - 1] == 0x16 else {
            throw HotWaterError("BLE_BAD_FRAME", "水表回帧头尾标识不符")
        }
        let lengthByte = Int(raw[2])
        guard raw.count == lengthByte + 5 else {
            throw HotWaterError("BLE_BAD_FRAME", "水表回帧长度字段不符")
        }
        let dataLength = lengthByte - 3
        guard dataLength >= 0 else {
            throw HotWaterError("BLE_BAD_FRAME", "水表回帧长度无效")
        }
        var sum = 0
        for index in 3..<(6 + dataLength) {
            sum += Int(raw[index])
        }
        guard (sum & 0xFF) == Int(raw[6 + dataLength]) else {
            throw HotWaterError("BLE_BAD_CHECKSUM", "水表回帧校验和错误")
        }
        return HotWaterBLEFrame(
            cmd: Int(raw[4]),
            frameType: Int(raw[3]),
            payload: Array(raw[6..<(6 + dataLength)]),
            raw: raw
        )
    }

    static func isSuccessPayload(_ payload: [UInt8]) -> Bool {
        payload.first == 0x80
    }

    private static func u32BE(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        (UInt32(bytes[offset]) << 24)
            | (UInt32(bytes[offset + 1]) << 16)
            | (UInt32(bytes[offset + 2]) << 8)
            | UInt32(bytes[offset + 3])
    }

    static func parseMeterState(_ payload: [UInt8]) throws -> HotWaterMeterState {
        guard payload.count >= 31 else {
            throw HotWaterError("BLE_BAD_STATE", "水表状态应答过短")
        }
        guard isSuccessPayload(payload) else {
            throw HotWaterError("BLE_DEVICE_REJECTED", "水表拒绝状态查询")
        }
        return HotWaterMeterState(
            protocolType: String(format: "%02X", payload[19]),
            randomNumber: hex(Array(payload[24..<28])).uppercased(),
            state: Int(payload[28]),
            deviceType: Int(payload[29]),
            a1: Int(payload[30]),
            accountId: Int(u32BE(payload, 9)),
            deviceSn: hex(Array(payload[13..<19])).uppercased()
        )
    }

    static func parseCollectedUsage(_ payload: [UInt8]) throws -> HotWaterCollectedUsage {
        guard payload.count >= 32 else {
            throw HotWaterError("BLE_BAD_COLLECT", "水表用水记录过短")
        }
        guard isSuccessPayload(payload) else {
            throw HotWaterError("BLE_DEVICE_REJECTED", "水表没有可采集的用水记录")
        }
        let signed = Int(Int32(bitPattern: u32BE(payload, 28)))
        return HotWaterCollectedUsage(
            accountId: Int(u32BE(payload, 15)),
            amount: Swift.abs(signed),
            xfData: hex(payload).lowercased()
        )
    }

    static func valveStateLabel(_ state: Int, ownSession: Bool) -> String {
        switch state {
        case 0: return "空闲，可开热水"
        case 1: return ownSession ? "正在用水（已开阀）" : "其他账号正在使用"
        case 2: return "设备处于不可中断状态"
        case 3: return "已关阀，有用水记录待结算"
        case 5: return "设备处于受控模式"
        default: return "未知状态（\(state)）"
        }
    }
}
