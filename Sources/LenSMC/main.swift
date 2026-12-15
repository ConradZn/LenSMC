import AppKit
import Foundation
import SwiftUI

// Fast headless icon export mode used by build_app.sh (renders exact L✦ .iconset & 1024 PNG)
if CommandLine.arguments.count >= 3 && CommandLine.arguments[1] == "--render-icons" {
    let outDir = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
    let iconsetDir = outDir.appendingPathComponent("AppIcon.iconset", isDirectory: true)
    let fm = FileManager.default
    try? fm.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

    func savePNG(_ size: Int, padded: Bool, to url: URL) {
        let img = LenSMCIcon.fullColorNSImage(size: CGFloat(size), padded: padded)
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: size,
            pixelsHigh: size,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else { return }

        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        img.draw(in: NSRect(x: 0, y: 0, width: size, height: size), from: .zero, operation: .copy, fraction: 1.0)
        NSGraphicsContext.restoreGraphicsState()

        if let data = rep.representation(using: .png, properties: [:]) {
            try? data.write(to: url)
        }
    }

    let specs: [(String, Int)] = [
        ("icon_16x16.png", 16),
        ("icon_16x16@2x.png", 32),
        ("icon_32x32.png", 32),
        ("icon_32x32@2x.png", 64),
        ("icon_128x128.png", 128),
        ("icon_128x128@2x.png", 256),
        ("icon_256x256.png", 256),
        ("icon_256x256@2x.png", 512),
        ("icon_512x512.png", 512),
        ("icon_512x512@2x.png", 1024)
    ]

    for (name, px) in specs {
        savePNG(px, padded: true, to: iconsetDir.appendingPathComponent(name))
    }
    savePNG(1024, padded: false, to: outDir.appendingPathComponent("icon-1024.png"))
    print("Rendered L✦ iconset to \(iconsetDir.path)")
    exit(0)
}

if CommandLine.arguments.count >= 3 && CommandLine.arguments[1] == "--render-screenshots" {
    let outDir = URL(fileURLWithPath: CommandLine.arguments[2], isDirectory: true)
    try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

    let app = NSApplication.shared
    app.setActivationPolicy(.prohibited)
    app.appearance = NSAppearance(named: .darkAqua)

    let bridge = LenovoHardwareBridge()
    let prevLang = bridge.language
    bridge.language = .en
    // Wait up to 2.5s for live LenSMC.kext / SMC sensors & battery info to populate
    for _ in 0..<25 {
        RunLoop.main.run(until: Date().addingTimeInterval(0.10))
        if bridge.battery.percent > 0 && bridge.cpuTempC != nil { break }
    }

    func capture<V: View>(_ view: V, size: NSSize, filename: String) {
        let host = NSHostingView(rootView: view)
        host.appearance = NSAppearance(named: .darkAqua)
        host.frame = NSRect(origin: .zero, size: size)
        let win = NSWindow(contentRect: NSRect(origin: NSPoint(x: -4000, y: -4000), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
        win.isOpaque = false
        win.backgroundColor = .clear
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = host
        win.orderBack(nil)
        host.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.30))

        if let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: Int(size.width * 2),
            pixelsHigh: Int(size.height * 2),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
        ) {
            rep.size = size
            host.cacheDisplay(in: host.bounds, to: rep)
            if let data = rep.representation(using: .png, properties: [:]) {
                try? data.write(to: outDir.appendingPathComponent(filename))
            }
        }
        win.orderOut(nil)
    }

    let studioSize = NSSize(width: 960, height: 660)
    capture(MainStudioView(bridge: bridge, initialTab: .dashboard).frame(width: 960, height: 660).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)), size: studioSize, filename: "dashboard.png")
    capture(MainStudioView(bridge: bridge, initialTab: .power).frame(width: 960, height: 660).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)), size: studioSize, filename: "power.png")
    capture(MainStudioView(bridge: bridge, initialTab: .controls).frame(width: 960, height: 660).clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous)), size: studioSize, filename: "controls.png")

    let popView = MenuBarPopoverView(bridge: bridge, onOpenStudio: {}, onQuit: {})
        .padding(14)
        .background(Color(red: 0.025, green: 0.028, blue: 0.036))
    let popHost = NSHostingView(rootView: popView)
    popHost.appearance = NSAppearance(named: .darkAqua)
    let popFit = popHost.fittingSize
    capture(popView, size: NSSize(width: ceil(popFit.width), height: ceil(popFit.height)), filename: "menubar.png")

    bridge.language = prevLang
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
