import AppKit
import SwiftUI

struct LenOSDPayload: Equatable {
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color
    let level: Int?
    let maxLevel: Int?
    let isActive: Bool

    static let empty = LenOSDPayload(
        icon: "sparkles",
        title: "LenSMC",
        subtitle: "",
        accentColor: Color(red: 0.831, green: 0.831, blue: 0.847),
        level: nil,
        maxLevel: nil,
        isActive: true
    )
}

private final class LenOSDState: ObservableObject {
    @Published var payload: LenOSDPayload = .empty
}

/// Instant, race-free floating Liquid Glass HUD/OSD overlay for hardware hotkey notifications
/// (Keyboard Backlight, Fn+Q Thermal Modes, FnLock, Camera, Mic Mute, Touchpad, Yoga Mode).
///
/// Uses a single persistent NSHostingView bound to `@ObservedObject` state and a deterministic
/// main-thread Timer fade (zero NSAnimationContext / WindowServer alpha races even under rapid
/// repeated Fn+Space presses).
final class OSDManager {
    static let shared = OSDManager()

    private let state = LenOSDState()
    private var panel: NSPanel?
    private var hostingView: NSHostingView<LenOSDView>?
    private var hideWorkItem: DispatchWorkItem?
    private var fadeTimer: Timer?
    private var generation: UInt64 = 0

    private init() {}

    func show(
        icon: String,
        title: String,
        subtitle: String,
        accent: Color = Color(red: 0.831, green: 0.831, blue: 0.847),
        level: Int? = nil,
        maxLevel: Int? = nil,
        isActive: Bool = true
    ) {
        let payload = LenOSDPayload(
            icon: icon,
            title: title,
            subtitle: subtitle,
            accentColor: accent,
            level: level,
            maxLevel: maxLevel,
            isActive: isActive
        )
        if Thread.isMainThread {
            presentOnMain(payload)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.presentOnMain(payload)
            }
        }
    }

    private func presentOnMain(_ payload: LenOSDPayload) {
        // Synchronously cancel any pending hide or in-flight fade step on the main thread
        hideWorkItem?.cancel()
        hideWorkItem = nil
        fadeTimer?.invalidate()
        fadeTimer = nil

        generation &+= 1
        let currentGen = generation

        let width: CGFloat = 304
        let height: CGFloat = 94

        if panel == nil {
            let p = NSPanel(
                contentRect: NSRect(x: 0, y: 0, width: width, height: height),
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            p.isOpaque = false
            p.backgroundColor = .clear
            p.hasShadow = true
            p.level = .statusBar
            p.ignoresMouseEvents = true
            p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle, .stationary]
            p.isReleasedWhenClosed = false
            p.hidesOnDeactivate = false
            p.appearance = NSAppearance(named: .darkAqua)
            p.animations = [:]

            let hv = NSHostingView(rootView: LenOSDView(state: state))
            hv.frame = NSRect(x: 0, y: 0, width: width, height: height)
            hostingView = hv
            p.contentView = hv
            panel = p
        }

        guard let panel = panel else { return }

        // Mutate ObservableObject in-place (no view hierarchy replacement)
        state.payload = payload

        let targetScreen = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }) ?? NSScreen.main ?? NSScreen.screens.first
        if let screen = targetScreen {
            let vf = screen.visibleFrame
            let x = round(vf.midX - width / 2.0)
            let y = round(vf.minY + 86.0)
            panel.setFrame(NSRect(x: x, y: y, width: width, height: height), display: false)
        }

        panel.alphaValue = 1.0
        panel.orderFrontRegardless()
        hostingView?.layoutSubtreeIfNeeded()
        panel.displayIfNeeded()

        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.generation == currentGen else { return }
            self.startDeterministicFadeOut(expectedGen: currentGen)
        }
        hideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.45, execute: work)
    }

    private func startDeterministicFadeOut(expectedGen: UInt64) {
        fadeTimer?.invalidate()
        let totalSteps = 12
        var step = 0

        let timer = Timer(timeInterval: 0.016, repeats: true) { [weak self] t in
            guard let self = self, self.generation == expectedGen, let panel = self.panel else {
                t.invalidate()
                return
            }
            step += 1
            let remaining = max(0.0, 1.0 - (Double(step) / Double(totalSteps)))
            panel.alphaValue = CGFloat(remaining)
            if step >= totalSteps {
                t.invalidate()
                self.fadeTimer = nil
                panel.orderOut(nil)
                panel.alphaValue = 1.0
            }
        }
        fadeTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }
}

private struct LenOSDView: View {
    @ObservedObject var state: LenOSDState

    private let obsidian = Color(red: 0.0353, green: 0.0353, blue: 0.0431)
    private let violet = Color(red: 0.831, green: 0.831, blue: 0.847)
    private let indigo = Color(red: 0.541, green: 0.541, blue: 0.584)
    private let lilac = Color(red: 0.957, green: 0.957, blue: 0.961)

    private var payload: LenOSDPayload { state.payload }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(obsidian.opacity(0.94))
                .overlay(
                    RadialGradient(
                        colors: [payload.accentColor.opacity(0.24), Color.clear],
                        center: .topTrailing,
                        startRadius: 4,
                        endRadius: 150
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    payload.accentColor.opacity(0.55),
                                    Color.white.opacity(0.12)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.1
                        )
                )

            VStack(spacing: 10) {
                HStack(spacing: 13) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(payload.isActive ? payload.accentColor.opacity(0.18) : Color.white.opacity(0.06))
                            .frame(width: 44, height: 44)
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .strokeBorder(payload.isActive ? payload.accentColor.opacity(0.45) : Color.white.opacity(0.10), lineWidth: 1)
                            )

                        Image(systemName: payload.icon)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(payload.isActive ? payload.accentColor : Color.white.opacity(0.60))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(payload.title)
                            .font(.system(size: 13.5, weight: .semibold))
                            .foregroundColor(Color(red: 0.96, green: 0.96, blue: 0.98))
                            .lineLimit(1)

                        Text(payload.subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(payload.isActive ? lilac : Color.white.opacity(0.55))
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    PlomaStarShape()
                        .fill(
                            LinearGradient(
                                colors: [indigo, violet, lilac],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 14, height: 14)
                        .opacity(payload.isActive ? 1.0 : 0.35)
                }

                if let level = payload.level, let maxLevel = payload.maxLevel, maxLevel > 0 {
                    HStack(spacing: 6) {
                        ForEach(1...maxLevel, id: \.self) { step in
                            Capsule(style: .continuous)
                                .fill(
                                    step <= level
                                        ? AnyShapeStyle(LinearGradient(colors: [indigo, payload.accentColor, lilac], startPoint: .leading, endPoint: .trailing))
                                        : AnyShapeStyle(Color.white.opacity(0.12))
                                )
                                .frame(height: 5)
                                .shadow(color: step <= level ? payload.accentColor.opacity(0.55) : .clear, radius: 4, y: 0)
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
        }
        .shadow(color: Color.black.opacity(0.55), radius: 18, y: 8)
    }
}
