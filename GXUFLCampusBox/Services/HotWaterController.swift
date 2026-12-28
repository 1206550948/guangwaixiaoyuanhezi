import Foundation
import Observation

@MainActor
@Observable
final class HotWaterModel {
    var session: HotWaterSession?
    var device: HotWaterBleDevice?
    var meter: HotWaterMeterState?
    var bleConnected = false
    var connectedCandidate: HotWaterCandidate?
    var candidates: [HotWaterCandidate] = []
    var excludedCandidates: [UUID: String] = [:]
    var selectedCandidateId: UUID?
    var pairingCandidateId: UUID?
    var activeOrderNo = ""
    var action: HotWaterAction?
    var errorMessage = ""
    var noticeMessage = ""
    var progressMessage = ""
    var cooldown = 0
    var isEditingDevice = true
    var pendingStart: HotWaterPendingStart?
    var pendingSettlement: HotWaterPendingSettlement?

    // 首次打开面板或刷新热水时才创建 CBCentralManager，避免 App 启动就弹蓝牙授权。
    @ObservationIgnored private lazy var ble = HotWaterBLEManager()
    @ObservationIgnored private let cloud = HotWaterCloudService()
    @ObservationIgnored private var cooldownTask: Task<Void, Never>?

    init() {
        session = HotWaterStore.loadSession()
        pendingStart = HotWaterStore.loadPendingStart()
        pendingSettlement = HotWaterStore.loadPendingSettlement()
        isEditingDevice = (session?.snCode.isEmpty ?? true)
    }

    // MARK: - 派生状态

    var loggedIn: Bool {
        guard let session else { return false }
        return session.isValid && !session.authCode.isEmpty
    }
    var hasDevice: Bool { !(session?.snCode.isEmpty ?? true) }
    var busy: Bool { action != nil }

    var ownActiveSession: Bool {
        guard let session, let meter else { return false }
        return meter.state == 1 && meter.accountId == session.accountId
    }

    var busyByOther: Bool {
        guard let session, let meter else { return false }
        return meter.state == 1 && meter.accountId != session.accountId && meter.accountId != 0
    }

    var canOpen: Bool {
        loggedIn && hasDevice && bleConnected && device != nil
            && meter?.state == 0 && pendingStart == nil && !busy
    }

    var canClose: Bool {
        loggedIn && hasDevice && bleConnected && ownActiveSession && !busy
    }

    var canRetrySettle: Bool {
        guard let session, bleConnected, let meter else { return false }
        return meter.state == 3 && meter.deviceSn == session.snCode && !busy
    }

    var maskedPhone: String {
        HotWaterCode.maskPhone(session?.telephone ?? "")
    }

    var maskedSnTail: String {
        guard let sn = session?.snCode, !sn.isEmpty else { return "----" }
        return String(sn.suffix(4))
    }

    var deviceLabel: String {
        device?.deviceName ?? "已绑定热水器"
    }

    var deviceLocation: String {
        if let label = device?.locationLabel, !label.isEmpty { return label }
        return hasDevice ? "设备码尾号 \(maskedSnTail)" : "位置待刷新"
    }

    var balanceText: String {
        guard let balance = device?.balanceYuan else { return "¥ --" }
        return String(format: "¥ %.2f", balance)
    }

    var statusLabel: String {
        if let session, let meter {
            return HotWaterBLEProtocol.valveStateLabel(
                meter.state,
                ownSession: meter.accountId == session.accountId
            )
        }
        if !hasDevice { return "尚未配对水表，扫描附近蓝牙后点选自己的水表" }
        if !candidates.isEmpty { return "尚未连接，请从下方列表点选你的水表" }
        return "尚未刷新，点下方按钮扫描连接"
    }

    var controlHint: String {
        if action == .open || action == .close || action == .settle {
            return "正在通过蓝牙与水表通信，请保持手机靠近水表，不要重复点击。"
        }
        if action == .pair {
            return "正在连接水表并核对设备码，请保持手机靠近水表。"
        }
        if !hasDevice {
            return "在「配对热水器」里点“扫描附近水表”，直接点选你的水表即可配对；手动输入设备码只是可选的备用方式。"
        }
        if !bleConnected {
            return "点“扫描附近水表”查看列表，再点选自己的水表；也可以直接点“连接水表并刷新”。"
        }
        if busyByOther { return "设备正被他人占用，暂时不能操作。" }
        if ownActiveSession { return "水表已确认开阀并正在用水，离开前请务必点“关热水”。" }
        if meter?.state == 3 { return "水表已关阀但还有用水记录待结算，请点“补完成用水结算”。" }
        if meter?.state == 0 { return "水表空闲。开热水前会二次确认；开阀需要云端预扣，关阀直接走蓝牙。" }
        return "状态待确认，可点“连接水表并刷新”重试。"
    }

    // MARK: - 登录与绑定

    func clearMessages() {
        errorMessage = ""
        noticeMessage = ""
        progressMessage = ""
    }

