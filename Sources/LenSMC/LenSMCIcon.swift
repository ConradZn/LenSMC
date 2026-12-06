import AppKit
import SwiftUI
import CoreGraphics

/// Renders the Ploma-family geometric "L" + 4-point violet sparkle logo for LenSMC:
/// - Menu bar: crisp geometric "L", with the Ploma violet 4-point star lighting up on active hardware events / performance mode
/// - App & Window icon: deep obsidian (#07090D) + violet radial glow (#B448FA / #7C5CFF) + pure white (#F8F8FA) "L" + violet sparkle star
enum LenSMCIcon {
    private static func mapPoint(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
        let sx = rect.width / 64.0
        let sy = rect.height / 64.0
        return CGPoint(x: rect.minX + x * sx, y: rect.minY + (64.0 - y) * sy)
    }

    /// Geometric Bauhaus "L" path matching Ploma Studio's exact 5.2-unit stroke weight & visual footprint.
    static func makeLPath(in rect: CGRect) -> CGPath {
        let p = CGMutablePath()
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { mapPoint(x, y, in: rect) }

        // Crisp geometric L: vertical stem (x: 16..21.4, y: 21..52) + horizontal foot (x: 16..39.5, y: 46.6..52)
        p.move(to: pt(16.0, 21.0))
        p.addLine(to: pt(21.4, 21.0))
        p.addLine(to: pt(21.4, 46.6))
        p.addLine(to: pt(39.5, 46.6))
        p.addLine(to: pt(39.5, 52.0))
        p.addLine(to: pt(16.0, 52.0))
        p.closeSubpath()

        return p
    }

    /// Exact Ploma Studio 4-point sparkle star path centered at (48, 18.5) in 64x64 grid.
    static func makeStarPath(in rect: CGRect) -> CGPath {
        let p = CGMutablePath()
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { mapPoint(x, y, in: rect) }

        p.move(to: pt(48.0, 11.0))
        p.addCurve(to: pt(55.5, 18.5), control1: pt(48.0, 16.5), control2: pt(50.0, 18.5))
        p.addCurve(to: pt(48.0, 26.0), control1: pt(50.0, 18.5), control2: pt(48.0, 20.5))
        p.addCurve(to: pt(40.5, 18.5), control1: pt(48.0, 20.5), control2: pt(46.0, 18.5))
        p.addCurve(to: pt(48.0, 11.0), control1: pt(46.0, 18.5), control2: pt(48.0, 16.5))
        p.closeSubpath()

        return p
    }

    static func drawVioletStar(in ctx: CGContext, rect: CGRect, cs: CGColorSpace) {
        let starPath = makeStarPath(in: rect)
        ctx.saveGState()
        ctx.addPath(starPath)
        ctx.clip()

        let starColors = [
            CGColor(colorSpace: cs, components: [0.545, 0.431, 1.000, 1.0])!, // #8B6EFF
            CGColor(colorSpace: cs, components: [0.706, 0.282, 0.980, 1.0])!, // #B448FA
            CGColor(colorSpace: cs, components: [0.863, 0.608, 1.000, 1.0])!  // #DC9BFF
        ] as CFArray
        let starGrad = CGGradient(colorsSpace: cs, colors: starColors, locations: [0.0, 0.52, 1.0])!
        ctx.drawLinearGradient(
            starGrad,
            start: mapPoint(40.5, 11.0, in: rect),
            end: mapPoint(55.5, 26.0, in: rect),
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        ctx.restoreGState()
    }

    /// Menu bar icon: crisp geometric "L" + Ploma violet star when connected/active or pulsing on hotkey!
    static func menuBarImage(showStar: Bool, isWarning: Bool) -> NSImage {
        let size = NSSize(width: 20, height: 18)
        let img = NSImage(size: size, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            let cs = CGColorSpace(name: CGColorSpace.sRGB)!
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)

            let gridRect = CGRect(x: -1.6, y: -2.6, width: 24.0, height: 24.0)

            let lPath = makeLPath(in: gridRect)
            ctx.saveGState()
            ctx.addPath(lPath)
            ctx.setFillColor(NSColor.labelColor.cgColor)
            ctx.fillPath()
            ctx.restoreGState()

            if showStar {
                let starGrid = CGRect(x: -2.8, y: -3.0, width: 25.2, height: 25.2)
                drawVioletStar(in: ctx, rect: starGrid, cs: cs)
            } else if isWarning {
                let dotRect = CGRect(x: rect.maxX - 5.2, y: 1.5, width: 4.2, height: 4.2)
                ctx.addEllipse(in: dotRect)
                ctx.setFillColor(NSColor.systemOrange.cgColor)
                ctx.fillPath()
            }
            return true
        }
        img.isTemplate = (!showStar && !isWarning)
        return img
    }

