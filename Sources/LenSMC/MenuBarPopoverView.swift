import SwiftUI

/// Compact Glass menu bar popover anchored below the L✦ status item.
struct MenuBarPopoverView: View {
    @ObservedObject var bridge: LenovoHardwareBridge
    let onOpenStudio: () -> Void
    let onQuit: () -> Void

    private var t: LenL10n { bridge.l10n }

    var body: some View {
        ZStack {
            // PrismUI V3 obsidian shell with subtle spectral wash in the background only
            PrismV3Background(cornerRadius: 20, showBorder: true)

            VStack(spacing: 12) {
                // Header: L✦ Icon + LenSMC + Exact Model + Driver Status
                HStack(spacing: 10) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 38, height: 38)

                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 5) {
                            Text("LenSMC")
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundColor(PlomaPalette.textPrimary)

                            if !bridge.modelInfo.machineType.isEmpty {
                                Text(bridge.modelInfo.machineType)
                                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                                    .foregroundColor(PlomaPalette.lilac)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1.5)
                                    .background(PlomaPalette.violet.opacity(0.18), in: Capsule())
                            }
                        }

                        Text(bridge.effectiveModelName)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(PlomaPalette.textSecondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    PlomaStatusBadge(
                        icon: nil,
                        text: bridge.isDriverConnected ? t.onLabel : "OFF",
                        color: bridge.isDriverConnected ? PlomaPalette.emerald : PlomaPalette.amber,
                        pulsingDot: true
                    )
                }

                // Telemetry Strip: CPU °C · Battery % · Thermal Mode
                HStack(spacing: 8) {
                    telemetryMiniPill(
                        icon: "thermometer.medium",
                        value: bridge.cpuTempC.map { String(format: "%.0f°C", $0) } ?? "--°C",
                        label: "CPU",
                        color: cpuTint
                    )

                    telemetryMiniPill(
                        icon: bridge.battery.isCharging ? "bolt.fill" : "battery.75percent",
                        value: "\(bridge.battery.percent)%",
                        label: bridge.battery.watts.map { String(format: "%.1fW", abs($0)) } ?? t.batteryTemp,
                        color: bridge.battery.isCharging ? PlomaPalette.emerald : PlomaPalette.sky
                    )

                    Button {
                        if bridge.isDriverConnected && (bridge.features.smartFanControl || bridge.features.dytcTelemetry) {
                            bridge.cycleThermalMode()
                        }
                    } label: {
                        telemetryMiniPill(
                            icon: thermalIcon,
                            value: t.thermalModeText(bridge.thermalModeRaw),
                            label: "Fn+Q",
                            color: thermalTint
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // Keyboard Backlight 3-Level Segmented Control
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Image(systemName: "keyboard.badge.ellipsis")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(PlomaPalette.lilac)
                        Text(t.keyboardBacklight)
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(PlomaPalette.textPrimary)
                        Spacer()
                        Text(t.backlightLevelText(bridge.backlightLevel))
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(bridge.backlightLevel > 0 ? PlomaPalette.lilac : PlomaPalette.textSecondary)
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
                }
                .padding(10)
                .background(PlomaPalette.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))

                // Quick 2×2 Hardware Toggle Tiles
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    quickTile(
                        icon: "leaf.fill",
                        title: t.conservationTitle,
                        subtitle: bridge.conservationMode ? "~60 %" : t.offLabel,
                        active: bridge.conservationMode,
                        tint: PlomaPalette.emerald,
                        disabled: !bridge.isDriverConnected || !bridge.features.conservationMode
                    ) {
                        bridge.setConservationMode(!bridge.conservationMode)
                    }

                    quickTile(
                        icon: "bolt.fill",
                        title: t.rapidChargeTitle,
                        subtitle: bridge.rapidChargeMode ? t.onLabel : t.offLabel,
                        active: bridge.rapidChargeMode,
                        tint: PlomaPalette.amber,
                        disabled: !bridge.isDriverConnected || !bridge.features.rapidCharge
                    ) {
                        bridge.setRapidCharge(!bridge.rapidChargeMode)
                    }

                    quickTile(
                        icon: bridge.fnLockMode ? "lock.fill" : "lock.open.fill",
                        title: t.fnLockTitle,
                        subtitle: bridge.fnLockMode ? t.onLabel : t.offLabel,
                        active: bridge.fnLockMode,
                        tint: PlomaPalette.violet,
                        disabled: !bridge.isDriverConnected || !bridge.features.fnLock
                    ) {
                        bridge.setFnLock(!bridge.fnLockMode)
                    }

                    quickTile(
                        icon: "cable.connector",
                        title: t.alwaysOnUSBTitle,
                        subtitle: t.usbModeText(bridge.alwaysOnUSBState),
                        active: bridge.alwaysOnUSBState > 0,
                        tint: PlomaPalette.sky,
                        disabled: !bridge.isDriverConnected || !bridge.features.alwaysOnUSB
                    ) {
                        let next = (bridge.alwaysOnUSBState + 1) % 3
                        bridge.setAlwaysOnUSB(next)
                    }
                }

