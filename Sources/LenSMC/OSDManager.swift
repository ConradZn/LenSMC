import AppKit
import SwiftUI
import QuartzCore

struct LenOSDPayload: Equatable {
    let icon: String
    let title: String
    let subtitle: String
    let accentColor: Color
    let level: Int?
    let maxLevel: Int?
    let isActive: Bool
}

/// Instant, race-free floating Liquid Glass HUD/OSD overlay for hardware hotkey notifications
/// (Keyboard Backlight, Fn+Q Thermal Modes, FnLock, Camera, Mic Mute, Touchpad, Yoga Mode).
final class OSDManager {
    static let shared = OSDManager()

    private var panel: NSPanel?
    private var hostingView: NSHostingView<LenOSDView>?
    private var hideWorkItem: DispatchWorkItem?
    private var generation: UInt64 = 0

    private init() {}

    func show(
        icon: String,
        title: String,
        subtitle: String,
        accent: Color = Color(red: 0.706, green: 0.282, blue: 0.980),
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
        hideWorkItem?.cancel()
        hideWorkItem = nil
        generation &+= 1
        let currentGen = generation

        let hudView = LenOSDView(payload: payload)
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
            panel = p
        }

        guard let panel = panel else { return }

        if let hv = hostingView {
            hv.rootView = hudView
            hv.frame = NSRect(x: 0, y: 0, width: width, height: height)
        } else {
            let hv = NSHostingView(rootView: hudView)
            hv.frame = NSRect(x: 0, y: 0, width: width, height: height)
            hostingView = hv
            panel.contentView = hv
        }

        let targetScreen = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }) ?? NSScreen.main ?? NSScreen.screens.first
        if let screen = targetScreen {
            let vf = screen.visibleFrame
            let x = round(vf.midX - width / 2.0)
            let y = round(vf.minY + 86.0)
            panel.setFrame(NSRect(x: x, y: y, width: width, height: height), display: false)
        }

        // Immediately cancel any in-flight fade-out animation and force crisp redraw
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0
            panel.animator().alphaValue = 1.0
        }
        panel.alphaValue = 1.0
        hostingView?.layoutSubtreeIfNeeded()
        panel.orderFrontRegardless()
        panel.displayIfNeeded()

        let work = DispatchWorkItem { [weak self] in
            guard let self = self, self.generation == currentGen, let panel = self.panel else { return }
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.22
                ctx.timingFunction = CAMediaTimingFunction(name: .easeIn)
                panel.animator().alphaValue = 0.0
            }, completionHandler: { [weak self] in
                guard let self = self, self.generation == currentGen else { return }
                panel.orderOut(nil)
            })
        }
        hideWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.55, execute: work)
    }
}

private struct LenOSDView: View {
    let payload: LenOSDPayload

    private let obsidian = Color(red: 0.031, green: 0.039, blue: 0.058)
    private let violet = Color(red: 0.706, green: 0.282, blue: 0.980)
    private let indigo = Color(red: 0.486, green: 0.361, blue: 1.000)
    private let lilac = Color(red: 0.863, green: 0.608, blue: 1.000)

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
