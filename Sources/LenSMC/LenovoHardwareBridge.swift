import Foundation
import AppKit
import SwiftUI
import IOKit
import ServiceManagement
import CLenSMC

struct HardwareCapabilities: Equatable {
    var camera: Bool = false
    var wifi: Bool = false
    var bluetooth: Bool = false
    var touchpad: Bool = false
    var keyboardBacklight: Bool = false
    var yogaWMI: Bool = false
}

struct FeatureAvailability: Equatable {
    var conservationMode: Bool = false
    var rapidCharge: Bool = false
    var backlight: Bool = false
    var fnLock: Bool = false
    var alwaysOnUSB: Bool = false
    var smartFanControl: Bool = false
    var dytcTelemetry: Bool = false
}

private func lenSMCNotificationCallback(
    _ port: CFMachPort?,
    _ msg: UnsafeMutableRawPointer?,
    _ size: CFIndex,
    _ info: UnsafeMutableRawPointer?
) {
    guard let info = info, let msg = msg, size >= MemoryLayout<LenSMCNotificationMessage>.size else {
        return
    }
    let bridge = Unmanaged<LenovoHardwareBridge>.fromOpaque(info).takeUnretainedValue()
    let notification = msg.load(as: LenSMCNotificationMessage.self)
    bridge.receiveNotification(event: notification.event, data: notification.data)
}

