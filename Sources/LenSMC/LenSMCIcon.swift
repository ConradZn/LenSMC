import AppKit
import SwiftUI
import CoreGraphics

/// Renders the Tahoe Liquid Glass purple icon & menu bar glyph for LenSMC:
/// - Sculpted curved "L" (centered) + luminous 4-point star on rich violet liquid-glass squircle.
enum LenSMCIcon {
    private static func mapPoint(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
        let sx = rect.width / 64.0
        let sy = rect.height / 64.0
        return CGPoint(x: rect.minX + x * sx, y: rect.minY + (64.0 - y) * sy)
    }

    /// Sculpted architectural "L" monogram — optically centered inside the 64x64 grid.
    static func makeLPath(in rect: CGRect) -> CGPath {
        let p = CGMutablePath()
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { mapPoint(x, y, in: rect) }

        // Stem x: 18.0..25.0 (width 7.0), Foot y: 42.5..49.5 (height 7.0), total bounds x:18..47, y:14.5..49.5
        p.move(to: pt(18.0, 18.0))
        p.addCurve(to: pt(21.5, 14.5), control1: pt(18.0, 15.9), control2: pt(19.5, 14.5))
        p.addCurve(to: pt(25.0, 18.0), control1: pt(23.5, 14.5), control2: pt(25.0, 15.9))

        p.addLine(to: pt(25.0, 36.4))
        p.addCurve(to: pt(31.1, 42.5), control1: pt(25.0, 40.4), control2: pt(27.1, 42.5))

        p.addLine(to: pt(43.5, 42.5))
        p.addCurve(to: pt(47.0, 46.0), control1: pt(45.6, 42.5), control2: pt(47.0, 44.0))
        p.addCurve(to: pt(43.5, 49.5), control1: pt(47.0, 48.0), control2: pt(45.6, 49.5))

        p.addLine(to: pt(30.2, 49.5))
        p.addCurve(to: pt(18.0, 37.3), control1: pt(22.2, 49.5), control2: pt(18.0, 45.3))

        p.addLine(to: pt(18.0, 18.0))
        p.closeSubpath()

        return p
    }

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

