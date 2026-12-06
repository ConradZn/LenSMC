import Foundation
import IOKit
import Darwin

struct LenovoModelInfo: Equatable {
    let displayName: String
    let series: String          // IdeaPad, Yoga, ThinkPad, Legion, LOQ, ThinkBook
    let machineType: String     // e.g. "81ND"
    let detectionSource: String // e.g. "PCI Host Bridge + IGPU"
    let cpuBrand: String
    let primaryPCISubsystems: [String]
}

/// Smart multi-signal Lenovo hardware detector that fixes false matches on Intel laptops
/// (such as shared PCH IMEI IDs like 17aa:3805) by prioritizing motherboard-specific
/// Host Bridge / IGPU / LPC PCI subsystem IDs and enforcing strict Intel vs. AMD platform guards.
enum LenovoModelDatabase {
    struct Signature {
        let model: String
        let series: String
        let machineType: String
        let platform: Platform // .intel, .amd, .any
        let primaryPCIs: [String] // Host Bridge (MCHC), IGPU, LPC
        let secondaryPCIs: [String]
        let cpuHints: [String] // Optional CPU substring hints
    }

    enum Platform {
        case intel
        case amd
        case any
    }

    // Verified Lenovo machine type catalog (65+ popular Hackintosh & modern Lenovo laptops)
    static let machineTypes: [String: (model: String, series: String, platform: Platform)] = [
        // IdeaPad S / C / L / Slim / Flex / Gaming series
        "81ND": ("Lenovo IdeaPad S540-14IWL", "IdeaPad", .intel),
        "81NE": ("Lenovo IdeaPad S540-15IWL", "IdeaPad", .intel),
        "81NF": ("Lenovo IdeaPad S540-14IWL Touch", "IdeaPad", .intel),
        "81NG": ("Lenovo IdeaPad S540-14IML", "IdeaPad", .intel),
        "81NH": ("Lenovo IdeaPad S540-14API", "IdeaPad", .amd),
        "81N7": ("Lenovo IdeaPad S340-14IWL", "IdeaPad", .intel),
        "81N8": ("Lenovo IdeaPad S340-15IWL", "IdeaPad", .intel),
        "81VV": ("Lenovo IdeaPad S340-14IIL", "IdeaPad", .intel),
        "81VW": ("Lenovo IdeaPad S340-15IIL", "IdeaPad", .intel),
        "81NB": ("Lenovo IdeaPad S340-14API", "IdeaPad", .amd),
        "81NC": ("Lenovo IdeaPad S340-15API", "IdeaPad", .amd),
        "81N4": ("Lenovo IdeaPad C340-14IWL", "IdeaPad", .intel),
        "81N5": ("Lenovo IdeaPad C340-15IWL", "IdeaPad", .intel),
        "81N6": ("Lenovo IdeaPad C340-14API", "IdeaPad", .amd),
        "81RL": ("Lenovo IdeaPad C340-14IML", "IdeaPad", .intel),
        "81MV": ("Lenovo IdeaPad S145-15IWL", "IdeaPad", .intel),
        "81MU": ("Lenovo IdeaPad S145-14IWL", "IdeaPad", .intel),
        "81W8": ("Lenovo IdeaPad 3 15IIL05", "IdeaPad", .intel),
        "81WE": ("Lenovo IdeaPad 3 15IIL05", "IdeaPad", .intel),
        "81WD": ("Lenovo IdeaPad 3 14IIL05", "IdeaPad", .intel),
        "81W1": ("Lenovo IdeaPad 3 15ADA05", "IdeaPad", .amd),
        "82H8": ("Lenovo IdeaPad 3 15ITL6", "IdeaPad", .intel),
        "82KU": ("Lenovo IdeaPad 3 15ALC6", "IdeaPad", .amd),
        "81YH": ("Lenovo IdeaPad 5 14IIL05", "IdeaPad", .intel),
        "81YK": ("Lenovo IdeaPad 5 15IIL05", "IdeaPad", .intel),
        "81YM": ("Lenovo IdeaPad 5 14ARE05", "IdeaPad", .amd),
        "81YQ": ("Lenovo IdeaPad 5 15ARE05", "IdeaPad", .amd),
        "82FE": ("Lenovo IdeaPad 5 14ITL05", "IdeaPad", .intel),
        "82FG": ("Lenovo IdeaPad 5 15ITL05", "IdeaPad", .intel),
        "82LM": ("Lenovo IdeaPad 5 14ALC05", "IdeaPad", .amd),
        "82LN": ("Lenovo IdeaPad 5 15ALC05", "IdeaPad", .amd),
        "81LK": ("Lenovo IdeaPad L340-15IRH Gaming", "IdeaPad", .intel),
        "81LL": ("Lenovo IdeaPad L340-17IRH Gaming", "IdeaPad", .intel),
        "81Y4": ("Lenovo IdeaPad Gaming 3 15IMH05", "IdeaPad", .intel),
        "82EY": ("Lenovo IdeaPad Gaming 3 15ARH05", "IdeaPad", .amd),
        "82K1": ("Lenovo IdeaPad Gaming 3 15IHU6", "IdeaPad", .intel),
        "82K2": ("Lenovo IdeaPad Gaming 3 15ACH6", "IdeaPad", .amd),
        "81X1": ("Lenovo IdeaPad Flex 5 14IIL05", "IdeaPad", .intel),
        "81X2": ("Lenovo IdeaPad Flex 5 14ARE05", "IdeaPad", .amd),
        "82HS": ("Lenovo IdeaPad Flex 5 14ITL05", "IdeaPad", .intel),

        // Yoga series
        "81Q9": ("Lenovo Yoga C940-14IIL", "Yoga", .intel),
        "81TE": ("Lenovo Yoga C940-15IRH", "Yoga", .intel),
        "81TC": ("Lenovo Yoga C740-14IML", "Yoga", .intel),
        "81TD": ("Lenovo Yoga C740-15IML", "Yoga", .intel),
        "81UE": ("Lenovo Yoga C640-13IML", "Yoga", .intel),
        "81JR": ("Lenovo Yoga C930-13IKB", "Yoga", .intel),
        "81CT": ("Lenovo Yoga 730-13IKB", "Yoga", .intel),
        "81CU": ("Lenovo Yoga 730-15IKB", "Yoga", .intel),
        "82A1": ("Lenovo Yoga Slim 7 14IIL05", "Yoga", .intel),
        "82A2": ("Lenovo Yoga Slim 7 14ARE05", "Yoga", .amd),
        "82A3": ("Lenovo Yoga Slim 7 14ITL05", "Yoga", .intel),
        "82A8": ("Lenovo Yoga Slim 7 14ARE05", "Yoga", .amd),
        "82BH": ("Lenovo Yoga 7 14ITL5", "Yoga", .intel),
        "82BG": ("Lenovo Yoga 9 14ITL5", "Yoga", .intel),
        "82CY": ("Lenovo Yoga Slim 7 Pro 14ACH5", "Yoga", .amd),

        // Legion & LOQ series
        "81SX": ("Lenovo Legion Y540-15IRH", "Legion", .intel),
        "81UH": ("Lenovo Legion Y740-15IRH", "Legion", .intel),
        "81Y6": ("Lenovo Legion 5 15IMH05H", "Legion", .intel),
        "82AU": ("Lenovo Legion 5 15IMH05", "Legion", .intel),
        "82B1": ("Lenovo Legion 5 15ARH05H", "Legion", .amd),
        "82B5": ("Lenovo Legion 5 15ARH05", "Legion", .amd),
        "82JH": ("Lenovo Legion 5 15ITH6H", "Legion", .intel),
        "82JW": ("Lenovo Legion 5 15ACH6", "Legion", .amd),
        "82JQ": ("Lenovo Legion 5 Pro 16ACH6H", "Legion", .amd),
        "82JD": ("Lenovo Legion 5 Pro 16ITH6H", "Legion", .intel),
        "82N6": ("Lenovo Legion 7 16ACHg6", "Legion", .amd),
        "82K6": ("Lenovo Legion 7 16ITHg6", "Legion", .intel),
        "82RF": ("Lenovo Legion 5 Pro 16IAH7H", "Legion", .intel),
        "82RG": ("Lenovo Legion 5 Pro 16ARH7H", "Legion", .amd),
        "82WK": ("Lenovo Legion Pro 5 16IRX8", "Legion", .intel),
        "82WM": ("Lenovo Legion Pro 5 16ARX8", "Legion", .amd),
        "82XV": ("Lenovo LOQ 15IRH8", "LOQ", .intel),
        "82XT": ("Lenovo LOQ 15APH8", "LOQ", .amd),

        // ThinkPad series
        "20L5": ("Lenovo ThinkPad T480", "ThinkPad", .intel),
        "20L6": ("Lenovo ThinkPad T480", "ThinkPad", .intel),
        "20L7": ("Lenovo ThinkPad T480s", "ThinkPad", .intel),
        "20L8": ("Lenovo ThinkPad T480s", "ThinkPad", .intel),
        "20N2": ("Lenovo ThinkPad T490", "ThinkPad", .intel),
        "20N3": ("Lenovo ThinkPad T490", "ThinkPad", .intel),
        "20NX": ("Lenovo ThinkPad T490s", "ThinkPad", .intel),
        "20NY": ("Lenovo ThinkPad T490s", "ThinkPad", .intel),
        "20Q9": ("Lenovo ThinkPad T495", "ThinkPad", .amd),
        "20S0": ("Lenovo ThinkPad T14 Gen 1 (Intel)", "ThinkPad", .intel),
        "20S1": ("Lenovo ThinkPad T14 Gen 1 (Intel)", "ThinkPad", .intel),
        "20UD": ("Lenovo ThinkPad T14 Gen 1 (AMD)", "ThinkPad", .amd),
        "20UE": ("Lenovo ThinkPad T14 Gen 1 (AMD)", "ThinkPad", .amd),
        "20W0": ("Lenovo ThinkPad T14 Gen 2 (Intel)", "ThinkPad", .intel),
        "20XK": ("Lenovo ThinkPad T14 Gen 2 (AMD)", "ThinkPad", .amd),
        "20KH": ("Lenovo ThinkPad X1 Carbon Gen 6", "ThinkPad", .intel),
        "20KG": ("Lenovo ThinkPad X1 Carbon Gen 6", "ThinkPad", .intel),
        "20QD": ("Lenovo ThinkPad X1 Carbon Gen 7", "ThinkPad", .intel),
        "20QE": ("Lenovo ThinkPad X1 Carbon Gen 7", "ThinkPad", .intel),
        "20U9": ("Lenovo ThinkPad X1 Carbon Gen 8", "ThinkPad", .intel),
        "20UA": ("Lenovo ThinkPad X1 Carbon Gen 8", "ThinkPad", .intel),
        "20XW": ("Lenovo ThinkPad X1 Carbon Gen 9", "ThinkPad", .intel),
        "20KF": ("Lenovo ThinkPad X280", "ThinkPad", .intel),
        "20KE": ("Lenovo ThinkPad X280", "ThinkPad", .intel),
        "20Q0": ("Lenovo ThinkPad X390", "ThinkPad", .intel),
        "20Q1": ("Lenovo ThinkPad X390", "ThinkPad", .intel),
        "20T2": ("Lenovo ThinkPad X13 Gen 1 (Intel)", "ThinkPad", .intel),
        "20UF": ("Lenovo ThinkPad X13 Gen 1 (AMD)", "ThinkPad", .amd),
        "20R9": ("Lenovo ThinkPad L14 Gen 1 (Intel)", "ThinkPad", .intel),
        "20RA": ("Lenovo ThinkPad E14 Gen 1 (Intel)", "ThinkPad", .intel),
        "20TA": ("Lenovo ThinkPad E14 Gen 2 (Intel)", "ThinkPad", .intel),
        "20T6": ("Lenovo ThinkPad E14 Gen 2 (AMD)", "ThinkPad", .amd),
        "21JR": ("Lenovo ThinkPad E14 Gen 5 (AMD)", "ThinkPad", .amd),
        "21JS": ("Lenovo ThinkPad E14 Gen 5 (AMD)", "ThinkPad", .amd),
        "20MD": ("Lenovo ThinkPad P1 Gen 1", "ThinkPad", .intel),
        "20QT": ("Lenovo ThinkPad P1 Gen 2", "ThinkPad", .intel),
        "20YQ": ("Lenovo ThinkPad P15 Gen 2", "ThinkPad", .intel)
    ]