    /// Full-color Ploma-style LenSMC squircle icon (#07090D + violet radial glow + #F8F8FA "L" + violet star).
    static func fullColorNSImage(size: CGFloat) -> NSImage {
        let nsSize = NSSize(width: size, height: size)
        return NSImage(size: nsSize, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            let cs = CGColorSpace(name: CGColorSpace.sRGB)!
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)

            let tileRect = rect.insetBy(dx: 0.5, dy: 0.5)
            let r = tileRect.width * 0.25
            let bgPath = CGPath(roundedRect: tileRect, cornerWidth: r, cornerHeight: r, transform: nil)

            ctx.saveGState()
            ctx.addPath(bgPath)
            ctx.clip()

            ctx.setFillColor(CGColor(colorSpace: cs, components: [0.0275, 0.0353, 0.0510, 1.0])!)
            ctx.fill(tileRect)

            let glowCenter = CGPoint(
                x: tileRect.minX + tileRect.width * 0.72,
                y: tileRect.minY + tileRect.height * 0.78
            )
            let glowColors = [
                CGColor(colorSpace: cs, components: [0.706, 0.282, 0.980, 0.34])!,
                CGColor(colorSpace: cs, components: [0.486, 0.361, 1.000, 0.16])!,
                CGColor(colorSpace: cs, components: [0.0275, 0.0353, 0.0510, 0.0])!
            ] as CFArray
            let glowGrad = CGGradient(colorsSpace: cs, colors: glowColors, locations: [0.0, 0.50, 1.0])!
            ctx.drawRadialGradient(
                glowGrad,
                startCenter: glowCenter,
                startRadius: 0,
                endCenter: glowCenter,
                endRadius: tileRect.width * 0.72,
                options: [.drawsAfterEndLocation]
            )

            let lPath = makeLPath(in: tileRect)
            ctx.addPath(lPath)
            ctx.setFillColor(CGColor(colorSpace: cs, components: [0.973, 0.973, 0.980, 1.0])!)
            ctx.fillPath()

            drawVioletStar(in: ctx, rect: tileRect, cs: cs)

            ctx.addPath(bgPath)
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.14])!)
            ctx.setLineWidth(max(1.0, tileRect.width * (1.5 / 64.0)))
            ctx.strokePath()

            ctx.restoreGState()
            return true
        }
    }
}

struct LenSMCIconView: View {
    let size: CGFloat

    var body: some View {
        Image(nsImage: LenSMCIcon.fullColorNSImage(size: size))
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
    }
}

/// Standalone Ploma violet 4-point sparkle star SwiftUI shape for accents and OSD.
struct PlomaStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.5
        let ry = rect.height * 0.5
        let k: CGFloat = 0.266

        p.move(to: CGPoint(x: cx, y: rect.minY))
        p.addCurve(
            to: CGPoint(x: rect.maxX, y: cy),
            control1: CGPoint(x: cx, y: cy - ry * k),
            control2: CGPoint(x: cx + rx * k, y: cy)
        )
        p.addCurve(
            to: CGPoint(x: cx, y: rect.maxY),
            control1: CGPoint(x: cx + rx * k, y: cy),
            control2: CGPoint(x: cx, y: cy + ry * k)
        )
        p.addCurve(
            to: CGPoint(x: rect.minX, y: cy),
            control1: CGPoint(x: cx, y: cy + ry * k),
            control2: CGPoint(x: cx - rx * k, y: cy)
        )
        p.addCurve(
            to: CGPoint(x: cx, y: rect.minY),
            control1: CGPoint(x: cx - rx * k, y: cy),
            control2: CGPoint(x: cx, y: cy - ry * k)
        )
        p.closeSubpath()
        return p
    }
}
