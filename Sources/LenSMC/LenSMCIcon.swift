import AppKit
import SwiftUI
import CoreGraphics

/// Renders the custom sculpted "L" + dual-sparkle violet star logo for LenSMC:
/// - Menu bar: refined curved geometric "L" with a violet 4-point star when the driver is active
/// - App & Window icon: deep obsidian (#07090D) + violet radial glow + sculpted pearl-white "L" + violet constellation stars
enum LenSMCIcon {
    private static func mapPoint(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
        let sx = rect.width / 64.0
        let sy = rect.height / 64.0
        return CGPoint(x: rect.minX + x * sx, y: rect.minY + (64.0 - y) * sy)
    }

    /// Sculpted architectural "L" monogram with smooth superellipse outer/inner bend and rounded caps.
    static func makeLPath(in rect: CGRect) -> CGPath {
        let p = CGMutablePath()
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { mapPoint(x, y, in: rect) }

        // Top rounded cap (stem x: 15.2..22.2, top apex y = 14.5)
        p.move(to: pt(15.2, 18.0))
        p.addCurve(to: pt(18.7, 14.5), control1: pt(15.2, 15.9), control2: pt(16.7, 14.5))
        p.addCurve(to: pt(22.2, 18.0), control1: pt(20.7, 14.5), control2: pt(22.2, 15.9))

        // Inner vertical stem down into smooth inner curve
        p.addLine(to: pt(22.2, 37.8))
        p.addCurve(to: pt(28.6, 44.2), control1: pt(22.2, 42.0), control2: pt(24.4, 44.2))

        // Inner horizontal foot right to rounded right cap (foot y: 44.2..51.2, right apex x = 46.8)
        p.addLine(to: pt(43.3, 44.2))
        p.addCurve(to: pt(46.8, 47.7), control1: pt(45.4, 44.2), control2: pt(46.8, 45.7))
        p.addCurve(to: pt(43.3, 51.2), control1: pt(46.8, 49.7), control2: pt(45.4, 51.2))

        // Outer bottom foot left into deep smooth superellipse corner
        p.addLine(to: pt(27.6, 51.2))
        p.addCurve(to: pt(15.2, 38.8), control1: pt(19.6, 51.2), control2: pt(15.2, 46.8))

        // Outer vertical stem back to top
        p.addLine(to: pt(15.2, 18.0))
        p.closeSubpath()

        return p
    }

    /// Reusable 4-point sparkle star path centered at (cx, cy) with outer radius r in 64x64 grid.
    static func makeStarPath(cx: CGFloat, cy: CGFloat, r: CGFloat, in rect: CGRect) -> CGPath {
        let p = CGMutablePath()
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { mapPoint(x, y, in: rect) }
        let k = r * 0.255

        p.move(to: pt(cx, cy - r))
        p.addCurve(to: pt(cx + r, cy), control1: pt(cx, cy - k), control2: pt(cx + k, cy))
        p.addCurve(to: pt(cx, cy + r), control1: pt(cx + k, cy), control2: pt(cx, cy + k))
        p.addCurve(to: pt(cx - r, cy), control1: pt(cx, cy + k), control2: pt(cx - k, cy))
        p.addCurve(to: pt(cx, cy - r), control1: pt(cx - k, cy), control2: pt(cx, cy - k))
        p.closeSubpath()

        return p
    }

    static func drawVioletStar(cx: CGFloat, cy: CGFloat, r: CGFloat, alpha: CGFloat = 1.0, in ctx: CGContext, rect: CGRect, cs: CGColorSpace) {
        let starPath = makeStarPath(cx: cx, cy: cy, r: r, in: rect)
        ctx.saveGState()
        ctx.addPath(starPath)
        ctx.clip()

        let starColors = [
            CGColor(colorSpace: cs, components: [0.545, 0.431, 1.000, alpha])!, // #8B6EFF
            CGColor(colorSpace: cs, components: [0.706, 0.282, 0.980, alpha])!, // #B448FA
            CGColor(colorSpace: cs, components: [0.890, 0.680, 1.000, alpha])!  // #E3ADFF
        ] as CFArray
        let starGrad = CGGradient(colorsSpace: cs, colors: starColors, locations: [0.0, 0.50, 1.0])!
        ctx.drawLinearGradient(
            starGrad,
            start: mapPoint(cx - r, cy - r, in: rect),
            end: mapPoint(cx + r, cy + r, in: rect),
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
        )
        ctx.restoreGState()
    }

