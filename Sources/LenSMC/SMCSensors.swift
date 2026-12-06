import Foundation
import IOKit
import Darwin

struct SMCSensorReading: Equatable {
    let celsius: Double
    let key: String
    let source: String
}

/// Reads live CPU, GPU, and auxiliary temperature sensors directly from AppleSMC via IOKit.
final class AppleSMCReader {
    private var connection: io_connect_t = 0
    private var cpuKeys: [String] = []
    private var gpuKeys: [String] = []
    private var batKeys: [String] = []
    private var keyInfo: [String: (size: Int, type: String)] = [:]
    private var nextDiscovery = Date.distantPast
    private var isAMD = false

    private func uint32(_ data: [UInt8], _ offset: Int) -> UInt32 {
        (0..<4).reduce(0) { $0 | UInt32(data[offset + $1]) << UInt32($1 * 8) }
    }

    private func write(_ value: UInt32, into data: inout [UInt8], at offset: Int) {
        for n in 0..<4 {
            data[offset + n] = UInt8(truncatingIfNeeded: value >> (n * 8))
        }
    }

    private func fourCC(_ key: String) -> UInt32 {
        key.utf8.reduce(0) { ($0 << 8) | UInt32($1) }
    }

    private func fourCCString(_ value: UInt32) -> String {
        String(bytes: (0..<4).map { UInt8(truncatingIfNeeded: value >> ((3 - $0) * 8)) }, encoding: .ascii) ?? ""
    }

    private func call(key: String = "", command: UInt8, index: UInt32 = 0, size: Int = 0) -> [UInt8]? {
        guard connection != 0 else { return nil }
        var input = [UInt8](repeating: 0, count: 80)
        write(fourCC(key), into: &input, at: 0)
        write(UInt32(size), into: &input, at: 28)
        input[42] = command
        write(index, into: &input, at: 44)

        var output = [UInt8](repeating: 0, count: 80)
        var outputSize = output.count
        let status = input.withUnsafeBytes { inBuf in
            output.withUnsafeMutableBytes { outBuf in
                IOConnectCallStructMethod(connection, 2, inBuf.baseAddress, inBuf.count, outBuf.baseAddress, &outputSize)
            }
        }
        guard status == kIOReturnSuccess, outputSize == 80, output[40] == 0 else { return nil }
        return output
    }

    private func readKey(_ key: String) -> (String, [UInt8])? {
        if keyInfo[key] == nil {
            guard let res = call(key: key, command: 9) else { return nil }
            let size = Int(uint32(res, 28))
            guard (1...32).contains(size) else { return nil }
            keyInfo[key] = (size, fourCCString(uint32(res, 32)))
        }
        guard let desc = keyInfo[key],
              let res = call(key: key, command: 5, size: desc.size) else { return nil }
        return (desc.type, Array(res[48..<(48 + desc.size)]))
    }

    private static func decodeSP78(type: String, bytes: [UInt8]) -> Double? {
        guard type == "sp78", bytes.count == 2 else { return nil }
        let raw = Int16(bitPattern: (UInt16(bytes[0]) << 8) | UInt16(bytes[1]))
        let c = Double(raw) / 256.0
        return (c > 0 && c < 140) ? c : nil
    }