    func sendSMSCode(telephone: String) async {
        guard !busy else { return }
        clearMessages()
        action = .sms
        defer { action = nil }
        do {
            try await cloud.sendSMSCode(telephone: telephone)
            noticeMessage = "验证码已发送，请查看手机短信"
            startCooldown()
        } catch {
            handleError(error)
        }
    }

    @discardableResult
    func login(
        telephone: String,
        mode: HotWaterLoginMode,
        password: String,
        smsCode: String
    ) async -> Bool {
        guard !busy else { return false }
        clearMessages()
        let previous = session
        action = .login
        do {
            let next: HotWaterSession
            switch mode {
            case .password:
                next = try await cloud.loginByPassword(
                    telephone: telephone,
                    password: password,
                    previous: previous
                )
            case .sms:
                next = try await cloud.loginBySMS(
                    telephone: telephone,
                    code: smsCode,
                    previous: previous
                )
            }
            session = next
            HotWaterStore.saveSession(next)
            stopCooldown()
            isEditingDevice = next.snCode.isEmpty
            noticeMessage = "登录成功"
            action = nil
            if hasDevice { await refresh(silent: true) }
            return true
        } catch {
            action = nil
            handleError(error)
            return false
        }
    }

    func bind(rawCode: String) async {
        guard !busy, let previous = session else { return }
        clearMessages()
        guard let code = HotWaterCode.parseDeviceCode(rawCode) else {
            errorMessage = "设备码格式无效：请输入 12 位十六进制设备码，或粘贴水表二维码内容"
            return
        }
        var next = previous
        next.snCode = code
        action = .bind
        progressMessage = "正在校验设备码并读取云端设备资料…"
        do {
            let fetched = try await cloud.fetchAccount(session: next)
            HotWaterStore.saveSession(next)
            session = next
            device = fetched
            isEditingDevice = false
            noticeMessage = "设备绑定成功，正在连接蓝牙水表…"
            action = nil
            await refresh(silent: true)
        } catch {
            action = nil
            session = previous
            device = nil
            if let failure = error as? HotWaterError, failure.isAuthExpired {
                handleError(error)
            } else {
                isEditingDevice = true
                errorMessage = errorText(error)
            }
        }
        progressMessage = ""
    }

    func changeDevice() {
        guard !busy else { return }
        guard !ownActiveSession, pendingStart == nil else {
            errorMessage = "当前有正在用水或待核对的预扣订单，请先完成关阀和结算后再更换设备。"
            return
        }
        disconnectLink()
        candidates = []
        excludedCandidates = [:]
        device = nil
        activeOrderNo = ""
        isEditingDevice = true
        clearMessages()
    }

    func cancelEditingDevice() {
        guard hasDevice, !busy else { return }
        isEditingDevice = false
        clearMessages()
    }

    func clearSavedLogin() {
        guard !busy else { return }
        guard !ownActiveSession, pendingStart == nil else {
            errorMessage = "当前有正在用水或待核对的预扣订单，请先完成关阀和结算，再清除登录。"
            return
        }
        disconnectLink()
        HotWaterStore.clearSession()
        session = nil
        device = nil
        candidates = []
        excludedCandidates = [:]
        activeOrderNo = ""
        isEditingDevice = true
        stopCooldown()
        clearMessages()
        noticeMessage = "已清除本机保存的趣智登录和设备信息"
    }

