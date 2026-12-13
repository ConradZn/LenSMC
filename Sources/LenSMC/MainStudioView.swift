import SwiftUI
import AppKit

enum LenStudioTab: String, CaseIterable, Identifiable {
    case dashboard
    case power
    case controls
    case system

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "sparkles"
        case .power: return "bolt.batteryblock.fill"
        case .controls: return "slider.horizontal.3"
        case .system: return "cpu"
        }
    }

    func title(_ t: LenL10n) -> String {
        switch self {
        case .dashboard: return t.tabDashboard
        case .power: return t.tabPower
        case .controls: return t.tabControls
        case .system: return t.tabSystem
        }
    }
}

/// Main Ploma Studio window for LenSMC — Top Floating Pill Navigation + Dark Obsidian Bento Grid.
/// Intentionally distinct from legacy left-sidebar layouts.
struct MainStudioView: View {
    @ObservedObject var bridge: LenovoHardwareBridge
    @State private var selectedTab: LenStudioTab
    @State private var copiedReport = false

    init(bridge: LenovoHardwareBridge, initialTab: LenStudioTab = .dashboard) {
        self.bridge = bridge
        _selectedTab = State(initialValue: initialTab)
    }

    private var t: LenL10n { bridge.l10n }

    var body: some View {
        ZStack {
            // PrismUI V3 Obsidian Canvas + subtle spectral background wash only
            PrismV3Background(cornerRadius: 0, showBorder: false)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                topNavigationBar
                    .padding(.top, 28)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)

                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 14) {
                        switch selectedTab {
                        case .dashboard:
                            dashboardTab
                        case .power:
                            powerTab
                        case .controls:
                            controlsTab
                        case .system:
                            systemTab
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 22)
                }
            }
        }
        .frame(minWidth: 880, minHeight: 590)
        .preferredColorScheme(.dark)
    }

    // MARK: - Top Floating Pill Navigation Bar (No Left Sidebar!)

    private var topNavigationBar: some View {
        HStack(spacing: 12) {
            // Brand mark
            HStack(spacing: 9) {
                LenSMCIconView(size: 30)
                VStack(alignment: .leading, spacing: 0) {
                    Text("LenSMC")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(PlomaPalette.textPrimary)
                        .lineLimit(1)
                    Text("developed by ConradZn")
                        .font(.system(size: 9.5, weight: .medium))
                        .foregroundColor(PlomaPalette.lilac.opacity(0.85))
                        .lineLimit(1)
                }
            }
            .fixedSize(horizontal: true, vertical: false)

            Spacer(minLength: 8)

            // Center Floating Pill Tabs (single-line, never wraps)
            HStack(spacing: 3) {
                ForEach(LenStudioTab.allCases) { tab in
                    let isSelected = (selectedTab == tab)
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.85)) {
                            selectedTab = tab
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 11, weight: .semibold))
                            Text(tab.title(t))
                                .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                                .lineLimit(1)
                        }
                        .fixedSize(horizontal: true, vertical: false)
                        .foregroundColor(isSelected ? PlomaPalette.obsidian : PlomaPalette.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(
                            Capsule(style: .continuous)
                                .fill(
                                    isSelected
                                        ? AnyShapeStyle(LinearGradient(colors: [Color.white, PlomaPalette.violet], startPoint: .leading, endPoint: .trailing))
                                        : AnyShapeStyle(Color.white.opacity(0.001))
                                )
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(isSelected ? Color.white.opacity(0.20) : Color.clear, lineWidth: 0.8)
                        )
                        .contentShape(Capsule(style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contentShape(Capsule(style: .continuous))
                }
            }
            .padding(4)
            .background(
                Capsule(style: .continuous)
                    .fill(PlomaPalette.surface)
                    .overlay(Capsule(style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
            )
            .fixedSize(horizontal: true, vertical: false)

            Spacer(minLength: 8)

            // Right: Driver Status + Fully Visible Language Pill
            HStack(spacing: 8) {
                PlomaStatusBadge(
                    icon: nil,
                    text: bridge.isDriverConnected ? t.kextConnected : t.kextDisconnected,
                    color: bridge.isDriverConnected ? PlomaPalette.emerald : PlomaPalette.amber,
                    pulsingDot: true
                )
                .fixedSize(horizontal: true, vertical: false)

                Menu {
                    ForEach(LenLanguage.allCases) { lang in
                        Button {
                            bridge.language = lang
                        } label: {
                            HStack {
                                Text("\(lang.shortCode) · \(lang.displayName)")
                                if bridge.language == lang {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "globe")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(PlomaPalette.lilac)
                        Text(bridge.language.shortCode)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 8.5, weight: .bold))
                            .foregroundColor(PlomaPalette.textSecondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5.5)
                    .background(PlomaPalette.surface, in: Capsule())
                    .overlay(Capsule().strokeBorder(PlomaPalette.borderBright, lineWidth: 1))
                    .contentShape(Capsule())
                }
                .menuStyle(.borderlessButton)
                .menuIndicator(.hidden)
                .contentShape(Capsule())
                .fixedSize(horizontal: true, vertical: false)
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    // MARK: - 1. Dashboard Tab (Bento Grid)

    private var dashboardTab: some View {
        VStack(spacing: 14) {
            // Hero Hardware Identity Banner
            PlomaBentoCard(accentGlow: PlomaPalette.violet, padding: 18) {
                HStack(spacing: 16) {
                    LenSMCIconView(size: 54)

                    VStack(alignment: .leading, spacing: 5) {
                        HStack(spacing: 8) {
                            Text(bridge.effectiveModelName)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(PlomaPalette.textPrimary)

                            if !bridge.modelInfo.machineType.isEmpty {
                                Text(bridge.modelInfo.machineType)
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(PlomaPalette.lilac)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(PlomaPalette.violet.opacity(0.20), in: Capsule())
                                    .overlay(Capsule().strokeBorder(PlomaPalette.violet.opacity(0.40), lineWidth: 0.8))
                            }
                        }

                        HStack(spacing: 12) {
                            Label(bridge.modelInfo.cpuBrand, systemImage: "cpu")
                            if !bridge.providerClass.isEmpty {
                                Label("\(bridge.providerClass) · \(bridge.driverVersion)", systemImage: "bolt.shield.fill")
                            }
                        }
                        .font(.system(size: 11.5, weight: .medium))
                        .foregroundColor(PlomaPalette.textSecondary)
                        .lineLimit(1)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 6) {
                        PlomaStatusBadge(
                            icon: thermalIcon,
                            text: t.thermalModeText(bridge.thermalModeRaw),
                            color: thermalColor
                        )
                        Text(bridge.dytcRevision.isEmpty ? t.fnQHint : "\(bridge.dytcRevision) · Fn+Q")
                            .font(.system(size: 10.5, weight: .medium))
                            .foregroundColor(PlomaPalette.textMuted)
                    }
                }
            }

            // 2×2 Main Bento Deck
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                // Card 1: Thermals & Sensors
                PlomaBentoCard(accentGlow: cpuColor, padding: 16) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Label(t.sensorsTitle, systemImage: "thermometer.sun.fill")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Spacer()
                            if !bridge.cpuSensorKey.isEmpty {
                                Text(bridge.cpuSensorKey)
                                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                    .foregroundColor(PlomaPalette.textMuted)
                            }
                        }

                        HStack(alignment: .lastTextBaseline, spacing: 6) {
                            Text(bridge.cpuTempC.map { String(format: "%.0f", $0) } ?? "--")
                                .font(.system(size: 38, weight: .bold, design: .rounded))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text("°C")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(cpuColor)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(t.cpuTemp)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(PlomaPalette.textSecondary)
                                Text(bridge.fanSpeedRPM.map { "\($0) RPM" } ?? "\(t.fanSpeed): \(t.ecManaged)")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(PlomaPalette.lilac)
                            }
                        }

                        // Thermal progress bar
                        GeometryReader { geo in
                            let ratio = min(1.0, max(0.05, ((bridge.cpuTempC ?? 30) - 20) / 80.0))
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.08))
                                Capsule()
                                    .fill(LinearGradient(colors: [PlomaPalette.emerald, PlomaPalette.amber, PlomaPalette.rose], startPoint: .leading, endPoint: .trailing))
                                    .frame(width: geo.size.width * ratio)
                            }
                        }
                        .frame(height: 6)

                        HStack(spacing: 12) {
                            miniMetric(label: t.batteryTemp, value: bridge.batteryTempC.map { String(format: "%.1f °C", $0) } ?? "--")
                            if let gpu = bridge.gpuTempC {
                                miniMetric(label: t.gpuTemp, value: String(format: "%.0f °C", gpu))
                            }
                            Spacer()
                        }
                    }
                }

                // Card 2: Battery Ring & Live Power
                PlomaBentoCard(accentGlow: PlomaPalette.emerald, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label(t.batteryTitle, systemImage: "battery.100percent.bolt")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Spacer()
                            Text(t.batteryStateText(
                                installed: bridge.battery.installed,
                                charging: bridge.battery.isCharging,
                                fullyCharged: bridge.battery.fullyCharged,
                                externalPower: bridge.battery.externalPower,
                                milliamps: bridge.battery.milliamps
                            ))
                            .font(.system(size: 10.5, weight: .semibold))
                            .foregroundColor(bridge.battery.isCharging ? PlomaPalette.emerald : PlomaPalette.textSecondary)
                        }

                        HStack(spacing: 16) {
                            // Glowing Circular Charge Ring
                            ZStack {
                                Circle()
                                    .stroke(Color.white.opacity(0.09), lineWidth: 8)
                                Circle()
                                    .trim(from: 0, to: CGFloat(bridge.battery.percent) / 100.0)
                                    .stroke(
                                        AngularGradient(
                                            colors: [PlomaPalette.indigo, PlomaPalette.violet, PlomaPalette.emerald],
                                            center: .center
                                        ),
                                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                                    )
                                    .rotationEffect(.degrees(-90))
                                    .shadow(color: PlomaPalette.violet.opacity(0.45), radius: 5)

                                VStack(spacing: 0) {
                                    Text("\(bridge.battery.percent)%")
                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                        .foregroundColor(PlomaPalette.textPrimary)
                                    if let w = bridge.battery.watts {
                                        Text(String(format: "%.1f W", abs(w)))
                                            .font(.system(size: 10, weight: .medium))
                                            .foregroundColor(PlomaPalette.textSecondary)
                                    }
                                }
                            }
                            .frame(width: 82, height: 82)

                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 14) {
                                    miniMetric(label: t.batteryHealth, value: bridge.battery.healthPercent.map { String(format: "%.0f %%", $0) } ?? "--")
                                    miniMetric(label: t.batteryCycles, value: bridge.battery.cycleCount.map(String.init) ?? "--")
                                }
                                HStack(spacing: 14) {
                                    miniMetric(label: t.batteryVoltage, value: bridge.battery.voltage.map { String(format: "%.2f V", $0) } ?? "--")
                                    miniMetric(label: t.batteryAdapter, value: bridge.battery.adapterWatts.map { "\($0) W" } ?? "--")
                                }
                            }
                            Spacer(minLength: 0)
                        }
                    }
                }

                // Card 3: Keyboard Backlight & FnLock Quick Deck
                PlomaBentoCard(accentGlow: PlomaPalette.violet, padding: 16) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Label(t.keyboardBacklight, systemImage: "keyboard.badge.ellipsis")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Spacer()
                            Text(t.backlightLevelText(bridge.backlightLevel))
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundColor(PlomaPalette.lilac)
                        }

                        PlomaSegmentedBar(
                            items: [
                                .init(id: 0, title: t.offLabel, icon: "light.min"),
                                .init(id: 1, title: t.lowLabel, icon: "light.max"),
                                .init(id: 2, title: t.highLabel, icon: "sun.max.fill")
                            ],
                            selected: bridge.backlightLevel,
                            tint: PlomaPalette.violet,
                            disabled: !bridge.isDriverConnected || !bridge.features.backlight
                        ) { level in
                            bridge.setBacklightLevel(level)
                        }

                        Divider().overlay(PlomaPalette.border)

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(t.fnLockTitle)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(PlomaPalette.textPrimary)
                                Text(t.fnLockDesc)
                                    .font(.system(size: 10.5))
                                    .foregroundColor(PlomaPalette.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.fnLockMode,
                                tint: PlomaPalette.violet,
                                disabled: !bridge.isDriverConnected || !bridge.features.fnLock
                            ) { val in
                                bridge.setFnLock(val)
                            }
                        }
                    }
                }

                // Card 4: Charge Protection & Always-On USB
                PlomaBentoCard(accentGlow: PlomaPalette.indigo, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Label(t.conservationTitle, systemImage: "leaf.fill")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(PlomaPalette.textPrimary)
                                Text(t.conservationDesc)
                                    .font(.system(size: 10.5))
                                    .foregroundColor(PlomaPalette.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.conservationMode,
                                tint: PlomaPalette.emerald,
                                disabled: !bridge.isDriverConnected || !bridge.features.conservationMode
                            ) { val in
                                bridge.setConservationMode(val)
                            }
                        }

                        Divider().overlay(PlomaPalette.border)

                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Label(t.rapidChargeTitle, systemImage: "bolt.fill")
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundColor(PlomaPalette.textPrimary)
                                Text(t.rapidChargeDesc)
                                    .font(.system(size: 10.5))
                                    .foregroundColor(PlomaPalette.textSecondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.rapidChargeMode,
                                tint: PlomaPalette.amber,
                                disabled: !bridge.isDriverConnected || !bridge.features.rapidCharge
                            ) { val in
                                bridge.setRapidCharge(val)
                            }
                        }

                        Divider().overlay(PlomaPalette.border)

                        HStack {
                            Label(t.alwaysOnUSBTitle, systemImage: "cable.connector")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Spacer()
                            Text(t.usbModeText(bridge.alwaysOnUSBState))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(bridge.alwaysOnUSBState > 0 ? PlomaPalette.sky : PlomaPalette.textSecondary)
                        }
                    }
                }
            }
        }
    }

    // MARK: - 2. Power & Battery Tab

    private var powerTab: some View {
        VStack(spacing: 14) {
            // Top 2 Battery Mode Cards
            HStack(spacing: 14) {
                PlomaBentoCard(accentGlow: bridge.conservationMode ? PlomaPalette.emerald : nil, padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(PlomaPalette.emerald)
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.conservationMode,
                                tint: PlomaPalette.emerald,
                                disabled: !bridge.isDriverConnected || !bridge.features.conservationMode
                            ) { val in
                                bridge.setConservationMode(val)
                            }
                        }
                        Text(t.conservationTitle)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Text(t.conservationDesc)
                            .font(.system(size: 11.5))
                            .foregroundColor(PlomaPalette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                PlomaBentoCard(accentGlow: bridge.rapidChargeMode ? PlomaPalette.amber : nil, padding: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(PlomaPalette.amber)
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.rapidChargeMode,
                                tint: PlomaPalette.amber,
                                disabled: !bridge.isDriverConnected || !bridge.features.rapidCharge
                            ) { val in
                                bridge.setRapidCharge(val)
                            }
                        }
                        Text(t.rapidChargeTitle)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Text(t.rapidChargeDesc)
                            .font(.system(size: 11.5))
                            .foregroundColor(PlomaPalette.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }

            // Thermal Profile / DYTC Deck
            PlomaBentoCard(accentGlow: thermalColor, padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.thermalProfile)
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text(t.thermalSubtitle)
                                .font(.system(size: 11.5))
                                .foregroundColor(PlomaPalette.textSecondary)
                        }
                        Spacer()
                        PlomaStatusBadge(icon: "keyboard", text: t.fnQHint, color: PlomaPalette.violet)
                    }

                    HStack(spacing: 10) {
                        thermalModeTile(
                            key: "Quiet",
                            title: t.modeQuiet,
                            icon: "leaf.fill",
                            tint: PlomaPalette.emerald,
                            isActive: bridge.thermalModeRaw.lowercased().contains("quiet")
                        )
                        thermalModeTile(
                            key: "Balance",
                            title: t.modeBalanced,
                            icon: "gauge.with.dots.needle.50percent",
                            tint: PlomaPalette.violet,
                            isActive: !bridge.thermalModeRaw.lowercased().contains("quiet") && !bridge.isPerformanceMode
                        )
                        thermalModeTile(
                            key: "Performance",
                            title: t.modePerformance,
                            icon: "flame.fill",
                            tint: PlomaPalette.rose,
                            isActive: bridge.isPerformanceMode
                        )
                    }
                }
            }

            // Full Battery Telemetry Grid
            PlomaBentoCard(padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label(t.batteryTitle, systemImage: "chart.bar.doc.horizontal.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Spacer()
                        if let name = bridge.battery.deviceName {
                            Text([bridge.battery.manufacturer, name].compactMap { $0 }.joined(separator: " · "))
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundColor(PlomaPalette.textMuted)
                        }
                    }

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10),
                        GridItem(.flexible(), spacing: 10)
                    ], spacing: 10) {
                        statBox(label: t.batteryHealth, value: bridge.battery.healthPercent.map { String(format: "%.1f %%", $0) } ?? "--", tint: PlomaPalette.emerald)
                        statBox(label: t.batteryCycles, value: bridge.battery.cycleCount.map(String.init) ?? "--", tint: PlomaPalette.violet)
                        statBox(label: t.batteryPower, value: bridge.battery.watts.map { String(format: "%+.1f W", $0) } ?? "--", tint: PlomaPalette.amber)
                        statBox(label: t.batteryVoltage, value: bridge.battery.voltage.map { String(format: "%.2f V", $0) } ?? "--", tint: PlomaPalette.sky)
                        statBox(label: t.batteryCapacity, value: capacityString, tint: PlomaPalette.lilac)
                        statBox(label: "Design", value: bridge.battery.designmAh.map { "\($0) mAh" } ?? "--", tint: PlomaPalette.textSecondary)
                        statBox(label: t.batteryTemp, value: bridge.batteryTempC.map { String(format: "%.1f °C", $0) } ?? "--", tint: PlomaPalette.rose)
                        statBox(label: t.batteryAdapter, value: bridge.battery.adapterWatts.map { "\($0) W" } ?? (bridge.battery.externalPower ? "AC" : "--"), tint: PlomaPalette.emerald)
                    }
                }
            }
        }
    }

    // MARK: - 3. Controls Tab

    private var controlsTab: some View {
        VStack(spacing: 14) {
            // Visual Keyboard Backlight Deck
            PlomaBentoCard(accentGlow: PlomaPalette.violet, padding: 18) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.keyboardBacklight)
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text(t.keyboardBacklightDesc)
                                .font(.system(size: 11.5))
                                .foregroundColor(PlomaPalette.textSecondary)
                        }
                        Spacer()
                        PlomaStatusBadge(icon: "light.max", text: t.backlightLevelText(bridge.backlightLevel), color: PlomaPalette.violet)
                    }

                    HStack(spacing: 10) {
                        backlightCard(level: 0, title: t.offLabel, icon: "light.min")
                        backlightCard(level: 1, title: t.lowLabel, icon: "light.max")
                        backlightCard(level: 2, title: t.highLabel, icon: "sun.max.fill")
                    }
                }
            }

            // Fn Lock + Always-On USB Row
            HStack(spacing: 14) {
                PlomaBentoCard(accentGlow: bridge.fnLockMode ? PlomaPalette.violet : nil, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: bridge.fnLockMode ? "lock.fill" : "lock.open.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(PlomaPalette.lilac)
                            Spacer()
                            PlomaPillToggle(
                                isOn: bridge.fnLockMode,
                                tint: PlomaPalette.violet,
                                disabled: !bridge.isDriverConnected || !bridge.features.fnLock
                            ) { val in
                                bridge.setFnLock(val)
                            }
                        }
                        Text(t.fnLockTitle)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Text(t.fnLockDesc)
                            .font(.system(size: 11.5))
                            .foregroundColor(PlomaPalette.textSecondary)
                    }
                }

                PlomaBentoCard(accentGlow: bridge.alwaysOnUSBState > 0 ? PlomaPalette.sky : nil, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "cable.connector")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(PlomaPalette.sky)
                            Spacer()
                            Text(t.usbModeText(bridge.alwaysOnUSBState))
                                .font(.system(size: 11.5, weight: .semibold))
                                .foregroundColor(PlomaPalette.sky)
                        }
                        Text(t.alwaysOnUSBTitle)
                            .font(.system(size: 14.5, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        PlomaSegmentedBar(
                            items: [
                                .init(id: 0, title: t.usbOff, icon: nil),
                                .init(id: 1, title: t.usbACOnly, icon: nil),
                                .init(id: 2, title: t.usbBatteryToo, icon: nil)
                            ],
                            selected: bridge.alwaysOnUSBState,
                            tint: PlomaPalette.sky,
                            disabled: !bridge.isDriverConnected || !bridge.features.alwaysOnUSB
                        ) { mode in
                            bridge.setAlwaysOnUSB(mode)
                        }
                    }
                }
            }

            // Hardware Capabilities & Interactive Localized HUD Preview
            HStack(spacing: 14) {
                PlomaBentoCard(padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(t.hardwareCapabilities)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                            capabilityChip(icon: "camera.fill", title: t.capCamera, enabled: bridge.capabilities.camera)
                            capabilityChip(icon: "wifi", title: t.capWifi, enabled: bridge.capabilities.wifi)
                            capabilityChip(icon: "dot.radiowaves.left.and.right", title: t.capBluetooth, enabled: bridge.capabilities.bluetooth)
                            capabilityChip(icon: "rectangle.and.hand.point.up.left.fill", title: t.capTouchpad, enabled: bridge.capabilities.touchpad)
                            capabilityChip(icon: "keyboard.badge.ellipsis", title: t.keyboardBacklight, enabled: bridge.capabilities.keyboardBacklight)
                            capabilityChip(icon: "sparkles", title: "Yoga WMI", enabled: bridge.capabilities.yogaWMI)
                        }
                    }
                }

                PlomaBentoCard(accentGlow: PlomaPalette.violet, padding: 16) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(t.osdPreviewTitle)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Text(t.osdPreviewDesc)
                            .font(.system(size: 11.5))
                            .foregroundColor(PlomaPalette.textSecondary)

                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                            osdPreviewButton(icon: "sun.max.fill", title: t.keyboardBacklight) {
                                bridge.showBacklightOSD(level: max(1, bridge.backlightLevel))
                            }
                            osdPreviewButton(icon: "flame.fill", title: t.thermalProfile) {
                                bridge.showThermalOSD(rawMode: bridge.thermalModeRaw)
                            }
                            osdPreviewButton(icon: "lock.fill", title: t.fnLockTitle) {
                                bridge.showFnLockOSD(enabled: bridge.fnLockMode)
                            }
                            osdPreviewButton(icon: "mic.slash.fill", title: t.osdMicMute) {
                                bridge.showMicMutePreviewOSD()
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - 4. System & Localization Tab

    private var systemTab: some View {
        VStack(spacing: 14) {
            // 16-Language Selector Card
            PlomaBentoCard(accentGlow: PlomaPalette.violet, padding: 18) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(t.languageTitle)
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text(t.languageDesc)
                                .font(.system(size: 11.5))
                                .foregroundColor(PlomaPalette.textSecondary)
                        }
                        Spacer()
                        PlomaStatusBadge(icon: "globe", text: bridge.language.displayName, color: PlomaPalette.violet)
                    }

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8)
                    ], spacing: 8) {
                        ForEach(LenLanguage.allCases) { lang in
                            let selected = (bridge.language == lang)
                            Button {
                                bridge.language = lang
                            } label: {
                                HStack(spacing: 8) {
                                    Text(lang.shortCode)
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(selected ? PlomaPalette.obsidian : PlomaPalette.lilac)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(selected ? Color.black.opacity(0.12) : PlomaPalette.violet.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                                    Text(lang.displayName)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(selected ? PlomaPalette.obsidian : PlomaPalette.textPrimary)
                                    Spacer()
                                }
                                .padding(.horizontal, 11)
                                .padding(.vertical, 9)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(
                                            selected
                                                ? AnyShapeStyle(LinearGradient(colors: [Color.white, PlomaPalette.violet], startPoint: .leading, endPoint: .trailing))
                                                : AnyShapeStyle(PlomaPalette.surface2)
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(selected ? Color.white.opacity(0.25) : PlomaPalette.border, lineWidth: 1)
                                )
                                .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .buttonStyle(.plain)
                            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                }
            }

            // Preferences Row: Launch at Login + Floating HUD
            HStack(spacing: 14) {
                PlomaBentoCard(padding: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Label(t.launchAtLogin, systemImage: "power.circle.fill")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text(t.launchAtLoginDesc)
                                .font(.system(size: 11))
                                .foregroundColor(PlomaPalette.textSecondary)
                        }
                        Spacer()
                        PlomaPillToggle(isOn: bridge.launchAtLogin, tint: PlomaPalette.emerald) { val in
                            bridge.setLaunchAtLogin(val)
                        }
                    }
                }

                PlomaBentoCard(padding: 16) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Label(t.showOSDTitle, systemImage: "sparkles.rectangle.stack.fill")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text(t.showOSDDesc)
                                .font(.system(size: 11))
                                .foregroundColor(PlomaPalette.textSecondary)
                        }
                        Spacer()
                        PlomaPillToggle(isOn: bridge.showOSD, tint: PlomaPalette.violet) { val in
                            bridge.showOSD = val
                        }
                    }
                }
            }

            // Software Updates Card (all 6 languages)
            PlomaBentoCard(padding: 16) {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 8) {
                            Label(t.updatesTitle, systemImage: "arrow.down.circle.fill")
                                .font(.system(size: 13.5, weight: .semibold))
                                .foregroundColor(PlomaPalette.textPrimary)
                            Text("v\(bridge.currentAppVersion)")
                                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                                .foregroundColor(PlomaPalette.lilac)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(PlomaPalette.violet.opacity(0.18), in: Capsule())
                        }
                        switch bridge.updateState {
                        case .idle:
                            Text(t.updatesDesc)
                                .font(.system(size: 11))
                                .foregroundColor(PlomaPalette.textSecondary)
                        case .checking:
                            Text(t.checkingUpdates)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(PlomaPalette.lilac)
                        case .upToDate(let v):
                            Text(t.upToDateText(v))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(PlomaPalette.emerald)
                        case .available(let v, _):
                            Text(t.updateAvailableText(v))
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(PlomaPalette.lilac)
                        case .failed:
                            Text(t.updateCheckFailed)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(PlomaPalette.amber)
                        }
                    }

                    Spacer()

                    if case .available(_, let url) = bridge.updateState {
                        Button {
                            NSWorkspace.shared.open(url)
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "arrow.down.to.line")
                                    .font(.system(size: 11, weight: .semibold))
                                Text(t.downloadUpdateBtn)
                                    .font(.system(size: 11.5, weight: .semibold))
                            }
                            .foregroundColor(PlomaPalette.obsidian)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(
                                LinearGradient(colors: [PlomaPalette.emerald, Color.white], startPoint: .leading, endPoint: .trailing),
                                in: Capsule()
                            )
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .contentShape(Capsule())
                    }

                    Button {
                        bridge.checkForUpdates()
                    } label: {
                        HStack(spacing: 6) {
                            if bridge.updateState == .checking {
                                ProgressView()
                                    .controlSize(.small)
                                    .scaleEffect(0.75)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 11, weight: .semibold))
                            }
                            Text(t.checkForUpdatesBtn)
                                .font(.system(size: 11.5, weight: .semibold))
                        }
                        .foregroundColor(PlomaPalette.obsidian)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 7)
                        .background(
                            LinearGradient(colors: [Color.white, PlomaPalette.violet], startPoint: .leading, endPoint: .trailing),
                            in: Capsule()
                        )
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .contentShape(Capsule())
                    .disabled(bridge.updateState == .checking)
                }
            }

            // Hardware Identity & Diagnostics Card
            PlomaBentoCard(padding: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label(t.diagnosticsTitle, systemImage: "doc.text.magnifyingglass")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Spacer()

                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(bridge.diagnosticReportText(), forType: .string)
                            copiedReport = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                copiedReport = false
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: copiedReport ? "checkmark" : "doc.on.doc")
                                    .font(.system(size: 11, weight: .semibold))
                                Text(copiedReport ? t.copiedLabel : t.copyReport)
                                    .font(.system(size: 11.5, weight: .semibold))
                            }
                            .foregroundColor(PlomaPalette.obsidian)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                LinearGradient(colors: [Color.white, PlomaPalette.violet], startPoint: .leading, endPoint: .trailing),
                                in: Capsule()
                            )
                            .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .contentShape(Capsule())
                    }

                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 9) {
                        diagRow(label: t.modelLabel, value: "\(bridge.modelInfo.displayName) \(bridge.modelInfo.machineType.isEmpty ? "" : "(\(bridge.modelInfo.machineType))")")
                        diagRow(label: t.detectionMethod, value: bridge.modelInfo.detectionSource)
                        diagRow(label: t.driverVersionLabel, value: bridge.driverVersion.isEmpty ? t.unavailable : bridge.driverVersion)
                        diagRow(label: t.providerClassLabel, value: bridge.providerClass.isEmpty ? t.unavailable : "\(bridge.providerClass) · Mach \(bridge.isNotificationsActive ? "OK" : "Passive")")
                        diagRow(label: t.dsdtLabel, value: bridge.dsdtTableID.isEmpty ? "--" : bridge.dsdtTableID)
                        diagRow(label: t.pciFingerprintLabel, value: bridge.modelInfo.primaryPCISubsystems.isEmpty ? "--" : bridge.modelInfo.primaryPCISubsystems.joined(separator: ", "))
                    }
                }
            }
        }
    }

    // MARK: - Helper Subviews

    private var cpuColor: Color {
        guard let c = bridge.cpuTempC else { return PlomaPalette.violet }
        if c >= 80 { return PlomaPalette.rose }
        if c >= 65 { return PlomaPalette.amber }
        return PlomaPalette.emerald
    }

    private var thermalColor: Color {
        let lower = bridge.thermalModeRaw.lowercased()
        if lower.contains("quiet") { return PlomaPalette.emerald }
        if bridge.isPerformanceMode { return PlomaPalette.rose }
        return PlomaPalette.violet
    }

    private var thermalIcon: String {
        let lower = bridge.thermalModeRaw.lowercased()
        if lower.contains("quiet") { return "leaf.fill" }
        if bridge.isPerformanceMode { return "flame.fill" }
        return "gauge.with.dots.needle.50percent"
    }

    private var capacityString: String {
        if let cur = bridge.battery.currentmAh, let max = bridge.battery.maxmAh {
            return "\(cur) / \(max)"
        }
        return "--"
    }

    private func miniMetric(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(PlomaPalette.textMuted)
            Text(value)
                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                .foregroundColor(PlomaPalette.textPrimary)
        }
    }

    private func statBox(label: String, value: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 10.5, weight: .medium))
                .foregroundColor(PlomaPalette.textSecondary)
            Text(value)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundColor(PlomaPalette.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(11)
        .background(PlomaPalette.surface2, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(tint.opacity(0.22), lineWidth: 1)
        )
    }

    private func thermalModeTile(key: String, title: String, icon: String, tint: Color, isActive: Bool) -> some View {
        let canSwitch = bridge.isDriverConnected && (bridge.features.smartFanControl || bridge.features.dytcTelemetry)
        return Button {
            guard canSwitch else { return }
            bridge.setThermalMode(key)
        } label: {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(isActive ? tint.opacity(0.24) : Color.white.opacity(0.06))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(isActive ? tint : PlomaPalette.textSecondary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(isActive ? .white : PlomaPalette.textSecondary)
                    Text(isActive ? t.onLabel : (bridge.dytcRevision.isEmpty ? "DYTC" : bridge.dytcRevision))
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(isActive ? tint : PlomaPalette.textMuted)
                }
                Spacer()
            }
            .padding(11)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isActive ? tint.opacity(0.12) : PlomaPalette.surface2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isActive ? tint.opacity(0.55) : PlomaPalette.border, lineWidth: 1.1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(canSwitch ? 1.0 : 0.45)
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func backlightCard(level: Int, title: String, icon: String) -> some View {
        let isSelected = (bridge.backlightLevel == level)
        let disabled = !bridge.isDriverConnected || !bridge.features.backlight
        return Button {
            guard !disabled else { return }
            bridge.setBacklightLevel(level)
        } label: {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(isSelected ? PlomaPalette.obsidian : PlomaPalette.textSecondary)
                Text(title)
                    .font(.system(size: 12.5, weight: .semibold))
                    .foregroundColor(isSelected ? PlomaPalette.obsidian : PlomaPalette.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        isSelected
                            ? AnyShapeStyle(LinearGradient(colors: [Color.white, PlomaPalette.violet], startPoint: .topLeading, endPoint: .bottomTrailing))
                            : AnyShapeStyle(PlomaPalette.surface2)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Color.white.opacity(0.24) : PlomaPalette.border, lineWidth: 1)
            )
            .shadow(color: isSelected ? PlomaPalette.violet.opacity(0.35) : .clear, radius: 10, y: 4)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .opacity(disabled ? 0.45 : 1.0)
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func capabilityChip(icon: String, title: String, enabled: Bool) -> some View {
        HStack(spacing: 7) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(enabled ? PlomaPalette.emerald : PlomaPalette.textMuted)
            Text(title)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundColor(enabled ? PlomaPalette.textPrimary : PlomaPalette.textMuted)
                .lineLimit(1)
            Spacer()
            Circle()
                .fill(enabled ? PlomaPalette.emerald : Color.white.opacity(0.15))
                .frame(width: 6, height: 6)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(PlomaPalette.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
    }

    private func osdPreviewButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(PlomaPalette.lilac)
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(PlomaPalette.textPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(PlomaPalette.violet.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.violet.opacity(0.32), lineWidth: 1))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func diagRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2.5) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(PlomaPalette.textMuted)
            Text(value)
                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                .foregroundColor(PlomaPalette.textPrimary)
                .textSelection(.enabled)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(9)
        .background(PlomaPalette.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
    }
}