    // Verified motherboard-level PCI subsystem fingerprints (Host Bridge / IGPU / LPC — NOT shared IMEI/USB)
    static let pciSignatures: [Signature] = [
        Signature(
            model: "Lenovo IdeaPad S540-14IWL",
            series: "IdeaPad",
            machineType: "81ND",
            platform: .intel,
            primaryPCIs: ["17aa:3908", "17aa:39f2"],
            secondaryPCIs: ["17aa:39f6", "17aa:380c", "17aa:3814"],
            cpuHints: ["8145U", "8265U", "8565U"]
        ),
        Signature(
            model: "Lenovo IdeaPad S540-15IWL",
            series: "IdeaPad",
            machineType: "81NE",
            platform: .intel,
            primaryPCIs: ["17aa:39f3", "17aa:3909"],
            secondaryPCIs: [],
            cpuHints: ["8145U", "8265U", "8565U"]
        ),
        Signature(
            model: "Lenovo IdeaPad S540-14IML",
            series: "IdeaPad",
            machineType: "81NG",
            platform: .intel,
            primaryPCIs: ["17aa:3908", "17aa:39f2"],
            secondaryPCIs: [],
            cpuHints: ["10110U", "10210U", "10510U", "10710U"]
        ),
        Signature(
            model: "Lenovo IdeaPad S340-14IWL",
            series: "IdeaPad",
            machineType: "81N7",
            platform: .intel,
            primaryPCIs: ["17aa:380f", "17aa:39f5"],
            secondaryPCIs: [],
            cpuHints: ["8145U", "8265U", "8565U"]
        ),
        Signature(
            model: "Lenovo IdeaPad C340-14IWL",
            series: "IdeaPad",
            machineType: "81N4",
            platform: .intel,
            primaryPCIs: ["17aa:39e8", "17aa:39e9"],
            secondaryPCIs: [],
            cpuHints: ["8145U", "8265U", "8565U"]
        ),
        Signature(
            model: "Lenovo Yoga C940-14IIL",
            series: "Yoga",
            machineType: "81Q9",
            platform: .intel,
            primaryPCIs: ["17aa:39fe", "17aa:3a00"],
            secondaryPCIs: [],
            cpuHints: ["1035G", "1065G"]
        ),
        Signature(
            model: "Lenovo ThinkPad T480",
            series: "ThinkPad",
            machineType: "20L5",
            platform: .intel,
            primaryPCIs: ["17aa:225c", "17aa:225d"],
            secondaryPCIs: [],
            cpuHints: ["8250U", "8350U", "8550U", "8650U"]
        ),
        Signature(
            model: "Lenovo ThinkPad T480s",
            series: "ThinkPad",
            machineType: "20L7",
            platform: .intel,
            primaryPCIs: ["17aa:2258"],
            secondaryPCIs: [],
            cpuHints: ["8250U", "8350U", "8550U", "8650U"]
        ),
        Signature(
            model: "Lenovo ThinkPad T490",
            series: "ThinkPad",
            machineType: "20N2",
            platform: .intel,
            primaryPCIs: ["17aa:2279", "17aa:227a"],
            secondaryPCIs: [],
            cpuHints: ["8265U", "8365U", "8565U", "8665U"]
        ),
        Signature(
            model: "Lenovo ThinkPad X1 Carbon Gen 6",
            series: "ThinkPad",
            machineType: "20KH",
            platform: .intel,
            primaryPCIs: ["17aa:225c"],
            secondaryPCIs: ["17aa:225e"],
            cpuHints: ["8250U", "8350U", "8550U", "8650U"]
        ),
        Signature(
            model: "Lenovo ThinkPad X1 Carbon Gen 7",
            series: "ThinkPad",
            machineType: "20QD",
            platform: .intel,
            primaryPCIs: ["17aa:2292"],
            secondaryPCIs: [],
            cpuHints: ["8265U", "8365U", "8565U", "10210U", "10510U", "10710U"]
        ),
        Signature(
            model: "Lenovo ThinkPad T14 Gen 1 (Intel)",
            series: "ThinkPad",
            machineType: "20S0",
            platform: .intel,
            primaryPCIs: ["17aa:22b1"],
            secondaryPCIs: [],
            cpuHints: ["10210U", "10310U", "10510U", "10610U"]
        ),
        Signature(
            model: "Lenovo ThinkPad T14 Gen 1 (AMD)",
            series: "ThinkPad",
            machineType: "20UD",
            platform: .amd,
            primaryPCIs: ["17aa:5080"],
            secondaryPCIs: [],
            cpuHints: ["4650U", "4750U"]
        ),
        Signature(
            model: "Lenovo Legion 5 15ACH6",
            series: "Legion",
            machineType: "82JW",
            platform: .amd,
            primaryPCIs: ["17aa:3a4b", "17aa:3a4c"],
            secondaryPCIs: [],
            cpuHints: ["5600H", "5800H"]
        ),
        Signature(
            model: "Lenovo Legion 7 16ACHg6",
            series: "Legion",
            machineType: "82N6",
            platform: .amd,
            primaryPCIs: ["17aa:3a47", "17aa:3a48"],
            secondaryPCIs: [],
            cpuHints: ["5800H", "5900HX"]
        ),
        Signature(
            model: "Lenovo IdeaPad Gaming 3 15ACH6",
            series: "IdeaPad",
            machineType: "82K2",
            platform: .amd,
            primaryPCIs: ["17aa:3a58"],
            secondaryPCIs: [],
            cpuHints: ["5600H", "5800H"]
        )
    ]