    /// Menu bar icon: crisp sculpted "L" + violet star when driver is active.
    static func menuBarImage(showStar: Bool, isWarning: Bool) -> NSImage {
        let size = NSSize(width: 20, height: 18)
        let img = NSImage(size: size, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            let cs = CGColorSpace(name: CGColorSpace.sRGB)!
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)

            let gridRect = CGRect(x: -1.8, y: -2.6, width: 23.8, height: 23.8)

            let lPath = makeLPath(in: gridRect)
            ctx.saveGState()
            ctx.addPath(lPath)
            ctx.setFillColor(NSColor.labelColor.cgColor)
            ctx.fillPath()
            ctx.restoreGState()

            if showStar {
                drawVioletStar(cx: 45.5, cy: 21.5, r: 9.8, in: ctx, rect: gridRect, cs: cs)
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

    /// Full-color obsidian squircle icon (#07090D + violet radial glow + sculpted pearl-white "L" + violet star constellation).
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

            // Deep obsidian base (#07090D)
            ctx.setFillColor(CGColor(colorSpace: cs, components: [0.0275, 0.0353, 0.0510, 1.0])!)
            ctx.fill(tileRect)

            // Primary violet radial ambient glow behind the star
            let glowCenter = CGPoint(
                x: tileRect.minX + tileRect.width * 0.70,
                y: tileRect.minY + tileRect.height * 0.72
            )
            let glowColors = [
                CGColor(colorSpace: cs, components: [0.706, 0.282, 0.980, 0.38])!,
                CGColor(colorSpace: cs, components: [0.486, 0.361, 1.000, 0.17])!,
                CGColor(colorSpace: cs, components: [0.0275, 0.0353, 0.0510, 0.0])!
            ] as CFArray
            let glowGrad = CGGradient(colorsSpace: cs, colors: glowColors, locations: [0.0, 0.48, 1.0])!
            ctx.drawRadialGradient(
                glowGrad,
                startCenter: glowCenter,
                startRadius: 0,
                endCenter: glowCenter,
                endRadius: tileRect.width * 0.74,
                options: [.drawsAfterEndLocation]
            )

            // Subtle indigo counter-glow in lower-left corner behind the curve of the L
            let bottomGlowCenter = CGPoint(
                x: tileRect.minX + tileRect.width * 0.22,
                y: tileRect.minY + tileRect.height * 0.20
            )
            let bottomGlowColors = [
                CGColor(colorSpace: cs, components: [0.486, 0.361, 1.000, 0.16])!,
                CGColor(colorSpace: cs, components: [0.0275, 0.0353, 0.0510, 0.0])!
            ] as CFArray
            let bottomGlow = CGGradient(colorsSpace: cs, colors: bottomGlowColors, locations: [0.0, 1.0])!
            ctx.drawRadialGradient(
                bottomGlow,
                startCenter: bottomGlowCenter,
                startRadius: 0,
                endCenter: bottomGlowCenter,
                endRadius: tileRect.width * 0.48,
                options: [.drawsAfterEndLocation]
            )

            // Sculpted "L" monogram with subtle pearl-white top-to-bottom sheen
            let lPath = makeLPath(in: tileRect)
            ctx.saveGState()
            ctx.addPath(lPath)
            ctx.clip()
            let lColors = [
                CGColor(colorSpace: cs, components: [1.000, 1.000, 1.000, 1.0])!, // #FFFFFF
                CGColor(colorSpace: cs, components: [0.945, 0.935, 0.992, 1.0])!  // #F1EEFD
            ] as CFArray
            let lGrad = CGGradient(colorsSpace: cs, colors: lColors, locations: [0.0, 1.0])!
            ctx.drawLinearGradient(
                lGrad,
                start: mapPoint(16, 14, in: tileRect),
                end: mapPoint(46, 52, in: tileRect),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            ctx.restoreGState()

            // Primary 4-point violet star + delicate secondary companion sparkle
            drawVioletStar(cx: 44.5, cy: 21.5, r: 9.8, alpha: 1.0, in: ctx, rect: tileRect, cs: cs)
            drawVioletStar(cx: 32.5, cy: 33.0, r: 3.6, alpha: 0.78, in: ctx, rect: tileRect, cs: cs)

            // Crisp translucent inner border
            ctx.addPath(bgPath)
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.15])!)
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

/// Standalone 4-point sparkle star SwiftUI shape for accents and HUD.
struct PlomaStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let cx = rect.midX
        let cy = rect.midY
        let rx = rect.width * 0.5
        let ry = rect.height * 0.5
        let k: CGFloat = 0.255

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