                // Footer Actions: Language Menu + Open Studio CTA + Refresh + Quit
                HStack(spacing: 7) {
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
                        HStack(spacing: 4) {
                            Image(systemName: "globe")
                                .font(.system(size: 10.5, weight: .semibold))
                            Text(bridge.language.shortCode)
                                .font(.system(size: 11, weight: .bold))
                        }
                        .foregroundColor(PlomaPalette.textPrimary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 7)
                        .background(PlomaPalette.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
                        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .menuStyle(.borderlessButton)
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .fixedSize()

                    Button(action: onOpenStudio) {
                        HStack(spacing: 5) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 11, weight: .semibold))
                            Text(t.openStudio)
                                .font(.system(size: 11.5, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 7.5)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Button {
                        bridge.refreshNow()
                    } label: {
                        Image(systemName: "arrow.clockwise")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(PlomaPalette.textSecondary)
                            .frame(width: 30, height: 30)
                            .background(PlomaPalette.surface2, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
                            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .help(t.refreshNow)

                    Button(action: onQuit) {
                        Image(systemName: "power")
                            .font(.system(size: 11.5, weight: .semibold))
                            .foregroundColor(PlomaPalette.rose)
                            .frame(width: 30, height: 30)
                            .background(PlomaPalette.rose.opacity(0.12), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(PlomaPalette.rose.opacity(0.28), lineWidth: 1))
                            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .help(t.quitApp)
                }
            }
            .padding(14)
        }
        .frame(width: 342)
        .modifier(LenPopoverGlassModifier())
    }

    private var cpuTint: Color {
        guard let c = bridge.cpuTempC else { return PlomaPalette.textSecondary }
        if c >= 80 { return PlomaPalette.rose }
        if c >= 65 { return PlomaPalette.amber }
        return PlomaPalette.emerald
    }

    private var thermalTint: Color {
        let lower = bridge.thermalModeRaw.lowercased()
        if lower.contains("quiet") { return PlomaPalette.emerald }
        if lower.contains("perf") || lower.contains("extreme") { return PlomaPalette.rose }
        return PlomaPalette.violet
    }

    private var thermalIcon: String {
        let lower = bridge.thermalModeRaw.lowercased()
        if lower.contains("quiet") { return "leaf.fill" }
        if lower.contains("perf") || lower.contains("extreme") { return "flame.fill" }
        return "gauge.with.dots.needle.50percent"
    }

    private func telemetryMiniPill(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundColor(color)
                Text(label)
                    .font(.system(size: 9.5, weight: .semibold))
                    .foregroundColor(PlomaPalette.textSecondary)
            }
            Text(value)
                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                .foregroundColor(PlomaPalette.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(PlomaPalette.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(PlomaPalette.border, lineWidth: 1))
    }

    private func quickTile(
        icon: String,
        title: String,
        subtitle: String,
        active: Bool,
        tint: Color,
        disabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            guard !disabled else { return }
            action()
        } label: {
            HStack(spacing: 9) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(active ? tint.opacity(0.20) : Color.white.opacity(0.06))
                        .frame(width: 30, height: 30)
                    Image(systemName: icon)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(active ? tint : PlomaPalette.textSecondary)
                }

                VStack(alignment: .leading, spacing: 1.5) {
                    Text(title)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(PlomaPalette.textPrimary)
                        .lineLimit(1)
                    Text(disabled ? t.unavailable : subtitle)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(active ? tint : PlomaPalette.textSecondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(9)
            .background(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(active ? tint.opacity(0.09) : PlomaPalette.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .strokeBorder(active ? tint.opacity(0.38) : PlomaPalette.border, lineWidth: 1)
            )
            .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            .opacity(disabled ? 0.45 : 1.0)
        }
        .buttonStyle(.plain)
        .contentShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
    }
}