    /// Detects the exact Lenovo model using multi-signal hardware forensics.
    static func detect(driverMachineType: String = "", providerClass: String = "") -> LenovoModelInfo {
        let cpu = cpuBrandString()
        let cpuUpper = cpu.uppercased()
        let isIntel = cpuUpper.contains("INTEL") || cpuUpper.contains("CORE(TM)") || cpuUpper.contains("XEON")
        let isAMD = cpuUpper.contains("AMD") || cpuUpper.contains("RYZEN")
        let platform: Platform = (isIntel && !isAMD) ? .intel : (isAMD && !isIntel) ? .amd : .any

        let (primaryPCIs, allPCIs, dmiStrings) = scanIOKitHardware()

        // 1. Check explicit driver machine type or DMI/OEM machine type codes
        var candidateCodes: [String] = []
        if driverMachineType.count >= 4 {
            candidateCodes.append(String(driverMachineType.prefix(4)).uppercased())
        }
        for s in dmiStrings {
            let tokens = s.uppercased().components(separatedBy: CharacterSet.alphanumerics.inverted)
            for tok in tokens where tok.count >= 4 {
                let code = String(tok.prefix(4))
                if machineTypes[code] != nil {
                    candidateCodes.append(code)
                }
            }
        }
        for code in candidateCodes {
            if let entry = machineTypes[code], platformCompatible(entry.platform, with: platform) {
                return LenovoModelInfo(
                    displayName: entry.model,
                    series: entry.series,
                    machineType: code,
                    detectionSource: "Machine Type (\(code))",
                    cpuBrand: cpu,
                    primaryPCISubsystems: primaryPCIs.sorted()
                )
            }
        }

        // 2. Score motherboard-level PCI subsystem signatures (Host Bridge / IGPU / LPC + CPU hints)
        var bestSig: Signature? = nil
        var bestScore = 0
        let primarySet = Set(primaryPCIs)
        let allSet = Set(allPCIs)

        for sig in pciSignatures {
            guard platformCompatible(sig.platform, with: platform) else { continue }
            var score = 0
            var matchedPrimary = 0
            for p in sig.primaryPCIs {
                if primarySet.contains(p) {
                    score += 50
                    matchedPrimary += 1
                } else if allSet.contains(p) {
                    score += 20
                }
            }
            guard matchedPrimary > 0 else { continue }

            for s in sig.secondaryPCIs where allSet.contains(s) {
                score += 10
            }
            if !sig.cpuHints.isEmpty {
                if sig.cpuHints.contains(where: { cpuUpper.contains($0.uppercased()) }) {
                    score += 35
                } else {
                    score -= 20
                }
            }
            if score > bestScore {
                bestScore = score
                bestSig = sig
            }
        }

        if let winner = bestSig, bestScore >= 40 {
            return LenovoModelInfo(
                displayName: winner.model,
                series: winner.series,
                machineType: winner.machineType,
                detectionSource: "PCI Fingerprint (\(winner.primaryPCIs.joined(separator: ", ")))",
                cpuBrand: cpu,
                primaryPCISubsystems: primaryPCIs.sorted()
            )
        }

        // 3. Fallback to explicit Lenovo OEM strings (ignoring spoofed Apple MacBookPro strings)
        let ignoredPrefixes = ["MACBOOK", "IMAC", "MACMINI", "MACPRO", "APPLE"]
        for str in dmiStrings {
            let u = str.uppercased()
            if ignoredPrefixes.contains(where: { u.hasPrefix($0) }) { continue }
            if u.contains("IDEAPAD") || u.contains("THINKPAD") || u.contains("YOGA") || u.contains("LEGION") || u.contains("LOQ") || u.contains("THINKBOOK") {
                let series = u.contains("THINKPAD") ? "ThinkPad" : u.contains("LEGION") ? "Legion" : u.contains("YOGA") ? "Yoga" : u.contains("LOQ") ? "LOQ" : "IdeaPad"
                return LenovoModelInfo(
                    displayName: str,
                    series: series,
                    machineType: "",
                    detectionSource: "OEM Firmware",
                    cpuBrand: cpu,
                    primaryPCISubsystems: primaryPCIs.sorted()
                )
            }
        }

        // 4. Clean family fallback based on active VPC provider class
        let fallbackSeries: String
        let fallbackName: String
        switch providerClass {
        case "ThinkVPC":
            fallbackSeries = "ThinkPad"
            fallbackName = "Lenovo ThinkPad"
        case "IdeaVPC":
            fallbackSeries = "IdeaPad"
            fallbackName = "Lenovo IdeaPad / Yoga"
        default:
            fallbackSeries = "Lenovo"
            fallbackName = "Lenovo Laptop"
        }
        return LenovoModelInfo(
            displayName: fallbackName,
            series: fallbackSeries,
            machineType: "",
            detectionSource: providerClass.isEmpty ? "Generic" : providerClass,
            cpuBrand: cpu,
            primaryPCISubsystems: primaryPCIs.sorted()
        )
    }