    /// Menu bar icon: centered sculpted "L" + violet star when driver is active.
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
                let starPath = makeStarPath(cx: 42.0, cy: 23.5, r: 9.2, in: gridRect)
                ctx.saveGState()
                ctx.addPath(starPath)
                ctx.clip()
                let cols = [
                    CGColor(colorSpace: cs, components: [0.58, 0.44, 1.0, 1.0])!,
                    CGColor(colorSpace: cs, components: [0.74, 0.34, 0.99, 1.0])!,
                    CGColor(colorSpace: cs, components: [0.91, 0.72, 1.0, 1.0])!
                ] as CFArray
                let grad = CGGradient(colorsSpace: cs, colors: cols, locations: [0.0, 0.5, 1.0])!
                ctx.drawLinearGradient(grad, start: mapPoint(32, 14, in: gridRect), end: mapPoint(51, 33, in: gridRect), options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                ctx.restoreGState()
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

    /// Full-color macOS Tahoe Liquid Glass purple squircle icon.
    /// Pass `padded: true` for `.icns` app icons (exact Apple 824/1024 HIG squircle size + drop shadow).
    static func fullColorNSImage(size: CGFloat, padded: Bool = false) -> NSImage {
        let nsSize = NSSize(width: size, height: size)
        return NSImage(size: nsSize, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            let cs = CGColorSpace(name: CGColorSpace.sRGB)!
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)

            let inset = padded ? rect.width * 0.0975 : 0.5
            let tileRect = rect.insetBy(dx: inset, dy: inset)
            let cornerR = tileRect.width * 0.225
            let bgPath = CGPath(roundedRect: tileRect, cornerWidth: cornerR, cornerHeight: cornerR, transform: nil)

            // Soft macOS Tahoe elevation shadow around the squircle when padded for .icns
            if padded {
                ctx.saveGState()
                ctx.setShadow(
                    offset: CGSize(width: 0, height: -rect.width * 0.018),
                    blur: rect.width * 0.036,
                    color: CGColor(colorSpace: cs, components: [0.06, 0.02, 0.14, 0.42])!
                )
                ctx.addPath(bgPath)
                ctx.setFillColor(CGColor(colorSpace: cs, components: [0.35, 0.12, 0.72, 1.0])!)
                ctx.fillPath()
                ctx.restoreGState()
            }

            ctx.saveGState()
            ctx.addPath(bgPath)
            ctx.clip()

            // Rich vibrant Tahoe purple-indigo liquid glass gradient (matches App Store / Discord / Music brightness)
            let bgColors = [
                CGColor(colorSpace: cs, components: [0.655, 0.345, 1.000, 1.0])!, // #A758FF top
                CGColor(colorSpace: cs, components: [0.490, 0.184, 0.945, 1.0])!, // #7D2FF1 mid
                CGColor(colorSpace: cs, components: [0.278, 0.086, 0.620, 1.0])!  // #47169E bottom
            ] as CFArray
            let bgGrad = CGGradient(colorsSpace: cs, colors: bgColors, locations: [0.0, 0.48, 1.0])!
            ctx.drawLinearGradient(
                bgGrad,
                start: CGPoint(x: tileRect.midX, y: tileRect.maxY),
                end: CGPoint(x: tileRect.midX, y: tileRect.minY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )

            // Liquid Glass top specular dome light
            let topHighlightCenter = CGPoint(x: tileRect.midX, y: tileRect.maxY + tileRect.height * 0.12)
            let topGlowColors = [
                CGColor(colorSpace: cs, components: [1.0, 0.96, 1.0, 0.34])!,
                CGColor(colorSpace: cs, components: [0.92, 0.78, 1.0, 0.10])!,
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.0])!
            ] as CFArray
            let topGlow = CGGradient(colorsSpace: cs, colors: topGlowColors, locations: [0.0, 0.52, 1.0])!
            ctx.drawRadialGradient(
                topGlow,
                startCenter: topHighlightCenter,
                startRadius: 0,
                endCenter: topHighlightCenter,
                endRadius: tileRect.width * 0.78,
                options: [.drawsAfterEndLocation]
            )

            // Warm lilac ambient bloom behind the star
            let bloomCenter = mapPoint(42.0, 23.0, in: tileRect)
            let bloomColors = [
                CGColor(colorSpace: cs, components: [0.94, 0.72, 1.0, 0.36])!,
                CGColor(colorSpace: cs, components: [0.75, 0.38, 1.0, 0.0])!
            ] as CFArray
            let bloom = CGGradient(colorsSpace: cs, colors: bloomColors, locations: [0.0, 1.0])!
            ctx.drawRadialGradient(
                bloom,
                startCenter: bloomCenter,
                startRadius: 0,
                endCenter: bloomCenter,
                endRadius: tileRect.width * 0.45,
                options: [.drawsAfterEndLocation]
            )

            // Centered sculpted "L" with subtle Tahoe glass drop shadow
            let lPath = makeLPath(in: tileRect)
            ctx.saveGState()
            ctx.setShadow(
                offset: CGSize(width: 0, height: -tileRect.height * 0.022),
                blur: tileRect.width * 0.045,
                color: CGColor(colorSpace: cs, components: [0.16, 0.03, 0.36, 0.48])!
            )
            ctx.addPath(lPath)
            ctx.setFillColor(CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.98])!)
            ctx.fillPath()
            ctx.restoreGState()

            // Crisp translucent glass star nested cleanly in the upper-right of the L
            let starPath = makeStarPath(cx: 41.5, cy: 23.0, r: 9.0, in: tileRect)
            ctx.saveGState()
            ctx.setShadow(
                offset: CGSize(width: 0, height: -tileRect.height * 0.015),
                blur: tileRect.width * 0.04,
                color: CGColor(colorSpace: cs, components: [0.22, 0.04, 0.45, 0.38])!
            )
            ctx.addPath(starPath)
            ctx.clip()
            let starCols = [
                CGColor(colorSpace: cs, components: [1.00, 1.00, 1.00, 0.98])!,
                CGColor(colorSpace: cs, components: [0.93, 0.82, 1.00, 0.92])!
            ] as CFArray
            let starGrad = CGGradient(colorsSpace: cs, colors: starCols, locations: [0.0, 1.0])!
            ctx.drawLinearGradient(
                starGrad,
                start: mapPoint(34, 14, in: tileRect),
                end: mapPoint(50, 32, in: tileRect),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            ctx.restoreGState()

            // Liquid Glass inner edge rim highlight
            ctx.addPath(bgPath)
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.28])!)
            ctx.setLineWidth(max(1.0, tileRect.width * (1.8 / 64.0)))
            ctx.strokePath()

            ctx.restoreGState()
            return true
        }
    }
}

struct LenSMCIconView: View {
    let size: CGFloat

    var body: some View {
        Image(nsImage: LenSMCIcon.fullColorNSImage(size: size, padded: false))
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
        p.addCurve(to: CGPoint(x: rect.maxX, y: cy), control1: CGPoint(x: cx, y: cy - ry * k), control2: CGPoint(x: cx + rx * k, y: cy))
        p.addCurve(to: CGPoint(x: cx, y: rect.maxY), control1: CGPoint(x: cx + rx * k, y: cy), control2: CGPoint(x: cx, y: cy + ry * k))
        p.addCurve(to: CGPoint(x: rect.minX, y: cy), control1: CGPoint(x: cx, y: cy + ry * k), control2: CGPoint(x: cx - rx * k, y: cy))
        p.addCurve(to: CGPoint(x: cx, y: rect.minY), control1: CGPoint(x: cx - rx * k, y: cy), control2: CGPoint(x: cx, y: cy - ry * k))
        p.closeSubpath()
        return p
    }
}