    private func startCooldown() {
        cooldownTask?.cancel()
        cooldown = 60
        cooldownTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self, !Task.isCancelled else { return }
                self.cooldown -= 1
                if self.cooldown <= 0 {
                    self.cooldown = 0
                    self.cooldownTask = nil
                    return
                }
            }
        }
    }

    private func stopCooldown() {
        cooldownTask?.cancel()
        cooldownTask = nil
        cooldown = 0
    }

    // MARK: - 连接、扫描、只读核对

    func refresh(silent: Bool = false) async {
        guard !busy, let active = session, !active.snCode.isEmpty else { return }
        action = .refresh
        if !silent { clearMessages() }
        progressMessage = "正在准备蓝牙连接…"
        defer {
            progressMessage = ""
            action = nil
        }
        do {
            try await connectAndRefresh(active)
        } catch is CancellationError {
            return
        } catch {
            noticeMessage = ""
            if isBLEFailure(error) {
                bleConnected = false
                connectedCandidate = nil
                selectedCandidateId = nil
            }
            handleError(error)
        }
    }

    private func connectAndRefresh(_ active: HotWaterSession) async throws {
        var cloudError: Error?
        var fetchedDevice = device
        do {
            let fetched = try await cloud.fetchAccount(session: active)
            device = fetched
            fetchedDevice = fetched
        } catch {
            if let failure = error as? HotWaterError, failure.isAuthExpired { throw error }
            cloudError = error
        }

        selectedCandidateId = nil
        excludedCandidates = [:]
        candidates = []
        let link = try await connectMeter(targetSN: active.snCode, preferred: nil)
        bleConnected = true
        selectedCandidateId = link.candidate.id
        connectedCandidate = link.candidate
        mergeCandidate(link.candidate)
        meter = link.meter

        progressMessage = "蓝牙已连接，正在核对设备状态与待处理订单…"
        let reconciled = try await reconcilePendingStart(
            session: active,
            snCode: active.snCode,
            meter: link.meter
        )
        meter = reconciled.meter
        if reconciled.meter.state != 1 { activeOrderNo = "" }
        if let cloudError {
            errorMessage = "水表蓝牙已连接，但设备资料/余额刷新失败：\(errorText(cloudError, fallback: "云端请求失败"))"
        }
        if let fetchedDevice {
            device = fetchedDevice
        }
        noticeMessage = reconciled.notice.isEmpty
            ? "已连接蓝牙水表，状态已刷新。"
            : reconciled.notice
    }

    func scanMeters() async {
        guard !busy, loggedIn else { return }
        guard !(meter.map { $0.state != 0 } ?? false), !ownActiveSession, pendingStart == nil else {
            errorMessage = "水表正在供水或有待结算记录，请先确认关阀并完成结算，再重新扫描切换设备。"
            return
        }
        clearMessages()
        action = .scan
        selectedCandidateId = nil
        excludedCandidates = [:]
        candidates = []
        defer {
            progressMessage = ""
            action = nil
        }
        do {
            if bleConnected { disconnectLink() }
            candidates = []
            progressMessage = "正在扫描附近符合条件的水表（只保留 KLCXKJ 广播）…"
            let raw = try await ble.scan(durationMs: 6800)
            candidates = filteredCandidates(raw)
            if candidates.isEmpty {
                noticeMessage = "没有发现附近的蓝牙水表，请确认水表已通电、蓝牙已开启并靠近后重试。"
            } else if !hasDevice || isEditingDevice {
                noticeMessage = "发现 \(candidates.count) 台蓝牙水表，点选你自己的水表即可配对。"
            } else {
                noticeMessage = "发现 \(candidates.count) 台蓝牙水表，点选与已绑定设备码一致的水表连接。"
            }
        } catch is CancellationError {
            return
        } catch {
            handleError(error)
        }
    }

    /// 手动配对：不需要二维码设备码。连接所选水表 → 0x23 读出设备码 → 用设备码向云端换取名称与位置 → 保存绑定。
    func pairCandidate(_ candidate: HotWaterCandidate) async {
        guard !busy, loggedIn, let previous = session else { return }
        guard !(meter.map { $0.state != 0 } ?? false), !ownActiveSession, pendingStart == nil else {
            errorMessage = "水表当前正在供水或有待结算记录，不能切换配对。请先完成关阀和结算。"
            return
        }
        clearMessages()
        action = .pair
        pairingCandidateId = candidate.id
        defer {
            pairingCandidateId = nil
            progressMessage = ""
            action = nil
        }
        do {
            if bleConnected { disconnectLink() }
            progressMessage = "正在连接 \(candidate.displayTitle)（\(candidate.signalLabel)）…"
            try await ble.connect(id: candidate.id)
            progressMessage = "已连接，正在读取水表设备码…"
            let state = try await queryMeterState(timeoutMs: 6000)
            guard let sn = HotWaterCode.normalizeSN(state.deviceSn) else {
                ble.disconnect()
                throw HotWaterError("QZXY_BLE_BAD_SN", "水表返回的设备码无效，无法完成配对")
            }

            progressMessage = "设备码尾号 \(sn.suffix(4))，正在向趣智云端校验并读取水表名称…"
            let fetched: HotWaterBleDevice
            do {
                fetched = try await cloud.fetchAccount(session: previous, snCode: sn)
            } catch {
                ble.disconnect()
                if let failure = error as? HotWaterError, failure.isAuthExpired { throw failure }
                throw HotWaterError(
                    "QZXY_BIND_FAILED",
                    "这台水表（尾号 \(sn.suffix(4))）没有查到趣智设备资料：\(errorText(error, fallback: "云端请求失败"))。请确认它是宿舍热水表，或改用手动输入设备码。"
                )
            }

            var next = previous
            next.snCode = sn
            HotWaterStore.saveSession(next)
            session = next
            device = fetched
            isEditingDevice = false
            bleConnected = true
            selectedCandidateId = candidate.id
            connectedCandidate = candidate
            mergeCandidate(candidate)
            meter = state

            let successText = "配对成功：\(fetched.deviceName) · \(fetched.locationLabel)"
            do {
                let reconciled = try await reconcilePendingStart(session: next, snCode: sn, meter: state)
                meter = reconciled.meter
                if reconciled.meter.state != 1 { activeOrderNo = "" }
                noticeMessage = reconciled.notice.isEmpty ? successText : reconciled.notice
            } catch {
                if let failure = error as? HotWaterError, failure.isAuthExpired { throw failure }
                noticeMessage = successText
            }
        } catch is CancellationError {
            return
        } catch {
            if isBLEFailure(error) {
                bleConnected = false
                selectedCandidateId = nil
                connectedCandidate = nil
                meter = nil
            }
            handleError(error)
        }
    }

    func selectCandidate(_ candidate: HotWaterCandidate) async {
        guard !busy, let active = session, !active.snCode.isEmpty else { return }
        guard !(meter.map { $0.state != 0 } ?? false), !ownActiveSession, pendingStart == nil else {
            errorMessage = "水表当前正在供水或有待结算记录，不能切换连接。请先完成关阀和结算。"
            return
        }
        if let reason = excludedCandidates[candidate.id] {
            errorMessage = reason
            return
        }
        clearMessages()
        action = .select
        defer {
            progressMessage = ""
            action = nil
        }
        do {
            if bleConnected && selectedCandidateId != candidate.id { disconnectLink() }
            let link = try await connectMeter(targetSN: active.snCode, preferred: candidate)
            bleConnected = true
            selectedCandidateId = link.candidate.id
            connectedCandidate = link.candidate
            mergeCandidate(link.candidate)
            meter = link.meter

            var cloudError: Error?
            var fetchedDevice = device
            if fetchedDevice == nil {
                do {
                    let fetched = try await cloud.fetchAccount(session: active)
                    device = fetched
                    fetchedDevice = fetched
                } catch {
                    if let failure = error as? HotWaterError, failure.isAuthExpired { throw error }
                    cloudError = error
                }
            }

            progressMessage = "已核对设备码，正在检查待处理订单…"
            let reconciled = try await reconcilePendingStart(
                session: active,
                snCode: active.snCode,
                meter: link.meter
            )
            meter = reconciled.meter
            if reconciled.meter.state != 1 { activeOrderNo = "" }
            if let cloudError {
                errorMessage = "水表蓝牙已连接，但设备资料/余额刷新失败：\(errorText(cloudError, fallback: "云端请求失败"))"
            }
            if let fetchedDevice { device = fetchedDevice }
            noticeMessage = reconciled.notice.isEmpty
                ? "设备码核对一致：已连接绑定的尾号 \(maskedSnTail) 水表，状态已刷新。"
                : reconciled.notice
        } catch is CancellationError {
            return
        } catch {
            if let failure = error as? HotWaterError, failure.code == "BLE_TARGET_MISMATCH" {
                bleConnected = false
                meter = nil
                selectedCandidateId = nil
                connectedCandidate = nil
                excludedCandidates[candidate.id] = failure.message
            } else if isBLEFailure(error) {
                bleConnected = false
                selectedCandidateId = nil
                connectedCandidate = nil
            }
            handleError(error)
        }
    }

    private struct MeterLink {
        let candidate: HotWaterCandidate
        let meter: HotWaterMeterState
    }

    private func connectMeter(
        targetSN: String,
        preferred: HotWaterCandidate?
    ) async throws -> MeterLink {
        guard let target = HotWaterCode.normalizeSN(targetSN) else {
            throw HotWaterError("QZXY_INPUT", "设备码应为 12 位十六进制字符")
        }

        if preferred == nil,
           bleConnected,
           let existing = connectedCandidate,
           let current = meter,
           current.deviceSn == target {
            progressMessage = "正在重新读取已连接水表的设备状态…"
            if let fresh = try? await queryMeterState(timeoutMs: 5000), fresh.deviceSn == target {
                return MeterLink(candidate: existing, meter: fresh)
            }
            disconnectLink()
        }

        if let picked = preferred {
            guard let candidate = filteredCandidates([picked]).first else {
                throw HotWaterError("BLE_CANDIDATE_INVALID", "所选设备已不在符合条件的蓝牙水表列表中，请重新扫描。")
            }
            if bleConnected { disconnectLink() }
            progressMessage = "正在连接所选水表（信号\(candidate.signalLabel)），只读核对设备码尾号 \(target.suffix(4))…"
            do {
                try await ble.connect(id: candidate.id)
                let state = try await queryMeterState(timeoutMs: 6000)
                guard state.deviceSn == target else {
                    ble.disconnect()
                    throw HotWaterError(
                        "BLE_TARGET_MISMATCH",
                        "这台不是已绑定的水表（设备码尾号应为 \(target.suffix(4))）。已断开，请选择你自己的水表。"
                    )
                }
                return MeterLink(candidate: candidate, meter: state)
            } catch let failure as HotWaterError {
                ble.disconnect()
                if failure.code == "BLE_TARGET_MISMATCH"
                    || failure.code == "BLUETOOTH_DENIED"
                    || failure.code == "BLUETOOTH_OFF" {
                    throw failure
                }
                throw HotWaterError(
                    "BLE_CANDIDATE_FAILED",
                    "连接所选水表失败：\(failure.message)"
                )
            } catch {
                ble.disconnect()
                if error is CancellationError { throw error }
                throw HotWaterError("BLE_CANDIDATE_FAILED", "连接所选水表失败：\(errorText(error))")
            }
        }

        if bleConnected || ble.connectedId != nil { disconnectLink() }
        progressMessage = "正在扫描附近的 KLCXKJ-Water 水表…"
        let raw = try await ble.scan(durationMs: 6500)
        let nearby = filteredCandidates(raw)
        candidates = nearby
        guard !nearby.isEmpty else {
            throw HotWaterError(
                "BLE_NO_DEVICE",
                "附近没有发现 KLCXKJ-Water 水表。请确认人在水表旁、水表已通电并打开手机蓝牙后重试。"
            )
        }

        var lastError: Error?
        for (index, candidate) in nearby.prefix(8).enumerated() {
            progressMessage = "找到 \(nearby.count) 台附近水表，正在连接第 \(index + 1) 台核对设备码…"
            do {
                try await ble.connect(id: candidate.id)
                let state = try await queryMeterState(timeoutMs: 6000)
                if state.deviceSn == target {
                    return MeterLink(candidate: candidate, meter: state)
                }
                ble.disconnect()
            } catch let failure as HotWaterError {
                lastError = failure
                if failure.code == "BLUETOOTH_DENIED" || failure.code == "BLUETOOTH_OFF" {
                    throw failure
                }
                ble.disconnect()
            } catch {
                lastError = error
                ble.disconnect()
            }
        }
        if let failure = lastError as? HotWaterError, failure.isAuthExpired { throw failure }
        let detail = lastError.map { "（\(errorText($0))）" } ?? ""
        throw HotWaterError(
            "BLE_TARGET_NOT_FOUND",
            "附近发现 \(nearby.count) 台水表，但没有找到设备码尾号 \(target.suffix(4)) 的水表\(detail)。请靠近自己的水表后重新扫描。"
        )
    }

    private func filteredCandidates(_ raw: [HotWaterCandidate]) -> [HotWaterCandidate] {
        var seen: [UUID: HotWaterCandidate] = [:]
        for item in raw {
            let name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.uppercased().hasPrefix("KLCXKJ"), (-127...127).contains(item.rssi) else { continue }
            let candidate = HotWaterCandidate(id: item.id, name: name, rssi: item.rssi)
            if let previous = seen[item.id] {
                let previousRank = previous.rssi >= 127 ? -999 : previous.rssi
                let newRank = candidate.rssi >= 127 ? -999 : candidate.rssi
                if newRank > previousRank { seen[item.id] = candidate }
            } else {
                seen[item.id] = candidate
            }
        }
        return seen.values.sorted {
            let lhs = $0.rssi >= 127 ? -999 : $0.rssi
            let rhs = $1.rssi >= 127 ? -999 : $1.rssi
            return lhs > rhs
        }
    }

    private func mergeCandidate(_ candidate: HotWaterCandidate) {
        if !candidates.contains(where: { $0.id == candidate.id }) {
            candidates.insert(candidate, at: 0)
        }
    }

    private func disconnectLink() {
        ble.disconnect()
        bleConnected = false
        connectedCandidate = nil
        selectedCandidateId = nil
        meter = nil
    }

    // MARK: - 开阀

    func openHotWater() async {
        guard !busy else { return }
        guard let active = session, let cloudDevice = device else {
            errorMessage = "尚未取得云端设备资料，请先点“连接水表并刷新”。"
            return
        }
        guard canOpen else { return }
        clearMessages()
        action = .open
        defer {
            progressMessage = ""
            action = nil
        }
        do {
            let result = try await performOpen(session: active, device: cloudDevice)
            meter = result.meter
            if result.alreadyOpen {
                noticeMessage = "水表显示本账号已经在用水，没有重复创建订单。离开前请点“关热水”。"
            } else {
                activeOrderNo = result.orderNo
                noticeMessage = "开阀成功：水表已确认开始供水，请确认花洒出水；离开前务必点“关热水”。"
            }
        } catch is CancellationError {
            return
        } catch {
            handleError(error)
        }
    }

    private struct OpenResult {
        let meter: HotWaterMeterState
        let orderNo: String
        let alreadyOpen: Bool
    }

    private func performOpen(session: HotWaterSession, device: HotWaterBleDevice) async throws -> OpenResult {
        guard let sn = HotWaterCode.normalizeSN(device.macAddress), sn == session.snCode else {
            throw HotWaterError("QZXY_BLE_DEVICE_MISMATCH", "当前绑定的设备码与云端设备资料不一致，请重新绑定")
        }
        guard pendingStart == nil else {
            throw HotWaterError(
                "QZXY_BLE_PENDING_START",
                "本机有一笔尚未核对的开阀预扣。请先点“连接水表并刷新”核对并完成回滚，再重新开阀。"
            )
        }
        progressMessage = "正在通过蓝牙读取水表当前状态…"
        let initial = try await queryMeterState(timeoutMs: 5000)
        guard initial.deviceSn == sn else {
            throw HotWaterError("QZXY_BLE_WRONG_DEVICE", "当前连接的蓝牙水表与绑定设备码不一致，已停止开阀")
        }
        if initial.state == 1 {
            if initial.accountId == session.accountId {
                return OpenResult(meter: initial, orderNo: "", alreadyOpen: true)
            }
            throw HotWaterError("QZXY_BUSY", "这台水表正由其他账号使用，不能开阀。", status: 409)
        }
        guard initial.state == 0 else {
            throw HotWaterError(
                "QZXY_BLE_STATE",
                "水表当前状态为 \(initial.state)，暂时不能开阀。请先用官方 App 核对。"
            )
        }

        progressMessage = "水表空闲，正在向趣智云端申请开阀费率（会产生预扣）…"
        let order = try await cloud.requestRateOrder(session: session, device: device, meter: initial)
        let pending = HotWaterPendingStart(
            snCode: sn,
            consumeDate: order.consumeDate,
            orderNo: order.orderNo,
            savedAt: Date().timeIntervalSince1970 * 1000
        )
        setPendingStart(pending)
        progressMessage = "云端已生成预扣，正在通过蓝牙下发 0x21 开阀命令…"

        do {
            _ = try await sendCommand(
                HotWaterBLECommand.rateOrder,
                dataHex: order.downData,
                timeoutMs: 7000
            )
            clearPendingStart()
            return OpenResult(
                meter: initial.with(state: 1, accountId: session.accountId),
                orderNo: order.orderNo,
                alreadyOpen: false
            )
        } catch {
            let sendError = error
            let keptPending = pendingStart ?? pending
            if let failure = sendError as? HotWaterError, failure.code == "BLE_DEVICE_REJECTED" {
                try await rollbackPendingStart(session: session, pending: keptPending)
                throw HotWaterError(
                    "BLE_DEVICE_REJECTED",
                    "水表拒绝费率，开阀未成功；预扣已退回。请重新刷新状态后再试。"
                )
            }
            // 超时、断连、写入失败时阀门可能已经打开：只重新查询，绝不盲目重发 0x21。
            progressMessage = "没有收到明确开阀回执，正在重新查询水表状态核对…"
            let verified = try? await queryMeterState(timeoutMs: 6000)
            if let verified,
               verified.deviceSn == sn,
               verified.state == 1,
               verified.accountId == session.accountId {
                clearPendingStart()
                return OpenResult(meter: verified, orderNo: order.orderNo, alreadyOpen: false)
            }
            if let verified, verified.deviceSn == sn, verified.state == 0 {
                try await rollbackPendingStart(session: session, pending: keptPending)
                throw HotWaterError(
                    "QZXY_BLE_NOT_OPENED",
                    "水表确认未开阀，预扣已退回。请重新刷新后再试。"
                )
            }
            throw HotWaterError(
                "QZXY_BLE_OPEN_UNCERTAIN",
                "开阀结果暂未确认（\(errorText(sendError, fallback: "设备回执异常"))）。预扣凭据已保存在本机；请重新连接并刷新状态核对，若已经出水请立即点“关热水”。"
            )
        }
    }

    // MARK: - 关阀与结算

    func closeHotWater() async {
        guard !busy else { return }
        guard let active = session, let current = meter, bleConnected else {
            errorMessage = "蓝牙水表尚未连接。请先点“连接水表并刷新”重新连接，再立即关水。"
            return
        }
        guard ownActiveSession else {
            errorMessage = "水表当前不是本账号的用水会话，已禁止误关阀。"
            return
        }
        clearMessages()
        action = .close
        defer {
            progressMessage = ""
            action = nil
        }

        var working = current
        progressMessage = "正在刷新本次用水会话的随机数…"
        if let latest = try? await queryMeterState(timeoutMs: 4200),
           latest.deviceSn == working.deviceSn,
           latest.state == 1,
           latest.accountId == active.accountId {
            working = latest
        }

        var closed = false
        var firstError: Error?
        progressMessage = "正在通过蓝牙直接发送关阀命令（0x22）…"
        do {
            _ = try await sendCommand(HotWaterBLECommand.closeValve, timeoutMs: 3200)
            closed = true
        } catch {
            firstError = error
        }

        if !closed {
            progressMessage = "关阀回执异常，正在查询水表确认是否已关闭…"
            let verified = try? await queryMeterState(timeoutMs: 4500)
            if let verified,
               verified.deviceSn == working.deviceSn,
               verified.state != 1 {
                closed = true
                working = verified
            } else if let verified,
                      verified.deviceSn == working.deviceSn,
                      verified.state == 1,
                      verified.accountId == active.accountId {
                progressMessage = "水表仍在供水，正在重试一次关阀…"
                do {
                    _ = try await sendCommand(HotWaterBLECommand.closeValve, timeoutMs: 3200)
                    closed = true
                    working = verified
                } catch {
                    handleError(HotWaterError(
                        "QZXY_BLE_CLOSE_UNCONFIRMED",
                        "关阀未确认（\(errorText(error, fallback: "水表没有返回关阀确认"))）。请保持手机靠近水表，再次点击“关热水”；如仍出水请立即用官方 App 或水表按钮关闭。"
                    ))
                    return
                }
            } else {
                let detail = firstError.map {
                    errorText($0, fallback: "水表没有返回关阀确认")
                } ?? "水表没有返回关阀确认"
                handleError(HotWaterError(
                    "QZXY_BLE_CLOSE_UNCONFIRMED",
                    "关阀未确认（\(detail)）。请保持手机靠近水表，再次点击“关热水”；如仍出水请立即用官方 App 或水表按钮关闭。"
                ))
                return
            }
        }

        // 0x22 已确认后，先把状态置为“已关阀待结算”，再把最新随机数用于 0x85 上传。
        meter = working.with(state: 3)
        do {
            let settled = try await settleUsage(session: active, meter: working)
            meter = settled.meter
            activeOrderNo = ""
            errorMessage = ""
            noticeMessage = "水表已确认关阀，用水记录已上传并写回设备，本次结算完成。"
        } catch is CancellationError {
            noticeMessage = "水表已确认关阀，但结算被中断。请保持连接后点“补完成用水结算”，勿重复开阀。"
        } catch {
            let detail = errorText(error, fallback: "蓝牙或云端结算异常")
            if let failure = error as? HotWaterError, failure.isAuthExpired {
                handleError(error)
                noticeMessage = "水表已确认关阀，但结算未完成：趣智登录已过期。请重新登录后连接水表补结算，勿重复开阀。"
            } else {
                errorMessage = "水表已确认关阀，但结算未完成：\(detail)。请保持连接后重试结算，勿重复开阀。"
                noticeMessage = ""
            }
        }
    }

    func retrySettlement() async {
        guard !busy, canRetrySettle, let active = session, let current = meter else { return }
        clearMessages()
        action = .settle
        defer {
            progressMessage = ""
            action = nil
        }
        do {
            let settled = try await settleUsage(session: active, meter: current)
            meter = settled.meter
            activeOrderNo = ""
            noticeMessage = "补结算完成：用水记录已上传并写回水表，设备已恢复空闲。"
        } catch is CancellationError {
            return
        } catch {
            if let failure = error as? HotWaterError, failure.isAuthExpired {
                handleError(error)
            } else {
                errorMessage = errorText(error, fallback: "补结算失败，请保持连接后重试")
            }
        }
    }

    private func settleUsage(
        session: HotWaterSession,
        meter: HotWaterMeterState
    ) async throws -> (meter: HotWaterMeterState, amount: Int, upMoney: Int) {
        guard let sn = HotWaterCode.normalizeSN(meter.deviceSn) else {
            throw HotWaterError("QZXY_BLE_WRONG_DEVICE", "水表设备码无效")
        }
        progressMessage = "水表已关阀，正在通过蓝牙采集用水记录（0x85）…"
        let collectedFrame = try await sendCommand(HotWaterBLECommand.collectUsage, timeoutMs: 5500)
        let usage = try HotWaterBLEProtocol.parseCollectedUsage(collectedFrame.payload)
        setPendingSettlement(HotWaterPendingSettlement(
            snCode: sn,
            protocolType: meter.protocolType,
            randomNumber: meter.randomNumber,
            xfData: usage.xfData,
            savedAt: Date().timeIntervalSince1970 * 1000
        ))

        progressMessage = "正在上传用水记录并计算本次费用…"
        let accepted = try await cloud.uploadUsage(
            session: session,
            protocolType: meter.protocolType,
            randomNumber: meter.randomNumber,
            xfDataHex: usage.xfData
        )
        progressMessage = "正在解密云端结算数据并写回水表（0x86）…"
        let writebackHex = try cloud.decryptWriteback(accepted.clData)
        _ = try await sendCommand(
            HotWaterBLECommand.writebackSettlement,
            dataHex: writebackHex,
            timeoutMs: 6500
        )
        clearPendingSettlement()
        return (
            meter: meter.with(state: 0, accountId: 0),
            amount: usage.amount,
            upMoney: accepted.upMoney
        )
    }

    // MARK: - 待处理订单核对

    private func reconcilePendingStart(
        session: HotWaterSession,
        snCode: String,
        meter: HotWaterMeterState
    ) async throws -> (meter: HotWaterMeterState, notice: String) {
        guard let pending = pendingStart,
              pending.snCode.uppercased() == snCode.uppercased() else {
            return (meter, "")
        }
        if meter.state == 1 && meter.accountId == session.accountId {
            clearPendingStart()
            return (meter, "上次开阀已确认成功，当前正在用水，请离开前关水。")
        }
        if meter.state == 1 && meter.accountId != session.accountId {
            do {
                try await cloud.failOrder(session: session, consumeDate: pending.consumeDate)
                clearPendingStart()
                return (meter, "上次开阀未生效，预扣已退回；当前设备由其他账号使用。")
            } catch {
                if let failure = error as? HotWaterError, failure.isAuthExpired { throw error }
                return (meter, "上次开阀未生效，预扣回滚待重试：\(errorText(error, fallback: "服务异常"))")
            }
        }
        if meter.state == 0 {
            do {
                try await cloud.failOrder(session: session, consumeDate: pending.consumeDate)
                clearPendingStart()
                return (meter, "检测到上次开阀未生效，未完成订单的预扣已退回。")
            } catch {
                if let failure = error as? HotWaterError, failure.isAuthExpired { throw error }
                return (meter, "检测到未完成的开阀预扣，回滚暂未成功：\(errorText(error, fallback: "服务异常"))")
            }
        }
        return (
            meter,
            "设备当前状态为 \(meter.state)，上次开阀预扣仍待核对。请勿重复开阀，必要时用官方 App 核对。"
        )
    }

    private func rollbackPendingStart(
        session: HotWaterSession,
        pending: HotWaterPendingStart
    ) async throws {
        do {
            try await cloud.failOrder(session: session, consumeDate: pending.consumeDate)
            clearPendingStart()
        } catch {
            if let failure = error as? HotWaterError, failure.isAuthExpired { throw error }
            throw HotWaterError(
                "QZXY_BLE_ROLLBACK_FAILED",
                "开阀未成功，但预扣回滚失败：\(errorText(error, fallback: "网络或服务异常"))。预扣凭据已保存在本机，请稍后刷新重试或到官方 App 核对，先不要重复开阀。"
            )
        }
    }

    private func setPendingStart(_ value: HotWaterPendingStart) {
        pendingStart = value
        HotWaterStore.savePendingStart(value)
    }

    private func clearPendingStart() {
        pendingStart = nil
        HotWaterStore.clearPendingStart()
    }

    private func setPendingSettlement(_ value: HotWaterPendingSettlement) {
        pendingSettlement = value
        HotWaterStore.savePendingSettlement(value)
    }

    private func clearPendingSettlement() {
        pendingSettlement = nil
        HotWaterStore.clearPendingSettlement()
    }

    // MARK: - BLE 命令

    private func sendCommand(
        _ cmd: Int,
        dataHex: String = "",
        timeoutMs: Int = 5000
    ) async throws -> HotWaterBLEFrame {
        let wire = try HotWaterBLEProtocol.encodeRequest(cmd: cmd, dataHex: dataHex)
        let line = try await ble.send(cmd: cmd, wire: wire, timeoutMs: timeoutMs)
        let frame = try HotWaterBLEProtocol.parseResponse(line)
        guard frame.cmd == cmd else {
            throw HotWaterError(
                "BLE_CMD_MISMATCH",
                "水表回帧命令号不匹配（期望 0x\(String(format: "%02X", cmd))）"
            )
        }
        guard HotWaterBLEProtocol.isSuccessPayload(frame.payload) else {
            throw HotWaterError(
                "BLE_DEVICE_REJECTED",
                "水表拒绝了命令 0x\(String(format: "%02X", cmd))（回执 \(frame.payloadHex.isEmpty ? "空" : frame.payloadHex)）"
            )
        }
        return frame
    }

    private func queryMeterState(timeoutMs: Int = 5000) async throws -> HotWaterMeterState {
        let frame = try await sendCommand(HotWaterBLECommand.queryState, timeoutMs: timeoutMs)
        return try HotWaterBLEProtocol.parseMeterState(frame.payload)
    }

    // MARK: - 错误处理

    private func errorText(_ error: Error, fallback: String = "操作失败，请稍后重试") -> String {
        if let failure = error as? HotWaterError { return failure.message }
        let value = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? fallback : value
    }

    private func isBLEFailure(_ error: Error) -> Bool {
        guard let failure = error as? HotWaterError else { return false }
        return failure.code.hasPrefix("BLE_") || failure.code.hasPrefix("BLUETOOTH_")
    }

    private func handleError(_ error: Error) {
        errorMessage = errorText(error)
        if let failure = error as? HotWaterError, failure.isAuthExpired {
            cooldownTask?.cancel()
            cooldownTask = nil
            cooldown = 0
            disconnectLink()
            HotWaterStore.clearSession()
            session = nil
            device = nil
            candidates = []
            excludedCandidates = [:]
            activeOrderNo = ""
            isEditingDevice = true
            progressMessage = ""
            errorMessage = "趣智校园登录已过期，请重新登录"
        } else if isBLEFailure(error), ble.connectedId == nil {
            bleConnected = false
            connectedCandidate = nil
        }
    }
}