    private static func platformCompatible(_ modelPlatform: Platform, with cpuPlatform: Platform) -> Bool {
        if modelPlatform == .any || cpuPlatform == .any { return true }
        return modelPlatform == cpuPlatform
    }

    /// Scans IOKit for motherboard-identifying PCI devices (MCHC, IGPU, GFX0, LPCB, HDEF)
    /// separately from generic PCH devices so shared IMEI IDs never trigger false matches.
    private static func scanIOKitHardware() -> (primary: [String], all: [String], dmi: [String]) {
        var primary = Set<String>()
        var all = Set<String>()
        var dmi: [String] = []

        func readText(_ entry: io_registry_entry_t, key: String) -> String? {
            guard let val = IORegistryEntryCreateCFProperty(entry, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() else {
                return nil
            }
            if let s = val as? String { return s.trimmingCharacters(in: .whitespacesAndNewlines) }
            if let d = val as? Data, d.count <= 256,
               let s = String(data: d, encoding: .utf8)?.replacingOccurrences(of: "\0", with: " ").trimmingCharacters(in: .whitespacesAndNewlines),
               !s.isEmpty {
                return s
            }
            return nil
        }

        for path in ["IODeviceTree:/", "IODeviceTree:/efi/platform"] {
            let e = IORegistryEntryFromPath(kIOMainPortDefault, path)
            if e != 0 {
                for k in ["OEMProduct", "OEMBoard", "OEMVendor", "product-name", "board-product", "machine-type"] {
                    if let s = readText(e, key: k), !s.isEmpty { dmi.append(s) }
                }
                IOObjectRelease(e)
            }
        }

        let primaryDevNames: Set<String> = ["MCHC", "IGPU", "GFX0", "LPCB", "HDEF", "PXSX"]

        var iter: io_iterator_t = 0
        if IORegistryCreateIterator(kIOMainPortDefault, kIOServicePlane, IOOptionBits(kIORegistryIterateRecursively), &iter) == KERN_SUCCESS {
            defer { IOObjectRelease(iter) }
            while case let entry = IOIteratorNext(iter), entry != 0 {
                defer { IOObjectRelease(entry) }
                guard IOObjectConformsTo(entry, "IOPCIDevice") != 0 else { continue }

                var nameBuf = [CChar](repeating: 0, count: 128)
                let devName: String
                if IORegistryEntryGetName(entry, &nameBuf) == KERN_SUCCESS {
                    devName = String(cString: nameBuf).uppercased()
                } else {
                    devName = ""
                }

                func readU32(_ key: String) -> UInt32? {
                    guard let val = IORegistryEntryCreateCFProperty(entry, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() else { return nil }
                    if let n = val as? NSNumber { return n.uint32Value }
                    guard let d = val as? Data, d.count >= 4 else { return nil }
                    return UInt32(d[0]) | (UInt32(d[1]) << 8) | (UInt32(d[2]) << 16) | (UInt32(d[3]) << 24)
                }

                if let subVen = readU32("subsystem-vendor-id"),
                   let subDev = readU32("subsystem-id"),
                   subVen == 0x17aa, subDev <= 0xffff {
                    let idStr = String(format: "%04x:%04x", subVen, subDev)
                    all.insert(idStr)
                    if primaryDevNames.contains(where: { devName.hasPrefix($0) }) {
                        primary.insert(idStr)
                    }
                }
            }
        }

        return (Array(primary), Array(all), dmi)
    }

    static func cpuBrandString() -> String {
        var size: size_t = 0
        guard sysctlbyname("machdep.cpu.brand_string", nil, &size, nil, 0) == 0, size > 0, size <= 4096 else {
            return "Intel / AMD Processor"
        }
        var buf = [CChar](repeating: 0, count: size + 1)
        guard sysctlbyname("machdep.cpu.brand_string", &buf, &size, nil, 0) == 0 else {
            return "Intel / AMD Processor"
        }
        return String(cString: buf)
            .replacingOccurrences(of: "(R)", with: "")
            .replacingOccurrences(of: "(TM)", with: "")
            .replacingOccurrences(of: "CPU ", with: "")
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