    private func providerExists(_ name: String) -> Bool {
        let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(name))
        if svc != 0 {
            IOObjectRelease(svc)
            return true
        }
        return false
    }

    private func discoverIfNeeded() {
        if connection != 0 && (!cpuKeys.isEmpty || !gpuKeys.isEmpty) { return }
        guard Date() >= nextDiscovery else { return }
        nextDiscovery = Date().addingTimeInterval(10)

        if connection == 0 {
            let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSMC"))
            guard service != 0 else { return }
            defer { IOObjectRelease(service) }
            guard IOServiceOpen(service, mach_task_self_, 0, &connection) == kIOReturnSuccess else {
                connection = 0
                return
            }
        }

        guard let countTuple = readKey("#KEY"), countTuple.1.count == 4 else { return }
        let count = countTuple.1.reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        guard count > 0, count <= 4096 else { return }

        var available = Set<String>()
        var foundGPU: [String] = []
        for idx in 0..<count {
            guard let res = call(command: 8, index: idx) else { continue }
            let key = fourCCString(uint32(res, 0))
            available.insert(key)
            if key.range(of: "^TG[0-9A-F][DP]$", options: .regularExpression) != nil {
                foundGPU.append(key)
            }
        }
        foundGPU.sort()

        isAMD = providerExists("SMCAMDProcessor") || providerExists("SMCProcessorAMD")
        let preferredCPU = isAMD ? ["TC0E", "TC0F", "TC0P", "TC0T"] : ["TC0P", "TC0D", "TC0E", "TC0F", "TC0T", "TC0C"]
        cpuKeys = preferredCPU.filter { available.contains($0) }
        gpuKeys = foundGPU
        batKeys = ["TB0T", "TB1T", "TB2T"].filter { available.contains($0) }
    }

    func readCPU() -> SMCSensorReading? {
        discoverIfNeeded()
        for key in cpuKeys {
            if let (type, bytes) = readKey(key), let c = Self.decodeSP78(type: type, bytes: bytes) {
                return SMCSensorReading(celsius: c, key: key, source: "SMC / \(key)")
            }
        }
        return nil
    }

    func readGPU() -> SMCSensorReading? {
        discoverIfNeeded()
        for key in gpuKeys {
            if let (type, bytes) = readKey(key), let c = Self.decodeSP78(type: type, bytes: bytes) {
                return SMCSensorReading(celsius: c, key: key, source: "SMC / \(key)")
            }
        }
        return nil
    }

    func readBatterySMC() -> SMCSensorReading? {
        discoverIfNeeded()
        for key in batKeys {
            if let (type, bytes) = readKey(key), let c = Self.decodeSP78(type: type, bytes: bytes) {
                return SMCSensorReading(celsius: c, key: key, source: "SMC / \(key)")
            }
        }
        return nil
    }

    func close() {
        if connection != 0 {
            IOServiceClose(connection)
            connection = 0
        }
        cpuKeys = []
        gpuKeys = []
        batKeys = []
        keyInfo = [:]
    }

    deinit {
        close()
    }
}

/// Live battery telemetry snapshot from AppleSmartBattery IORegistry service.
struct LiveBatteryInfo: Equatable {
    let installed: Bool
    let percent: Int
    let currentmAh: Int?
    let maxmAh: Int?
    let designmAh: Int?
    let externalPower: Bool
    let isCharging: Bool
    let fullyCharged: Bool
    let milliamps: Int?
    let voltage: Double?
    let temperatureC: Double?
    let cycleCount: Int?
    let adapterWatts: Int?
    let timeRemainingMin: Int?
    let manufacturer: String?
    let deviceName: String?

    var healthPercent: Double? {
        guard let maxCap = maxmAh, let design = designmAh, design > 0 else { return nil }
        return min(100.0, Double(maxCap) / Double(design) * 100.0)
    }

    var watts: Double? {
        guard let v = voltage, let ma = milliamps else { return nil }
        return v * Double(ma) / 1000.0
    }

    static let empty = LiveBatteryInfo(
        installed: false,
        percent: 0,
        currentmAh: nil,
        maxmAh: nil,
        designmAh: nil,
        externalPower: false,
        isCharging: false,
        fullyCharged: false,
        milliamps: nil,
        voltage: nil,
        temperatureC: nil,
        cycleCount: nil,
        adapterWatts: nil,
        timeRemainingMin: nil,
        manufacturer: nil,
        deviceName: nil
    )

