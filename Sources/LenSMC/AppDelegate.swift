import AppKit
import SwiftUI
import QuartzCore

/// Borderless floating panel anchored strictly below the LenSMC menu bar item.
final class LenMenuPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private let bridge = LenovoHardwareBridge()
    private var statusItem: NSStatusItem!
    private var menuPanel: LenMenuPanel?
    private var studioWindow: NSWindow?
    private var outsideClickMonitor: Any?
    private var localKeyMonitor: Any?
    private var activityToken: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Prevent macOS App Nap from delaying Mach hotkey notifications (allows normal system sleep)
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Deliver instant hardware hotkey HUD overlays"
        )
        NSApp.setActivationPolicy(.accessory)
        if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "icns"),
           let img = NSImage(contentsOf: iconURL) {
            NSApp.applicationIconImage = img
        } else {
            NSApp.applicationIconImage = LenSMCIcon.fullColorNSImage(size: 512, padded: true)
        }

        setupStatusItem()
        setupMenuPanel()

        bridge.onOpenStudioRequested = { [weak self] in
            self?.openStudioWindow()
        }
        bridge.onStatusIconShouldUpdate = { [weak self] in
            self?.updateStatusIcon()
        }

        // Silent menu-bar-only startup when launched at login (--background / Login Item)
        let isBackgroundLaunch = CommandLine.arguments.contains("--background")
            || CommandLine.arguments.contains("--silent")
            || Self.wasLaunchedAsLoginItem()

        if !isBackgroundLaunch {
            // Open main LenSMC Studio window only on manual launch
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                self?.openStudioWindow()
            }
        }
    }

    private static func wasLaunchedAsLoginItem() -> Bool {
        guard let event = NSAppleEventManager.shared().currentAppleEvent,
              event.eventID == kAEOpenApplication,
              let prop = event.paramDescriptor(forKeyword: keyAEPropData) else {
            return false
        }
        return prop.enumCodeValue == keyAELaunchedAsLogInItem
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            openStudioWindow()
        }
        return true
    }

    func applicationWillTerminate(_ notification: Notification) {
        if let token = activityToken {
            ProcessInfo.processInfo.endActivity(token)
            activityToken = nil
        }
        bridge.stop()
    }

    // MARK: - Status Bar Icon (L✦)

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        guard let button = statusItem.button else { return }
        button.action = #selector(toggleMenuPanel(_:))
        button.target = self
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        updateStatusIcon()
    }

    private func updateStatusIcon() {
        guard let button = statusItem?.button else { return }
        let showStar = bridge.isDriverConnected || bridge.hotkeyPulse
        let isWarning = !bridge.isDriverConnected
        button.image = LenSMCIcon.menuBarImage(showStar: showStar, isWarning: isWarning)
        button.toolTip = "LenSMC · \(bridge.effectiveModelName)"
    }

    // MARK: - Floating Glass Menu Panel

    private func setupMenuPanel() {
        let rootView = MenuBarPopoverView(
            bridge: bridge,
            onOpenStudio: { [weak self] in
                self?.closeMenuPanel()
                self?.openStudioWindow()
            },
            onQuit: {
                NSApp.terminate(nil)
            }
        )

        let hosting = NSHostingView(rootView: rootView)
        hosting.translatesAutoresizingMaskIntoConstraints = false
        let fitting = hosting.fittingSize

        let panel = LenMenuPanel(
            contentRect: NSRect(x: 0, y: 0, width: max(342, fitting.width), height: max(360, fitting.height)),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isReleasedWhenClosed = false
        panel.appearance = NSAppearance(named: .darkAqua)

        let container = NSView(frame: panel.contentRect(forFrameRect: panel.frame))
        container.wantsLayer = true
        container.layer?.backgroundColor = NSColor.clear.cgColor
        container.addSubview(hosting)

        NSLayoutConstraint.activate([
            hosting.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            hosting.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            hosting.topAnchor.constraint(equalTo: container.topAnchor),
            hosting.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])

        panel.contentView = container
        menuPanel = panel
    }

    @objc private func toggleMenuPanel(_ sender: Any?) {
        guard let panel = menuPanel else { return }
        if panel.isVisible {
            closeMenuPanel()
        } else {
            showMenuPanel()
        }
    }

    private func showMenuPanel() {
        guard let panel = menuPanel, let button = statusItem.button, let btnWindow = button.window else { return }

        bridge.refreshNow()

        if let container = panel.contentView, let hosting = container.subviews.first {
            let size = hosting.fittingSize
            panel.setContentSize(NSSize(width: 342, height: max(340, size.height)))
        }

        let buttonRectOnScreen = btnWindow.convertToScreen(button.convert(button.bounds, to: nil))
        let screen = btnWindow.screen ?? NSScreen.main
        let visibleFrame = screen?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)

        let panelW = panel.frame.width
        let panelH = panel.frame.height
        var x = round(buttonRectOnScreen.midX - panelW / 2.0)
        x = max(visibleFrame.minX + 8, min(x, visibleFrame.maxX - panelW - 8))
        let y = round(buttonRectOnScreen.minY - panelH - 6.0)

        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.alphaValue = 0
        panel.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.14
            ctx.timingFunction = CAMediaTimingFunction(name: .easeOut)
            panel.animator().alphaValue = 1.0
        }

        installDismissMonitors()
    }

    private func closeMenuPanel() {
        removeDismissMonitors()
        menuPanel?.orderOut(nil)
    }

    private func installDismissMonitors() {
        removeDismissMonitors()
        outsideClickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            self?.closeMenuPanel()
        }
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Escape
                self?.closeMenuPanel()
                return nil
            }
            return event
        }
    }

    private func removeDismissMonitors() {
        if let m = outsideClickMonitor {
            NSEvent.removeMonitor(m)
            outsideClickMonitor = nil
        }
        if let k = localKeyMonitor {
            NSEvent.removeMonitor(k)
            localKeyMonitor = nil
        }
    }

    // MARK: - Main Studio Window

    func openStudioWindow() {
        if let win = studioWindow {
            NSApp.setActivationPolicy(.regular)
            win.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            bridge.refreshNow()
            return
        }

        let content = MainStudioView(bridge: bridge)
        let hosting = NSHostingController(rootView: content)

        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 920, height: 630),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "LenSMC"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.isMovableByWindowBackground = true
        win.backgroundColor = NSColor(red: 0.0275, green: 0.0353, blue: 0.0510, alpha: 1.0)
        win.appearance = NSAppearance(named: .darkAqua)
        win.minSize = NSSize(width: 880, height: 590)
        win.isReleasedWhenClosed = false
        win.delegate = self
        win.contentViewController = hosting
        win.center()

        studioWindow = win
        NSApp.setActivationPolicy(.regular)
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        if (notification.object as? NSWindow) === studioWindow {
            // Return smoothly to menu bar accessory app when Studio window is closed
            NSApp.setActivationPolicy(.accessory)
        }
    }
}