/// Core hardware controller bridging LenSMC UI <-> LenSMC.kext / YogaSMC.kext (IOKit + Mach notifications)
/// plus AppleSMC temperature sensors and AppleSmartBattery telemetry.
final class LenovoHardwareBridge: ObservableObject {
    // Preferences
    @Published var language: LenLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "LenSMC.language")
        }
    }
    @Published var showOSD: Bool {
        didSet {
            UserDefaults.standard.set(showOSD, forKey: "LenSMC.showOSD")
        }
    }
    @Published var customModelOverride: String {
        didSet {
            UserDefaults.standard.set(customModelOverride, forKey: "LenSMC.customModel")
        }
    }
    @Published var launchAtLogin: Bool = false

    // Connection & Identity
    @Published var isDriverConnected: Bool = false
    @Published var isNotificationsActive: Bool = false
    @Published var providerClass: String = ""
    @Published var driverVersion: String = ""
    @Published var dsdtTableID: String = ""
    @Published var modelInfo: LenovoModelInfo = LenovoModelInfo(
        displayName: "Lenovo Laptop",
        series: "Lenovo",
        machineType: "",
        detectionSource: "Scanning...",
        cpuBrand: LenovoModelDatabase.cpuBrandString(),
        primaryPCISubsystems: []
    )

    // Live Hardware States
    @Published var conservationMode: Bool = false
    @Published var rapidChargeMode: Bool = false
    @Published var backlightLevel: Int = 0
    @Published var fnLockMode: Bool = false
    @Published var alwaysOnUSBState: Int = 0
    @Published var thermalModeRaw: String = "Balance"
    @Published var dytcRevision: String = ""
    @Published var fanSpeedRPM: Int? = nil

    // Sensors & Battery
    @Published var cpuTempC: Double? = nil
    @Published var cpuSensorKey: String = ""
    @Published var gpuTempC: Double? = nil
    @Published var gpuSensorKey: String = ""
    @Published var batteryTempC: Double? = nil
    @Published var battery: LiveBatteryInfo = .empty

    // Capabilities & Feature Flags
    @Published var features: FeatureAvailability = FeatureAvailability()
    @Published var capabilities: HardwareCapabilities = HardwareCapabilities()

    // UI Feedback
    @Published var lastControlStatus: String = ""
    @Published var isBusyControl: Bool = false
    @Published var hotkeyPulse: Bool = false
    @Published var updateState: LenUpdateState = .idle

    var currentAppVersion: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "1.0.0"
    }

    var onOpenStudioRequested: (() -> Void)?
    var onStatusIconShouldUpdate: (() -> Void)?

    var l10n: LenL10n { LenL10n(lang: language) }

    var effectiveModelName: String {
        let custom = customModelOverride.trimmingCharacters(in: .whitespacesAndNewlines)
        return custom.isEmpty ? modelInfo.displayName : custom
    }

    var isPerformanceMode: Bool {
        let lower = thermalModeRaw.lowercased()
        return lower.contains("perf") || lower.contains("extreme") || lower.contains("high")
    }

    // Internal IOKit handles
    private let hardwareQueue = DispatchQueue(label: "io.github.conradzn.lensmc.hardware", qos: .userInitiated)
    private let smcReader = AppleSMCReader()
    private var serviceHandle: io_service_t = 0
    private var userClient: io_connect_t = 0
    private var notificationPort: CFMachPort?
    private var notificationSource: CFRunLoopSource?
    private var pollTimer: Timer?
    private var pulseWorkItem: DispatchWorkItem?
    private var isSleeping = false
    private var workspaceObservers: [NSObjectProtocol] = []
    private var recentEvents: [String] = []
    private var lastFnQHandledAt: Date = .distantPast
    private var lastBacklightEventAt: Date = .distantPast
    private var lastBacklightEventCode: UInt32 = 0
    private var backlightVerifyWorkItem: DispatchWorkItem?

    init() {
        if let saved = UserDefaults.standard.string(forKey: "LenSMC.language"),
           let parsed = LenLanguage(rawValue: saved) {
            self.language = parsed
        } else {
            self.language = LenLanguage.defaultForSystem
        }

        if UserDefaults.standard.object(forKey: "LenSMC.showOSD") != nil {
            self.showOSD = UserDefaults.standard.bool(forKey: "LenSMC.showOSD")
        } else {
            self.showOSD = true
        }

        self.customModelOverride = UserDefaults.standard.string(forKey: "LenSMC.customModel") ?? ""
        self.launchAtLogin = Self.readLaunchAtLoginState()

        setupSleepWakeObservers()
        connectAndStart()
    }

    deinit {
        stop()
        for obs in workspaceObservers {
            NSWorkspace.shared.notificationCenter.removeObserver(obs)
        }
    }

    // MARK: - Lifecycle

    func connectAndStart() {
        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            self.openDriverIfNeeded()
            self.readDriverAndSensors(triggerUpdate: true)
            DispatchQueue.main.async {
                self.startPollingTimer()
            }
        }
    }

    func refreshNow() {
        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            if self.serviceHandle == 0 {
                self.openDriverIfNeeded()
            }
            self.readDriverAndSensors(triggerUpdate: true)
        }
    }

    func stop() {
        pollTimer?.invalidate()
        pollTimer = nil
        hardwareQueue.sync {
            closeDriver()
            smcReader.close()
        }
    }

    private func startPollingTimer() {
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            guard let self = self, !self.isSleeping else { return }
            self.hardwareQueue.async {
                if self.serviceHandle == 0 {
                    self.openDriverIfNeeded()
                }
                self.readDriverAndSensors(triggerUpdate: false)
            }
        }
    }

    private func setupSleepWakeObservers() {
        let nc = NSWorkspace.shared.notificationCenter
        let sleepObs = nc.addObserver(forName: NSWorkspace.willSleepNotification, object: nil, queue: .main) { [weak self] _ in
            self?.isSleeping = true
        }
        let wakeObs = nc.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            self.isSleeping = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.hardwareQueue.async { [weak self] in
                    guard let self = self else { return }
                    let portValid = self.notificationPort.map { CFMachPortIsValid($0) } ?? false
                    if self.userClient == 0 || !portValid {
                        self.closeDriver()
                        self.openDriverIfNeeded()
                    }
                    self.readDriverAndSensors(triggerUpdate: true)
                }
            }
        }
        workspaceObservers = [sleepObs, wakeObs]
    }

    // MARK: - IOKit Driver Connection

    private func openDriverIfNeeded() {
        if serviceHandle != 0 { return }

        let candidateClasses = ["IdeaVPC", "ThinkVPC", "DYVPC", "LenVPC", "YogaVPC"]
        var foundService: io_service_t = 0
        var foundName = ""

        for cls in candidateClasses {
            let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(cls))
            if svc != 0 {
                foundService = svc
                foundName = cls
                break
            }
        }

        guard foundService != 0 else {
            let detected = LenovoModelDatabase.detect()
            let dsdt = Self.readDSDTTableID()
            DispatchQueue.main.async {
                self.isDriverConnected = false
                self.isNotificationsActive = false
                self.providerClass = ""
                self.modelInfo = detected
                self.dsdtTableID = dsdt
                self.onStatusIconShouldUpdate?()
            }
            return
        }

        serviceHandle = foundService

        // Open LenSMCUserClient / YogaSMCUserClient for Mach hotkey notifications
        var connect: io_connect_t = 0
        var notifOK = false
        if IOServiceOpen(foundService, mach_task_self_, 0, &connect) == kIOReturnSuccess, connect != 0 {
            let openRet = IOConnectCallScalarMethod(connect, UInt32(kLenSMCUCOpen), nil, 0, nil, nil)
            if openRet == kIOReturnSuccess {
                userClient = connect
                notifOK = registerMachNotifications(connect: connect)
            } else {
                // Another client might temporarily hold exclusive open; keep read/write via IORegistry
                IOServiceClose(connect)
            }
        }

        let props = readRegistryProperties(foundService) ?? [:]
        let drvMachine = (props["MachineType"] as? String) ?? (props["Model"] as? String) ?? ""
        let detected = LenovoModelDatabase.detect(driverMachineType: drvMachine, providerClass: foundName)
        let dsdt = Self.readDSDTTableID()
        let ver = Self.extractDriverVersion(from: props)

        DispatchQueue.main.async {
            self.isDriverConnected = true
            self.isNotificationsActive = notifOK
            self.providerClass = foundName
            self.driverVersion = ver
            self.modelInfo = detected
            self.dsdtTableID = dsdt
            self.onStatusIconShouldUpdate?()
        }
    }

    private func registerMachNotifications(connect: io_connect_t) -> Bool {
        var ctx = CFMachPortContext(
            version: 0,
            info: Unmanaged.passUnretained(self).toOpaque(),
            retain: nil,
            release: nil,
            copyDescription: nil
        )
        guard let port = CFMachPortCreate(kCFAllocatorDefault, lenSMCNotificationCallback, &ctx, nil),
              let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0) else {
            return false
        }
        notificationPort = port
        notificationSource = source
        // Add to main run loop BEFORE registering with kernel so no initial event is missed or queued
        if Thread.isMainThread {
            CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        } else {
            DispatchQueue.main.sync {
                CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
            }
        }
        let ret = IOConnectSetNotificationPort(connect, UInt32(kLenSMCUCNotificationType), CFMachPortGetPort(port), 0)
        guard ret == kIOReturnSuccess else {
            if Thread.isMainThread {
                CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
            } else {
                DispatchQueue.main.sync {
                    CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
                }
            }
            CFMachPortInvalidate(port)
            notificationPort = nil
            notificationSource = nil
            return false
        }
        return true
    }

    private func closeDriver() {
        if let src = notificationSource {
            DispatchQueue.main.async {
                CFRunLoopRemoveSource(CFRunLoopGetMain(), src, .commonModes)
            }
            notificationSource = nil
        }
        if let port = notificationPort {
            CFMachPortInvalidate(port)
            notificationPort = nil
        }
        if userClient != 0 {
            _ = IOConnectCallScalarMethod(userClient, UInt32(kLenSMCUCClose), nil, 0, nil, nil)
            IOServiceClose(userClient)
            userClient = 0
        }
        if serviceHandle != 0 {
            IOObjectRelease(serviceHandle)
            serviceHandle = 0
        }
    }

    private func readRegistryProperties(_ service: io_service_t) -> [String: Any]? {
        var unmanaged: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &unmanaged, kCFAllocatorDefault, 0) == kIOReturnSuccess,
              let dict = unmanaged?.takeRetainedValue() as? [String: Any] else {
            return nil
        }
        return dict
    }

    // MARK: - Telemetry & State Parsing

    private func readDriverAndSensors(triggerUpdate: Bool) {
        if triggerUpdate && serviceHandle != 0 {
            _ = IORegistryEntrySetCFProperty(serviceHandle, "Update" as CFString, kCFBooleanTrue)
        }

        let props: [String: Any] = (serviceHandle != 0) ? (readRegistryProperties(serviceHandle) ?? [:]) : [:]
        let cpuReading = smcReader.readCPU()
        let gpuReading = smcReader.readGPU()
        let batSMC = smcReader.readBatterySMC()
        let liveBat = LiveBatteryInfo.read() ?? .empty

        // Parse driver features & states
        let conservation = (props["ConservationMode"] as? Bool) ?? false
        let rapid = (props["RapidChargeMode"] as? Bool) ?? false
        let backlight = (props["BacklightLevel"] as? NSNumber)?.intValue ?? 0
        let fnLock = (props["FnlockMode"] as? Bool) ?? false
        let usbState = (props["AlwaysOnUSBState"] as? NSNumber)?.intValue ?? 0

        // DYTC / Thermal Profile (supports both DYTC PerfMode string and Legion SmartFanMode 1/2/3)
        let dytc = (props["DYTC"] as? [String: Any]) ?? [:]
        var dytcPerf = (dytc["PerfMode"] as? String)
            ?? (props["ThermalMode"] as? String)
            ?? (props["SmartFanMode"] as? String)
            ?? ""
        if dytcPerf.isEmpty, let sfNum = (props["SmartFanMode"] as? NSNumber)?.intValue {
            switch sfNum {
            case 1: dytcPerf = "Quiet"
            case 2: dytcPerf = "Balance"
            case 3: dytcPerf = "Performance"
            default: break
            }
        }
        let dytcRev: String
        if let rev = dytc["Revision"] as? NSNumber {
            dytcRev = "DYTC v\(rev.intValue)"
        } else if let revStr = dytc["Revision"] as? String {
            dytcRev = "DYTC \(revStr)"
        } else {
            dytcRev = ""
        }

        // Fan speed if reported by EC/driver
        let fanRPM: Int? = (props["FanSpeed"] as? NSNumber)?.intValue
            ?? (props["FanRPM"] as? NSNumber)?.intValue

        // Feature availability
        let fs = (props["FeatureStatus"] as? [String: Any]) ?? [:]
        func isAvail(_ key: String, fallbackProp: String? = nil) -> Bool {
            if let entry = fs[key] {
                if let b = entry as? Bool { return b }
                if let s = entry as? String { return s.lowercased().contains("avail") || s.lowercased() == "ok" }
                if let d = entry as? [String: Any] {
                    if let b = d["Available"] as? Bool { return b }
                    if let s = d["Status"] as? String { return s.lowercased().contains("avail") || s.lowercased() == "ok" }
                }
            }
            if let propKey = fallbackProp, props[propKey] != nil { return true }
            return props[key] != nil
        }

        let avail = FeatureAvailability(
            conservationMode: isAvail("ConservationMode"),
            rapidCharge: isAvail("RapidChargeMode"),
            backlight: isAvail("BacklightLevel") || isAvail("KeyboardBacklight", fallbackProp: "BacklightLevel"),
            fnLock: isAvail("FnlockMode"),
            alwaysOnUSB: isAvail("AlwaysOnUSBState"),
            smartFanControl: isAvail("SmartFanMode"),
            dytcTelemetry: !dytc.isEmpty || !dytcPerf.isEmpty
        )

        // Capabilities (IdeaVPC publishes singular "Capability", others may publish "Capabilities")
        let capsDict = (props["Capability"] as? [String: Any]) ?? (props["Capabilities"] as? [String: Any]) ?? [:]
        func capFlag(_ keys: [String]) -> Bool {
            for k in keys {
                if let b = capsDict[k] as? Bool { return b }
                if let b = props[k] as? Bool { return b }
                if let n = capsDict[k] as? NSNumber { return n.intValue != 0 }
            }
            return false
        }

        let caps = HardwareCapabilities(
            camera: capFlag(["Camera", "CameraCap"]),
            wifi: capFlag(["WiFi", "WLAN", "Wireless", "WiFiCap"]),
            bluetooth: capFlag(["Bluetooth", "BTCap"]),
            touchpad: capFlag(["TouchPad", "Touchpad", "TouchPadCap"]),
            keyboardBacklight: avail.backlight || capFlag(["KeyboardBacklight", "Backlight"]),
            yogaWMI: Self.serviceExists("LenWMI") || Self.serviceExists("YogaWMI") || Self.serviceExists("ReYogaWMI")
        )

        let batTemp = liveBat.temperatureC ?? batSMC?.celsius

        DispatchQueue.main.async {
            if !props.isEmpty {
                self.conservationMode = conservation
                self.rapidChargeMode = rapid
                if Date().timeIntervalSince(self.lastBacklightEventAt) > 0.8 {
                    self.backlightLevel = backlight
                }
                self.fnLockMode = fnLock
                self.alwaysOnUSBState = usbState
                if !dytcPerf.isEmpty {
                    self.thermalModeRaw = dytcPerf
                }
                self.dytcRevision = dytcRev
                self.fanSpeedRPM = fanRPM
                self.features = avail
                self.capabilities = caps
            }
            self.cpuTempC = cpuReading?.celsius
            self.cpuSensorKey = cpuReading?.key ?? ""
            self.gpuTempC = gpuReading?.celsius
            self.gpuSensorKey = gpuReading?.key ?? ""
            self.batteryTempC = batTemp
            self.battery = liveBat
            self.onStatusIconShouldUpdate?()
        }
    }

    // MARK: - Controls (Write to LenSMC.kext / YogaSMC.kext)

    func setConservationMode(_ enabled: Bool) {
        sendControl(property: "ConservationMode", value: enabled) { [weak self] ok in
            guard let self = self, ok, self.showOSD else { return }
            let t = self.l10n
            OSDManager.shared.show(
                icon: enabled ? "leaf.fill" : "battery.100",
                title: t.conservationTitle,
                subtitle: enabled ? "\(t.onLabel) · ~60 %" : t.offLabel,
                accent: enabled ? PlomaPalette.emerald : PlomaPalette.violet,
                isActive: enabled
            )
        }
    }

    func setRapidCharge(_ enabled: Bool) {
        sendControl(property: "RapidChargeMode", value: enabled) { [weak self] ok in
            guard let self = self, ok, self.showOSD else { return }
            let t = self.l10n
            OSDManager.shared.show(
                icon: "bolt.fill",
                title: t.rapidChargeTitle,
                subtitle: enabled ? t.onLabel : t.offLabel,
                accent: enabled ? PlomaPalette.amber : PlomaPalette.violet,
                isActive: enabled
            )
        }
    }

    func setBacklightLevel(_ level: Int) {
        let clamped = max(0, min(2, level))
        sendControl(property: "BacklightLevel", value: clamped) { [weak self] _ in
            guard let self = self, self.showOSD else { return }
            self.showBacklightOSD(level: self.backlightLevel)
        }
    }

    func setFnLock(_ enabled: Bool) {
        sendControl(property: "FnlockMode", value: enabled) { [weak self] ok in
            guard let self = self, ok, self.showOSD else { return }
            self.showFnLockOSD(enabled: self.fnLockMode)
        }
    }

    func setAlwaysOnUSB(_ mode: Int) {
        let clamped = max(0, min(2, mode))
        sendControl(property: "AlwaysOnUSBState", value: clamped) { [weak self] ok in
            guard let self = self, ok, self.showOSD else { return }
            let t = self.l10n
            OSDManager.shared.show(
                icon: "cable.connector",
                title: t.alwaysOnUSBTitle,
                subtitle: t.usbModeText(clamped),
                accent: PlomaPalette.violet,
                level: clamped,
                maxLevel: 2,
                isActive: clamped > 0
            )
        }
    }

    private static func normalizeThermalBucket(_ raw: String) -> String {
        let lower = raw.lowercased()
        if lower.contains("quiet") || lower.contains("low") { return "Quiet" }
        if lower.contains("perf") || lower.contains("high") || lower.contains("extreme") { return "Performance" }
        return "Balance"
    }

    private static func nextThermalMode(after raw: String) -> String {
        switch normalizeThermalBucket(raw) {
        case "Quiet": return "Balance"
        case "Balance": return "Performance"
        default: return "Quiet"
        }
    }

    /// Applies a DYTC thermal mode on `hardwareQueue` with DYTC v4 Balance fallbacks (`0x001FB001` / `0x000001FF`).
    private func applyDYTCModeOnHardwareQueue(_ normalized: String) -> IOReturn {
        var status = IORegistryEntrySetCFProperty(serviceHandle, "DYTCMode" as CFString, normalized as CFString)

        // DYTC v4 firmware (e.g. IdeaPad S540) rejects SET(MMC, Balance, validF=0) with FirmwareError=10;
        // fall back cleanly to validF=1 (0x001FB001) and DYTC_CMD_RESET (0x1FF) so Balance always works.
        if normalized == "Balance" {
            Thread.sleep(forTimeInterval: 0.05)
            let snap = readRegistryProperties(serviceHandle)
            let curPerf = ((snap?["DYTC"] as? [String: Any])?["PerfMode"] as? String) ?? ""
            if !curPerf.lowercased().contains("bal") {
                status = IORegistryEntrySetCFProperty(serviceHandle, "DYTCMode" as CFString, NSNumber(value: UInt32(0x001FB001)))
                Thread.sleep(forTimeInterval: 0.05)
                let snap2 = readRegistryProperties(serviceHandle)
                let curPerf2 = ((snap2?["DYTC"] as? [String: Any])?["PerfMode"] as? String) ?? ""
                if !curPerf2.lowercased().contains("bal") {
                    status = IORegistryEntrySetCFProperty(serviceHandle, "DYTCMode" as CFString, NSNumber(value: UInt32(0x000001FF)))
                }
            }
        }
        return status
    }

    func setThermalMode(_ mode: String) {
        let normalized = Self.normalizeThermalBucket(mode)
        let smartFanNum: Int = (normalized == "Quiet") ? 1 : (normalized == "Performance" ? 3 : 2)

        if features.smartFanControl {
            // Legion WMI Game Zone expects NSNumber 1=Quiet, 2=Balance, 3=Performance via ControlRequest
            sendControl(property: "SmartFanMode", value: smartFanNum) { [weak self] _ in
                guard let self = self, self.showOSD else { return }
                self.showThermalOSD(rawMode: self.thermalModeRaw)
            }
            return
        }

        // Standard IdeaPad / Yoga / ThinkPad DYTC control via direct "DYTCMode" property ("Quiet"/"Balance"/"Performance")
        DispatchQueue.main.async { self.isBusyControl = true }
        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            if self.serviceHandle == 0 {
                self.openDriverIfNeeded()
            }
            guard self.serviceHandle != 0 else {
                DispatchQueue.main.async { self.isBusyControl = false }
                return
            }

            let status = self.applyDYTCModeOnHardwareQueue(normalized)
            Thread.sleep(forTimeInterval: 0.06)
            self.readDriverAndSensors(triggerUpdate: true)

            DispatchQueue.main.async {
                self.isBusyControl = false
                self.lastControlStatus = (status == kIOReturnSuccess) ? "OK" : "DYTC Error"
                if self.showOSD {
                    self.showThermalOSD(rawMode: self.thermalModeRaw)
                }
            }
        }
    }

    func cycleThermalMode() {
        setThermalMode(Self.nextThermalMode(after: thermalModeRaw))
    }

    /// Handles hardware `Fn+Q` presses:
    /// - If EC/firmware already switched DYTC/SmartFan before notifying us (newer Legion/IdeaPad),
    ///   we display the new mode directly without double-switching.
    /// - If EC only notifies and expects companion software to switch DYTC (e.g. IdeaPad S540 DYTC v4),
    ///   we immediately cycle Quiet → Balance → Performance → Quiet and show the localized HUD.
    private func handleFnQThermalKey() {
        let now = Date()
        guard now.timeIntervalSince(lastFnQHandledAt) > 0.25 else { return }
        lastFnQHandledAt = now

        let prevBucket = Self.normalizeThermalBucket(thermalModeRaw)
        let useSmartFan = features.smartFanControl

        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            if self.serviceHandle == 0 {
                self.openDriverIfNeeded()
            }
            guard self.serviceHandle != 0 else { return }

            // Refresh live firmware state to see if EC already switched mode on its own
            _ = IORegistryEntrySetCFProperty(self.serviceHandle, "Update" as CFString, kCFBooleanTrue)
            let snap = self.readRegistryProperties(self.serviceHandle) ?? [:]
            let dytc = (snap["DYTC"] as? [String: Any]) ?? [:]
            var liveRaw = (dytc["PerfMode"] as? String)
                ?? (snap["ThermalMode"] as? String)
                ?? (snap["SmartFanMode"] as? String)
                ?? ""
            if liveRaw.isEmpty, let sfNum = (snap["SmartFanMode"] as? NSNumber)?.intValue {
                liveRaw = sfNum == 1 ? "Quiet" : (sfNum == 3 ? "Performance" : "Balance")
            }

            let liveBucket = liveRaw.isEmpty ? prevBucket : Self.normalizeThermalBucket(liveRaw)
            if !liveRaw.isEmpty && liveBucket != prevBucket {
                // Firmware already switched thermal mode itself — sync UI and show HUD
                self.readDriverAndSensors(triggerUpdate: false)
                DispatchQueue.main.async {
                    self.thermalModeRaw = liveRaw
                    if self.showOSD {
                        self.showThermalOSD(rawMode: liveRaw)
                    }
                }
                return
            }

            // Firmware expects software to cycle thermal mode on Fn+Q
            let target = Self.nextThermalMode(after: liveBucket)
            if useSmartFan {
                DispatchQueue.main.async {
                    self.setThermalMode(target)
                }
                return
            }

            let status = self.applyDYTCModeOnHardwareQueue(target)
            Thread.sleep(forTimeInterval: 0.05)
            self.readDriverAndSensors(triggerUpdate: true)

            DispatchQueue.main.async {
                self.lastControlStatus = (status == kIOReturnSuccess) ? "OK" : "DYTC Error"
                if self.showOSD {
                    self.showThermalOSD(rawMode: self.thermalModeRaw)
                }
            }
        }
    }

    private func sendControl(property: String, value: Any, completion: ((Bool) -> Void)? = nil) {
        DispatchQueue.main.async { self.isBusyControl = true }

        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            if self.serviceHandle == 0 {
                self.openDriverIfNeeded()
            }
            guard self.serviceHandle != 0 else {
                DispatchQueue.main.async {
                    self.isBusyControl = false
                    self.lastControlStatus = "Kext offline"
                    completion?(false)
                }
                return
            }

            let reqID = UUID().uuidString
            let payload: NSDictionary = [
                "Property": property,
                "Value": value,
                "RequestID": reqID
            ]

            let transport = IORegistryEntrySetCFProperty(self.serviceHandle, "ControlRequest" as CFString, payload)
            var snapshot = self.readRegistryProperties(self.serviceHandle)
            var result = (snapshot?["LastControlResult"] as? [String: Any]) ?? [:]
            var correlated = (result["RequestID"] as? String) == reqID
            let status = (result["Status"] as? NSNumber)?.uint32Value ?? UInt32.max
            let readbackPending = (result["ReadbackPending"] as? Bool) == true
            var confirmed = (transport == kIOReturnSuccess && correlated && status == 0 && !readbackPending)

            if transport == kIOReturnSuccess && correlated && readbackPending {
                for _ in 0..<10 {
                    Thread.sleep(forTimeInterval: 0.08)
                    _ = IORegistryEntrySetCFProperty(self.serviceHandle, "Update" as CFString, kCFBooleanTrue)
                    snapshot = self.readRegistryProperties(self.serviceHandle)
                    result = (snapshot?["LastControlResult"] as? [String: Any]) ?? [:]
                    correlated = (result["RequestID"] as? String) == reqID
                    guard correlated else { break }
                    if let actual = snapshot?[property] as? NSNumber,
                       let target = value as? NSNumber,
                       actual == target {
                        confirmed = true
                        break
                    }
                }
            } else if !correlated {
                // Fallback for legacy YogaSMC.kext without ControlRequest wrapper
                let directVal: CFTypeRef
                if let b = value as? Bool {
                    directVal = b ? kCFBooleanTrue : kCFBooleanFalse
                } else if let n = value as? NSNumber {
                    directVal = n
                } else if let s = value as? String {
                    directVal = s as CFString
                } else {
                    directVal = kCFBooleanFalse
                }
                let directStatus = IORegistryEntrySetCFProperty(self.serviceHandle, property as CFString, directVal)
                confirmed = (directStatus == kIOReturnSuccess)
            }

            self.readDriverAndSensors(triggerUpdate: true)

            DispatchQueue.main.async {
                self.isBusyControl = false
                self.lastControlStatus = confirmed ? "OK" : ((result["Reason"] as? String) ?? "Error")
                completion?(confirmed)
            }
        }
    }

    // MARK: - Hardware Hotkey Notifications (100% Localized HUD)

    func receiveNotification(event: UInt32, data: UInt32) {
        let stamp = String(format: "ev=0x%02X data=0x%02X", event, data)
        if recentEvents.count >= 12 { recentEvents.removeFirst() }
        recentEvents.append(stamp)

        triggerHotkeyPulse()

        // Handle Lenovo Star / Controls button immediately
        if (providerClass != "ThinkVPC" && event == 0x00 && data == 0x02) ||
           (providerClass == "ThinkVPC" && event == 0x1311) {
            onOpenStudioRequested?()
            return
        }

        // Handle IdeaVPC Fn+Q thermal profile hotkey (cycles DYTC if firmware doesn't switch itself)
        if providerClass != "ThinkVPC" && event == 0x00 && (data == 0x01 || data == 0x40 || data == 0x08) {
            handleFnQThermalKey()
            return
        }

        // Handle IdeaVPC keyboard backlight IMMEDIATELY on main thread (0 ms latency!)
        // Kernel sends level in low nibble (0=Off, 1=Low/Mírné, 2=Max), bit 0x10 = silent auto-restore.
        // On rapid Fn+Space presses, IdeaPad EC's 1-bit HALS flag can lag behind the 0->1->2->0 cycle
        // and repeat `2` (Max) when transitioning Max->Off; advance cleanly and verify after 240 ms.
        if providerClass != "ThinkVPC" && (event == 0x01 || event == 0x0C) {
            if (data & 0x10) != 0 { return }

            let now = Date()
            let dt = now.timeIntervalSince(lastBacklightEventAt)
            let reported = max(0, min(2, Int(data & 0x0F)))

            // Deduplicate simultaneous vpc_bit 1 + vpc_bit 12 double-fire for the exact same keypress
            if dt < 0.055 && event != lastBacklightEventCode && reported == self.backlightLevel {
                return
            }
            lastBacklightEventAt = now
            lastBacklightEventCode = event

            let nextLevel: Int
            if reported == 0 {
                nextLevel = 0
            } else if dt < 1.5 && reported == self.backlightLevel {
                // Rapid press where EC HALS 1-bit flag lagged: advance 0->1->2->0 deterministically
                nextLevel = (self.backlightLevel + 1) % 3
            } else {
                nextLevel = reported
            }

            self.backlightLevel = nextLevel
            if self.showOSD {
                self.showBacklightOSD(level: nextLevel)
            }

            // Reconcile with EC HALS once rapid pressing settles (240 ms)
            backlightVerifyWorkItem?.cancel()
            let verify = DispatchWorkItem { [weak self] in
                guard let self = self else { return }
                self.hardwareQueue.async { [weak self] in
                    guard let self = self, self.serviceHandle != 0 else { return }
                    _ = IORegistryEntrySetCFProperty(self.serviceHandle, "Update" as CFString, kCFBooleanTrue)
                    let snap = self.readRegistryProperties(self.serviceHandle) ?? [:]
                    guard let hwLevel = (snap["BacklightLevel"] as? NSNumber)?.intValue else { return }
                    let clamped = max(0, min(2, hwLevel))
                    DispatchQueue.main.async {
                        // Only override if hardware clearly confirms Off (0) vs On (>0) mismatch
                        if (clamped == 0 && self.backlightLevel != 0) || (clamped > 0 && self.backlightLevel == 0) {
                            self.backlightLevel = clamped
                            if self.showOSD {
                                self.showBacklightOSD(level: clamped)
                            }
                        }
                    }
                }
            }
            backlightVerifyWorkItem = verify
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24, execute: verify)
            return
        }

        // Handle IdeaVPC FnLock IMMEDIATELY on main thread (data = 0/1)
        if providerClass != "ThinkVPC" && event == 0x11 {
            let enabled = (data != 0)
            self.fnLockMode = enabled
            if self.showOSD {
                self.showFnLockOSD(enabled: enabled)
            }
            return
        }

        // For Fn+Q thermal & other events, refresh registry state quickly without blocking main thread
        hardwareQueue.async { [weak self] in
            guard let self = self else { return }
            self.readDriverAndSensors(triggerUpdate: true)

            DispatchQueue.main.async {
                guard self.showOSD else { return }
                self.dispatchLocalizedOSD(event: event, data: data)
            }
        }
    }

    private func triggerHotkeyPulse() {
        pulseWorkItem?.cancel()
        hotkeyPulse = true
        onStatusIconShouldUpdate?()
        let item = DispatchWorkItem { [weak self] in
            self?.hotkeyPulse = false
            self?.onStatusIconShouldUpdate?()
        }
        pulseWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8, execute: item)
    }

    private func dispatchLocalizedOSD(event: UInt32, data: UInt32) {
        let t = l10n
        if providerClass == "ThinkVPC" {
            switch event {
            case 0x1012:
                showBacklightOSD(level: backlightLevel)
            case 0x101B:
                OSDManager.shared.show(icon: "mic.slash.fill", title: t.osdMicMute, subtitle: t.readyLabel, accent: PlomaPalette.rose)
            case 0x6005:
                showThermalOSD(rawMode: thermalModeRaw)
            case 0x6060:
                showFnLockOSD(enabled: fnLockMode)
            case 0x60C0:
                showYogaModeOSD(mode: Int(data), isThinkPad: true)
            default:
                break
            }
            return
        }

        // IdeaVPC / YogaVPC events
        switch event {
        case 0x00:
            if data == 0x01 || data == 0x40 {
                showThermalOSD(rawMode: thermalModeRaw)
            }
        case 0x01, 0x0C:
            showBacklightOSD(level: backlightLevel)
        case 0x02:
            let on = (data != 0)
            OSDManager.shared.show(
                icon: on ? "display" : "moon.fill",
                title: on ? t.osdScreenOn : t.osdScreenOff,
                subtitle: effectiveModelName,
                accent: PlomaPalette.violet,
                isActive: on
            )
        case 0x05:
            let on = (data != 0)
            OSDManager.shared.show(
                icon: on ? "rectangle.and.hand.point.up.left.fill" : "hand.raised.slash.fill",
                title: on ? t.osdTouchpadOn : t.osdTouchpadOff,
                subtitle: t.capTouchpad,
                accent: on ? PlomaPalette.emerald : PlomaPalette.amber,
                isActive: on
            )
        case 0x0A:
            OSDManager.shared.show(
                icon: "rectangle.and.hand.point.up.left.fill",
                title: t.osdTouchpadOn,
                subtitle: t.capTouchpad,
                accent: PlomaPalette.emerald,
                isActive: true
            )
        case 0x07:
            OSDManager.shared.show(
                icon: "camera.fill",
                title: t.capCamera,
                subtitle: effectiveModelName,
                accent: PlomaPalette.violet,
                isActive: true
            )
        case 0x08:
            OSDManager.shared.show(
                icon: "mic.slash.fill",
                title: t.osdMicMute,
                subtitle: effectiveModelName,
                accent: PlomaPalette.rose,
                isActive: true
            )
        case 0x0D:
            OSDManager.shared.show(
                icon: "airplane",
                title: t.osdAirplane,
                subtitle: effectiveModelName,
                accent: PlomaPalette.sky,
                isActive: true
            )
        case 0x10:
            showYogaModeOSD(mode: Int(data), isThinkPad: false)
        case 0x11:
            showFnLockOSD(enabled: fnLockMode)
        default:
            break
        }
    }

    // MARK: - Reusable Localized OSD Triggers (also used by Preview buttons)

    func showBacklightOSD(level: Int) {
        let t = l10n
        let clamped = max(0, min(2, level))
        OSDManager.shared.show(
            icon: clamped == 0 ? "light.min" : (clamped == 1 ? "light.max" : "sun.max.fill"),
            title: t.keyboardBacklight,
            subtitle: t.backlightLevelText(clamped),
            accent: PlomaPalette.violet,
            level: clamped,
            maxLevel: 2,
            isActive: clamped > 0
        )
    }

    func showThermalOSD(rawMode: String) {
        let t = l10n
        let lower = rawMode.lowercased()
        let step: Int
        let icon: String
        let accent: Color
        if lower.contains("quiet") || lower.contains("low") {
            step = 1
            icon = "leaf.fill"
            accent = PlomaPalette.emerald
        } else if lower.contains("perf") || lower.contains("extreme") || lower.contains("high") {
            step = 3
            icon = "flame.fill"
            accent = PlomaPalette.rose
        } else {
            step = 2
            icon = "gauge.with.dots.needle.50percent"
            accent = PlomaPalette.violet
        }
        OSDManager.shared.show(
            icon: icon,
            title: t.thermalProfile,
            subtitle: t.thermalModeText(rawMode),
            accent: accent,
            level: step,
            maxLevel: 3,
            isActive: true
        )
    }

    func showFnLockOSD(enabled: Bool) {
        let t = l10n
        OSDManager.shared.show(
            icon: enabled ? "lock.fill" : "lock.open.fill",
            title: t.fnLockTitle,
            subtitle: enabled ? t.onLabel : t.offLabel,
            accent: enabled ? PlomaPalette.violet : PlomaPalette.sky,
            isActive: enabled
        )
    }

    func showMicMutePreviewOSD() {
        let t = l10n
        OSDManager.shared.show(
            icon: "mic.slash.fill",
            title: t.osdMicMute,
            subtitle: effectiveModelName,
            accent: PlomaPalette.rose,
            isActive: true
        )
    }

    private func showYogaModeOSD(mode: Int, isThinkPad: Bool) {
        let t = l10n
        let label: String
        let icon: String
        if isThinkPad {
            switch mode {
            case 1: label = t.osdYogaLaptop; icon = "laptopcomputer"
            case 3: label = t.osdYogaTablet; icon = "ipad"
            case 4: label = t.osdYogaStand; icon = "ipad.landscape"
            case 5: label = t.osdYogaTent; icon = "triangle"
            default: label = t.osdYogaLaptop; icon = "laptopcomputer"
            }
        } else {
            switch mode {
            case 1: label = t.osdYogaLaptop; icon = "laptopcomputer"
            case 2: label = t.osdYogaTablet; icon = "ipad"
            case 3: label = t.osdYogaStand; icon = "ipad.landscape"
            case 4: label = t.osdYogaTent; icon = "triangle"
            default: label = t.osdYogaLaptop; icon = "laptopcomputer"
            }
        }
        OSDManager.shared.show(icon: icon, title: label, subtitle: effectiveModelName, accent: PlomaPalette.violet, isActive: true)
    }

    // MARK: - Launch at Login (Silent Menu-Bar LaunchAgent)

    private static var launchAgentURL: URL {
        FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/LaunchAgents/io.github.conradzn.lensmc.plist")
    }

    static func readLaunchAtLoginState() -> Bool {
        if FileManager.default.fileExists(atPath: launchAgentURL.path) {
            return true
        }
        if #available(macOS 13.0, *) {
            return SMAppService.mainApp.status == .enabled
        }
        return false
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        let fm = FileManager.default
        let url = Self.launchAgentURL
        if enabled {
            // Unregister legacy SMAppService entry if present to avoid double launch
            if #available(macOS 13.0, *) {
                try? SMAppService.mainApp.unregister()
            }
            let dir = url.deletingLastPathComponent()
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
            let execPath = Bundle.main.executablePath ?? "/Applications/LenSMC.app/Contents/MacOS/LenSMC"
            let plist: [String: Any] = [
                "Label": "io.github.conradzn.lensmc",
                "ProgramArguments": [execPath, "--background"],
                "RunAtLoad": true,
                "KeepAlive": false,
                "ProcessType": "Interactive"
            ]
            if let data = try? PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0) {
                try? data.write(to: url, options: .atomic)
            }
        } else {
            try? fm.removeItem(at: url)
            if #available(macOS 13.0, *) {
                try? SMAppService.mainApp.unregister()
            }
        }
        launchAtLogin = Self.readLaunchAtLoginState()
    }

    // MARK: - GitHub Release Update Checker

    func checkForUpdates() {
        guard updateState != .checking else { return }
        updateState = .checking

        guard let url = URL(string: "https://api.github.com/repos/ConradZn/LenSMC/releases/latest") else {
            updateState = .failed
            return
        }
        var req = URLRequest(url: url)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("LenSMC/\(currentAppVersion)", forHTTPHeaderField: "User-Agent")
        req.timeoutInterval = 12

        URLSession.shared.dataTask(with: req) { [weak self] data, resp, err in
            guard let self = self else { return }
            let httpOK = (resp as? HTTPURLResponse).map { (200...299).contains($0.statusCode) } ?? false
            guard err == nil, httpOK, let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let rawTag = json["tag_name"] as? String else {
                DispatchQueue.main.async { self.updateState = .failed }
                return
            }
            let latest = rawTag.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
            let htmlURLStr = (json["html_url"] as? String) ?? "https://github.com/ConradZn/LenSMC/releases/latest"
            let releaseURL = URL(string: htmlURLStr) ?? URL(string: "https://github.com/ConradZn/LenSMC/releases/latest")!
            let newer = Self.isVersion(latest, newerThan: self.currentAppVersion)
            DispatchQueue.main.async {
                if newer {
                    self.updateState = .available(version: latest, url: releaseURL)
                } else {
                    self.updateState = .upToDate(version: latest)
                }
            }
        }.resume()
    }

    private static func isVersion(_ a: String, newerThan b: String) -> Bool {
        let pa = a.split(separator: ".").map { Int($0.filter(\.isNumber)) ?? 0 }
        let pb = b.split(separator: ".").map { Int($0.filter(\.isNumber)) ?? 0 }
        let n = max(pa.count, pb.count)
        for i in 0..<n {
            let va = i < pa.count ? pa[i] : 0
            let vb = i < pb.count ? pb[i] : 0
            if va != vb { return va > vb }
        }
        return false
    }

    // MARK: - Diagnostics & Helpers

    func diagnosticReportText() -> String {
        var lines: [String] = []
        lines.append("LenSMC Diagnostic Report")
        lines.append("========================")
        lines.append("Model: \(effectiveModelName) (\(modelInfo.machineType.isEmpty ? "N/A" : modelInfo.machineType))")
        lines.append("Detection Source: \(modelInfo.detectionSource)")
        lines.append("CPU: \(modelInfo.cpuBrand)")
        lines.append("PCI Fingerprint: \(modelInfo.primaryPCISubsystems.joined(separator: ", "))")
        lines.append("ACPI Provider: \(providerClass.isEmpty ? "None" : providerClass) · Notifications: \(isNotificationsActive ? "Active" : "Passive")")
        lines.append("Kext Version: \(driverVersion.isEmpty ? "Unknown" : driverVersion)")
        lines.append("DSDT Table: \(dsdtTableID.isEmpty ? "Unknown" : dsdtTableID)")
        lines.append("Thermal Profile: \(thermalModeRaw) \(dytcRevision)")
        lines.append("Backlight: \(backlightLevel) | FnLock: \(fnLockMode) | Conservation: \(conservationMode) | RapidCharge: \(rapidChargeMode) | AlwaysOnUSB: \(alwaysOnUSBState)")
        if let cpu = cpuTempC { lines.append(String(format: "CPU Temp: %.1f °C (%@)", cpu, cpuSensorKey)) }
        if let batT = batteryTempC { lines.append(String(format: "Battery Temp: %.1f °C", batT)) }
        lines.append("Battery: \(battery.percent)% | Health: \(battery.healthPercent.map { String(format: "%.1f%%", $0) } ?? "N/A") | Cycles: \(battery.cycleCount.map(String.init) ?? "N/A")")
        if !recentEvents.isEmpty {
            lines.append("Recent EC Events: \(recentEvents.joined(separator: ", "))")
        }
        return lines.joined(separator: "\n")
    }

    private static func serviceExists(_ className: String) -> Bool {
        let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(className))
        if svc != 0 {
            IOObjectRelease(svc)
            return true
        }
        return false
    }

    private static func extractDriverVersion(from props: [String: Any]) -> String {
        if let info = props["VersionInfo"] as? String, !info.isEmpty { return info }
        if let build = props["Build"] as? String, !build.isEmpty { return build }
        if let v = props["CFBundleShortVersionString"] as? String, !v.isEmpty { return v }
        return "LenSMC / YogaSMC"
    }

    private static func readDSDTTableID() -> String {
        let expert = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleACPIPlatformExpert"))
        guard expert != 0 else { return "" }
        defer { IOObjectRelease(expert) }
        guard let tables = IORegistryEntryCreateCFProperty(expert, "ACPI Tables" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? [String: Data],
              let dsdt = tables["DSDT"], dsdt.count >= 24 else {
            return ""
        }
        let oemID = String(bytes: dsdt[10..<16], encoding: .ascii)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let tableID = String(bytes: dsdt[16..<24], encoding: .ascii)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return [oemID, tableID].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

enum LenUpdateState: Equatable {
    case idle
    case checking
    case upToDate(version: String)
    case available(version: String, url: URL)
    case failed
}