    static func read() -> LiveBatteryInfo? {
        let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"))
        guard service != 0 else { return nil }
        defer { IOObjectRelease(service) }

        var unmanagedProps: Unmanaged<CFMutableDictionary>?
        guard IORegistryEntryCreateCFProperties(service, &unmanagedProps, kCFAllocatorDefault, 0) == kIOReturnSuccess,
              let props = unmanagedProps?.takeRetainedValue() as? [String: Any] else {
            return nil
        }

        let nested = (props["BatteryData"] as? [String: Any]) ?? [:]

        func num(_ key: String) -> Double? {
            guard let n = (props[key] ?? nested[key]) as? NSNumber,
                  CFGetTypeID(n) != CFBooleanGetTypeID() else { return nil }
            let v = n.doubleValue
            return v.isFinite ? v : nil
        }

        func cap(_ key: String) -> Int? {
            guard let v = num(key), v >= 0, v <= 1_000_000 else { return nil }
            return Int(v.rounded())
        }

        func str(_ key: String) -> String? {
            guard let s = (props[key] ?? nested[key]) as? String else { return nil }
            let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        let rawCur = cap("AppleRawCurrentCapacity")
        let rawMax = cap("AppleRawMaxCapacity").flatMap { $0 > 0 ? $0 : nil }
        let normCur = cap("CurrentCapacity")
        let normMax = cap("MaxCapacity").flatMap { $0 > 0 ? $0 : nil }

        let currentmAh = rawCur ?? (normMax != 100 ? normCur : nil)
        let maxmAh = rawMax ?? (normMax != 100 ? normMax : nil)
        let designmAh = cap("DesignCapacity").flatMap { $0 > 0 ? $0 : nil }

        let percent: Int
        if let c = rawCur, let m = rawMax, m > 0 {
            percent = Int(min(100, max(0, (Double(c) / Double(m) * 100.0).rounded())))
        } else if let c = normCur, let m = normMax, m > 0 {
            percent = Int(min(100, max(0, (Double(c) / Double(m) * 100.0).rounded())))
        } else {
            percent = 0
        }

        let installed = (props["BatteryInstalled"] as? Bool) ?? true
        let externalPower = (props["ExternalConnected"] as? Bool) ?? false
        let isCharging = (props["IsCharging"] as? Bool) ?? false
        let fullyCharged = (props["FullyCharged"] as? Bool) ?? false

        let rawAmp = num("InstantAmperage") ?? num("Amperage")
        let signedAmp = rawAmp.map { v -> Double in
            if (32768.0...65535.0).contains(v) { return v - 65536.0 }
            if (2147483648.0...4294967295.0).contains(v) { return v - 4294967296.0 }
            return v
        }
        let milliamps = signedAmp.flatMap { (-100_000...100_000).contains($0) ? Int($0) : nil }
        let voltage = num("Voltage").flatMap { (1...100_000).contains($0) ? $0 / 1000.0 : nil }

        let tempC = num("Temperature").flatMap { v -> Double? in
            let c = v / 10.0 - 273.15
            return (-20.0...110.0).contains(c) ? c : nil
        }

        let cycleCount = cap("CycleCount").flatMap { $0 <= 100_000 ? $0 : nil }
        let adapterDict = props["AdapterDetails"] as? [String: Any]
        let adapterWatts = ((adapterDict?["Watts"] as? NSNumber)?.intValue).flatMap { ($0 > 0 && $0 < 2000) ? $0 : nil }

        func validMin(_ key: String) -> Int? {
            guard let v = num(key), v > 0, v < 0x8000 else { return nil }
            return Int(v)
        }
        let timeRem = isCharging ? validMin("AvgTimeToFull") : (validMin("AvgTimeToEmpty") ?? validMin("TimeRemaining"))

        return LiveBatteryInfo(
            installed: installed,
            percent: percent,
            currentmAh: currentmAh,
            maxmAh: maxmAh,
            designmAh: designmAh,
            externalPower: externalPower,
            isCharging: isCharging,
            fullyCharged: fullyCharged,
            milliamps: milliamps,
            voltage: voltage,
            temperatureC: tempC,
            cycleCount: cycleCount,
            adapterWatts: adapterWatts,
            timeRemainingMin: timeRem,
            manufacturer: str("Manufacturer"),
            deviceName: str("DeviceName")
        )
    }
}
