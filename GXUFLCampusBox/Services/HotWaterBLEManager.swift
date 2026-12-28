import Foundation
import CoreBluetooth

/// KLCXKJ 水表的 CoreBluetooth 通道：只负责扫描、连接、分片写入和按换行收集文本回帧。
/// 帧校验、设备码核对、开关阀与结算全部在更上层完成。
final class HotWaterBLEManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    private static let serviceUUID = CBUUID(string: "0000FF00-0000-1000-8000-00805F9B34FB")
    private static let notifyUUID = CBUUID(string: "0000FF01-0000-1000-8000-00805F9B34FB")
    private static let writeUUID = CBUUID(string: "0000FF02-0000-1000-8000-00805F9B34FB")
    private static let chunkSize = 20

    private final class PendingCommand {
        let cmd: Int
        let chunks: [Data]
        var index = 0
        let continuation: CheckedContinuation<String, Error>
        var timer: DispatchWorkItem?

        init(cmd: Int, chunks: [Data], continuation: CheckedContinuation<String, Error>) {
            self.cmd = cmd
            self.chunks = chunks
            self.continuation = continuation
        }
    }

    private var central: CBCentralManager!
    private var discovered: [UUID: (peripheral: CBPeripheral, name: String, rssi: Int)] = [:]
    private var activePeripheral: CBPeripheral?
    private var notifyCharacteristic: CBCharacteristic?
    private var writeCharacteristic: CBCharacteristic?
    private var isReady = false
    private var rxBytes: [UInt8] = []

    private var stateWaiters: [CheckedContinuation<Void, Error>] = []
    private var scanContinuation: CheckedContinuation<[HotWaterCandidate], Error>?
    private var scanTimer: DispatchWorkItem?
    private var connectContinuation: CheckedContinuation<Void, Error>?
    private var connectTimer: DispatchWorkItem?
    private var pending: PendingCommand?

    var isAvailable: Bool { central.state == .poweredOn }
    var connectedId: UUID? { isReady ? activePeripheral?.identifier : nil }

    override init() {
        super.init()
        central = CBCentralManager(
            delegate: self,
            queue: .main,
            options: [CBCentralManagerOptionShowPowerAlertKey: false]
        )
    }

    // MARK: - State

    private func stateError() -> HotWaterError {
        switch central.state {
        case .poweredOn, .unknown:
            return HotWaterError("BLE_NOT_READY", "蓝牙正在初始化，请稍后再试")
        case .poweredOff:
            return HotWaterError("BLUETOOTH_OFF", "请打开 iPhone 蓝牙后再试")
        case .unauthorized:
            return HotWaterError("BLUETOOTH_DENIED", "未获得蓝牙权限，请到系统设置中允许“广外校园盒子”使用蓝牙")
        case .unsupported:
            return HotWaterError("BLUETOOTH_UNSUPPORTED", "此设备不支持低功耗蓝牙")
        case .resetting:
            return HotWaterError("BLUETOOTH_RESETTING", "蓝牙正在重置，请稍后再试")
        @unknown default:
            return HotWaterError("BLUETOOTH_NOT_READY", "蓝牙正在初始化，请稍后再试")
        }
    }

    private func ensurePoweredOn() async throws {
        if central.state == .poweredOn { return }
        if central.state != .unknown && central.state != .resetting {
            throw stateError()
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            if central.state == .poweredOn {
                continuation.resume()
            } else if central.state != .unknown && central.state != .resetting {
                continuation.resume(throwing: stateError())
            } else {
                stateWaiters.append(continuation)
            }
        }
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            let waiters = stateWaiters
            stateWaiters.removeAll()
            waiters.forEach { $0.resume() }
            return
        }
        guard central.state != .unknown, central.state != .resetting else { return }
        let error = stateError()
        let waiters = stateWaiters
        stateWaiters.removeAll()
        waiters.forEach { $0.resume(throwing: error) }
        failScan(error)
        failConnect(error)
        cancelPending(error)
        if let peripheral = activePeripheral {
            central.cancelPeripheralConnection(peripheral)
        }
        resetActive()
    }

    // MARK: - Scan

    func scan(durationMs: Int = 6800) async throws -> [HotWaterCandidate] {
        try await ensurePoweredOn()
        guard scanContinuation == nil else {
            throw HotWaterError("BLE_BUSY", "正在扫描附近的蓝牙设备，请稍候")
        }
        guard activePeripheral == nil || !isReady else {
            throw HotWaterError("BLE_ALREADY_CONNECTED", "蓝牙水表仍保持连接，请先刷新状态")
        }
        discovered.removeAll()
        central.stopScan()
        let duration = max(1500, min(12000, durationMs))
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HotWaterCandidate], Error>) in
            scanContinuation = continuation
            central.scanForPeripherals(
                withServices: nil,
                options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
            )
            let work = DispatchWorkItem { [weak self] in self?.finishScan() }
            scanTimer?.cancel()
            scanTimer = work
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(duration) / 1000.0, execute: work)
        }
    }

    private func finishScan() {
        guard let continuation = scanContinuation else { return }
        scanContinuation = nil
        scanTimer?.cancel()
        scanTimer = nil
        central.stopScan()
        func rank(_ rssi: Int) -> Int { rssi >= 127 ? -999 : rssi }
        let candidates = discovered.values
            .sorted { rank($0.rssi) > rank($1.rssi) }
            .map {
                HotWaterCandidate(
                    id: $0.peripheral.identifier,
                    name: $0.name,
                    rssi: $0.rssi
                )
            }
        continuation.resume(returning: candidates)
    }

    private func failScan(_ error: HotWaterError) {
        guard let continuation = scanContinuation else { return }
        scanContinuation = nil
        scanTimer?.cancel()
        scanTimer = nil
        central.stopScan()
        continuation.resume(throwing: error)
    }

    private func cancelScanIfNeeded() {
        failScan(HotWaterError("BLE_CANCELLED", "已取消扫描"))
    }

    // MARK: - Connect

    func connect(id: UUID) async throws {
        try await ensurePoweredOn()
        guard connectContinuation == nil, pending == nil else {
            throw HotWaterError("BLE_BUSY", "蓝牙操作正在进行，请稍候")
        }
        guard let item = discovered[id] else {
            throw HotWaterError("BLE_DEVICE_NOT_FOUND", "没有找到这个蓝牙设备，请重新扫描")
        }
        if let active = activePeripheral, active.identifier == id, isReady { return }
        if activePeripheral != nil {
            cancelPending(HotWaterError("BLE_DISCONNECTED", "已切换蓝牙设备"))
            central.cancelPeripheralConnection(activePeripheral!)
            resetActive()
        }
        cancelScanIfNeeded()
        let peripheral = item.peripheral
        activePeripheral = peripheral
        peripheral.delegate = self
        isReady = false
        rxBytes.removeAll()
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connectContinuation = continuation
            let work = DispatchWorkItem { [weak self, weak peripheral] in
                guard let self, let peripheral, self.connectContinuation != nil else { return }
                self.failConnect(HotWaterError("BLE_CONNECT_TIMEOUT", "连接水表超时，请靠近水表后重试"))
                self.central.cancelPeripheralConnection(peripheral)
                self.resetActive()
            }
            connectTimer?.cancel()
            connectTimer = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 12.0, execute: work)
            central.connect(peripheral, options: nil)
        }
    }

    private func finishConnect() {
        guard let continuation = connectContinuation else { return }
        connectContinuation = nil
        connectTimer?.cancel()
        connectTimer = nil
        continuation.resume()
    }

    private func failConnect(_ error: HotWaterError) {
        guard let continuation = connectContinuation else { return }
        connectContinuation = nil
        connectTimer?.cancel()
        connectTimer = nil
        continuation.resume(throwing: error)
    }

    private func failConnectAndReset(_ error: HotWaterError) {
        if let peripheral = activePeripheral {
            central.cancelPeripheralConnection(peripheral)
        }
        resetActive()
        failConnect(error)
    }

    private func resetActive() {
        activePeripheral = nil
        notifyCharacteristic = nil
        writeCharacteristic = nil
        isReady = false
        rxBytes.removeAll()
    }

    func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let advertisedName = advertisementData[CBAdvertisementDataLocalNameKey] as? String ?? ""
        let rawName = peripheral.name?.isEmpty == false ? peripheral.name! : advertisedName
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.uppercased().hasPrefix("KLCXKJ") else { return }
        discovered[peripheral.identifier] = (peripheral, name, RSSI.intValue)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        guard peripheral == activePeripheral else { return }
        peripheral.delegate = self
        peripheral.discoverServices([Self.serviceUUID])
    }

    func centralManager(
        _ central: CBCentralManager,
        didFailToConnect peripheral: CBPeripheral,
        error: Error?
    ) {
        guard peripheral == activePeripheral else { return }
        resetActive()
        failConnect(HotWaterError(
            "BLE_CONNECT_FAILED",
            "连接水表失败：\(error?.localizedDescription ?? "未知错误")"
        ))
    }

    func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        error: Error?
    ) {
        guard peripheral == activePeripheral else { return }
        resetActive()
        failConnect(HotWaterError("BLE_DISCONNECTED", "连接水表时被断开，请重试"))
        cancelPending(HotWaterError("BLE_DISCONNECTED", "蓝牙水表连接已断开，请重新连接"))
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard peripheral == activePeripheral else { return }
        if let error {
            failConnectAndReset(HotWaterError(
                "BLE_SERVICE_FAILED",
                "发现水表服务失败：\(error.localizedDescription)"
            ))
            return
        }
        guard let service = peripheral.services?.first(where: { $0.uuid == Self.serviceUUID }) else {
            failConnectAndReset(HotWaterError(
                "BLE_SERVICE_MISSING",
                "这个蓝牙设备没有 KLCXKJ 水表服务（FF00）"
            ))
            return
        }
        peripheral.discoverCharacteristics([Self.notifyUUID, Self.writeUUID], for: service)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didDiscoverCharacteristicsFor service: CBService,
        error: Error?
    ) {
        guard peripheral == activePeripheral else { return }
        if let error {
            failConnectAndReset(HotWaterError(
                "BLE_CHARACTERISTIC_FAILED",
                "读取水表特征失败：\(error.localizedDescription)"
            ))
            return
        }
        guard let characteristics = service.characteristics,
              let notify = characteristics.first(where: { $0.uuid == Self.notifyUUID }),
              let write = characteristics.first(where: { $0.uuid == Self.writeUUID }) else {
            failConnectAndReset(HotWaterError(
                "BLE_CHARACTERISTIC_MISSING",
                "水表缺少 FF01 通知或 FF02 写入特征"
            ))
            return
        }
        notifyCharacteristic = notify
        writeCharacteristic = write
        peripheral.setNotifyValue(true, for: notify)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateNotificationStateFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard peripheral == activePeripheral, characteristic.uuid == Self.notifyUUID else { return }
        if let error {
            failConnectAndReset(HotWaterError(
                "BLE_NOTIFY_FAILED",
                "开启水表通知失败：\(error.localizedDescription)"
            ))
            return
        }
        guard characteristic.isNotifying else {
            failConnectAndReset(HotWaterError("BLE_NOTIFY_FAILED", "水表没有接受通知订阅"))
            return
        }
        isReady = true
        finishConnect()
    }

    // MARK: - Send / receive

    func send(cmd: Int, wire: String, timeoutMs: Int = 5000) async throws -> String {
        guard pending == nil, connectContinuation == nil else {
            throw HotWaterError("BLE_BUSY", "上一条蓝牙命令还在等待回执")
        }
        guard isReady else {
            throw HotWaterError("BLE_NOT_CONNECTED", "尚未连接蓝牙水表，请先连接并刷新")
        }
        guard (0...255).contains(cmd),
              let data = wire.data(using: .ascii),
              data.count >= 8,
              data.count <= 1024 else {
            throw HotWaterError("BLE_BAD_COMMAND", "蓝牙帧内容无效")
        }
        var chunks: [Data] = []
        var offset = 0
        while offset < data.count {
            let end = min(offset + Self.chunkSize, data.count)
            chunks.append(data.subdata(in: offset..<end))
            offset = end
        }
        let timeout = max(800, min(15000, timeoutMs))
        return try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            let command = PendingCommand(cmd: cmd, chunks: chunks, continuation: continuation)
            let work = DispatchWorkItem { [weak self, weak command] in
                guard let self, let command, self.pending === command else { return }
                self.finishPending(
                    command,
                    .failure(HotWaterError("BLE_TIMEOUT", "等待水表回执超时，请重试"))
                )
            }
            command.timer = work
            pending = command
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(timeout) / 1000.0, execute: work)
            writeNextChunk(for: command)
        }
    }

    private func writeNextChunk(for command: PendingCommand) {
        guard pending === command else { return }
        guard let peripheral = activePeripheral, let write = writeCharacteristic else {
            finishPending(
                command,
                .failure(HotWaterError("BLE_DISCONNECTED", "蓝牙水表已断开"))
            )
            return
        }
        guard command.index < command.chunks.count else { return }
        peripheral.writeValue(command.chunks[command.index], for: write, type: .withResponse)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didWriteValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard peripheral == activePeripheral,
              characteristic.uuid == Self.writeUUID,
              let command = pending else { return }
        if let error {
            finishPending(
                command,
                .failure(HotWaterError(
                    "BLE_WRITE_FAILED",
                    "写入水表失败：\(error.localizedDescription)"
                ))
            )
            return
        }
        command.index += 1
        writeNextChunk(for: command)
    }

    func peripheral(
        _ peripheral: CBPeripheral,
        didUpdateValueFor characteristic: CBCharacteristic,
        error: Error?
    ) {
        guard peripheral == activePeripheral, characteristic.uuid == Self.notifyUUID else { return }
        if let error {
            if let command = pending {
                finishPending(
                    command,
                    .failure(HotWaterError(
                        "BLE_NOTIFY_ERROR",
                        "读取水表回传失败：\(error.localizedDescription)"
                    ))
                )
            }
            return
        }
        guard let value = characteristic.value, !value.isEmpty else { return }
        rxBytes.append(contentsOf: [UInt8](value))
        if rxBytes.count > 4096 {
            rxBytes.removeAll()
            if let command = pending {
                finishPending(
                    command,
                    .failure(HotWaterError("BLE_BAD_FRAME", "水表回帧过长"))
                )
            }
            return
        }
        drainFrames()
    }

    private func drainFrames() {
        while let newline = rxBytes.firstIndex(of: 0x0A) {
            let lineBytes = Array(rxBytes[..<newline])
            rxBytes.removeFirst(newline + 1)
            guard let text = String(bytes: lineBytes, encoding: .ascii) else { continue }
            handleFrame(text.trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }

    private func commandByte(in line: String) -> Int? {
        var hex = line.trimmingCharacters(in: .whitespacesAndNewlines)
        if hex.hasPrefix("#") { hex.removeFirst() }
        guard hex.count >= 10 else { return nil }
        let start = hex.index(hex.startIndex, offsetBy: 8)
        let end = hex.index(start, offsetBy: 2)
        return Int(hex[start..<end], radix: 16)
    }

    private func handleFrame(_ line: String) {
        guard let command = pending, let cmd = commandByte(in: line), cmd == command.cmd else { return }
        finishPending(command, .success(line))
    }

    private func finishPending(_ command: PendingCommand, _ result: Result<String, Error>) {
        guard pending === command else { return }
        pending = nil
        command.timer?.cancel()
        command.timer = nil
        switch result {
        case .success(let line):
            command.continuation.resume(returning: line)
        case .failure(let error):
            command.continuation.resume(throwing: error)
        }
    }

    private func cancelPending(_ error: HotWaterError) {
        guard let command = pending else { return }
        finishPending(command, .failure(error))
    }

    // MARK: - Disconnect

    func disconnect() {
        cancelScanIfNeeded()
        failConnect(HotWaterError("BLE_CANCELLED", "已取消连接"))
        cancelPending(HotWaterError("BLE_CANCELLED", "蓝牙操作已取消"))
        if let peripheral = activePeripheral {
            central.cancelPeripheralConnection(peripheral)
        }
        resetActive()
    }
}
