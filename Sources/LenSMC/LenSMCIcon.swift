import AppKit
import SwiftUI
import CoreGraphics

/// Renders the 3D macOS dark-graphite & machined-chrome Lightning-L icon for LenSMC:
/// A sculpted 3D lightning bolt carved cleanly into the silhouette of an "L" (Reference 1 Framer-style 3D chrome).
enum LenSMCIcon {
    private static func mapPoint(_ x: CGFloat, _ y: CGFloat, in rect: CGRect) -> CGPoint {
        let sx = rect.width / 64.0
        let sy = rect.height / 64.0
        return CGPoint(x: rect.minX + x * sx, y: rect.minY + (64.0 - y) * sy)
    }

    /// Rounded polygon helper for machined 3D chrome facets with crisp subtle corner radii.
    private static func roundedPolyPath(_ pts: [(CGFloat, CGFloat)], radius: CGFloat, in rect: CGRect) -> CGPath {
        let mapped = pts.map { mapPoint($0.0, $0.1, in: rect) }
        let r = radius * (rect.width / 64.0)
        let p = CGMutablePath()
        let n = mapped.count
        guard n >= 3 else { return p }
        for i in 0..<n {
            let prev = mapped[(i - 1 + n) % n]
            let curr = mapped[i]
            let next = mapped[(i + 1) % n]
            let v1 = CGPoint(x: prev.x - curr.x, y: prev.y - curr.y)
            let v2 = CGPoint(x: next.x - curr.x, y: next.y - curr.y)
            let len1 = hypot(v1.x, v1.y)
            let len2 = hypot(v2.x, v2.y)
            let cr = min(r, len1 * 0.35, len2 * 0.35)
            let start = CGPoint(x: curr.x + v1.x / len1 * cr, y: curr.y + v1.y / len1 * cr)
            let end = CGPoint(x: curr.x + v2.x / len2 * cr, y: curr.y + v2.y / len2 * cr)
            if i == 0 {
                p.move(to: start)
            } else {
                p.addLine(to: start)
            }
            p.addQuadCurve(to: end, control: curr)
        }
        p.closeSubpath()
        return p
    }

    /// Upper shard of the Lightning-L: vertical-leaning lightning blade forming the stem of "L".
    private static func makeUpperShard(in rect: CGRect) -> CGPath {
        // Bold vertical-left L stem with sharp top-right lightning slant & inner lightning notch cut
        return roundedPolyPath([
            (22.5, 13.0), // top-left crisp corner
            (36.0, 13.0), // top-right lightning crown
            (29.8, 30.2), // lightning inner bend
            (37.5, 30.2), // lightning mid-tooth right
            (27.2, 41.2), // sharp diagonal bolt cut separating upper stem & lower foot
            (18.5, 41.2)  // outer left L stem base
        ], radius: 1.5, in: rect)
    }

    /// Lower shard of the Lightning-L: sculpted lightning-cut foot forming the horizontal bar of "L".
    private static func makeLowerShard(in rect: CGRect) -> CGPath {
        // Forms the clean horizontal base of "L" with matching diagonal lightning cut & pointed energy tail
        return roundedPolyPath([
            (29.8, 42.8), // upper-left meeting the diagonal lightning seam
            (46.8, 42.8), // bold right foot of L (top edge)
            (41.2, 51.0), // sharp tapered lightning-blade right tip
            (18.5, 51.0), // solid bottom-left corner of L
            (18.5, 43.2)  // meets stem base cleanly
        ], radius: 1.5, in: rect)
    }

    /// Menu bar icon: crisp Lightning-L silhouette.
    static func menuBarImage(showStar: Bool, isWarning: Bool) -> NSImage {
        let size = NSSize(width: 20, height: 18)
        let img = NSImage(size: size, flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.setAllowsAntialiasing(true)
            ctx.setShouldAntialias(true)

            let gridRect = CGRect(x: -1.4, y: -2.4, width: 22.8, height: 22.8)
            ctx.saveGState()
            ctx.addPath(makeUpperShard(in: gridRect))
            ctx.addPath(makeLowerShard(in: gridRect))
            ctx.setFillColor(NSColor.labelColor.cgColor)
            ctx.fillPath()
            ctx.restoreGState()

            if isWarning && !showStar {
                let dotRect = CGRect(x: rect.maxX - 5.2, y: 1.5, width: 4.2, height: 4.2)
                ctx.addEllipse(in: dotRect)
                ctx.setFillColor(NSColor.systemOrange.cgColor)
                ctx.fillPath()
            }
            return true
        }
        img.isTemplate = !isWarning
        return img
    }

    /// Renders a single machined 3D chrome shard (Reference 1 Framer-style metallic bevel + extrusion + shadow).
    private static func draw3DChromeShard(_ path: CGPath, in ctx: CGContext, tileRect: CGRect, cs: CGColorSpace, gradStart: CGPoint, gradEnd: CGPoint, brightTop: Bool) {
        let s = tileRect.width / 64.0

        // 1. Soft dark ambient drop shadow on the graphite surface
        ctx.saveGState()
        ctx.setShadow(
            offset: CGSize(width: 0.6 * s, height: -3.2 * s),
            blur: 5.5 * s,
            color: CGColor(colorSpace: cs, components: [0.0, 0.0, 0.0, 0.72])!
        )
        ctx.addPath(path)
        ctx.setFillColor(CGColor(colorSpace: cs, components: [0.08, 0.08, 0.09, 1.0])!)
        ctx.fillPath()
        ctx.restoreGState()

        // 2. Crisp 3D metallic underside extrusion (1.4px down-right bevel thickness)
        ctx.saveGState()
        ctx.translateBy(x: 0.45 * s, y: -1.35 * s)
        ctx.addPath(path)
        ctx.setFillColor(CGColor(colorSpace: cs, components: [0.28, 0.28, 0.31, 1.0])!)
        ctx.fillPath()
        ctx.restoreGState()

        // 3. Main brushed aluminum / liquid chrome metallic face
        ctx.saveGState()
        ctx.addPath(path)
        ctx.clip()
        let cols: [CGColor] = brightTop ? [
            CGColor(colorSpace: cs, components: [1.000, 1.000, 1.000, 1.0])!, // specular white highlight
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!, // satin aluminum
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!, // brushed silver mid
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!  // deep titanium shadow
        ] : [
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!,
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!,
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!,
            CGColor(colorSpace: cs, components: [0.975, 0.975, 0.985, 1.0])!
        ]
        let grad = CGGradient(colorsSpace: cs, colors: cols as CFArray, locations: [0.0, 0.34, 0.72, 1.0])!
        ctx.drawLinearGradient(grad, start: gradStart, end: gradEnd, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

        // 4. Machined specular inner top-edge bevel highlight
        ctx.addPath(path)
        ctx.setLineWidth(1.4 * s)
        ctx.setStrokeColor(CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.55])!)
        ctx.strokePath()
        ctx.restoreGState()
    }

    /// Full-color 3D macOS dark-graphite squircle with machined 3D chrome Lightning-L icon.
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

            if padded {
                ctx.saveGState()
                ctx.setShadow(
                    offset: CGSize(width: 0, height: -rect.width * 0.020),
                    blur: rect.width * 0.038,
                    color: CGColor(colorSpace: cs, components: [0.0, 0.0, 0.0, 0.58])!
                )
                ctx.addPath(bgPath)
                ctx.setFillColor(CGColor(colorSpace: cs, components: [0.11, 0.11, 0.12, 1.0])!)
                ctx.fillPath()
                ctx.restoreGState()
            }

            ctx.saveGState()
            ctx.addPath(bgPath)
            ctx.clip()

            // Authentic macOS Dark Mode icon graphite grey (#2E2E31 -> #202022 -> #141416)
            let bgCols = [
                CGColor(colorSpace: cs, components: [0.165, 0.165, 0.180, 1.0])!,
                CGColor(colorSpace: cs, components: [0.095, 0.095, 0.106, 1.0])!,
                CGColor(colorSpace: cs, components: [0.038, 0.038, 0.044, 1.0])!
            ] as CFArray
            let bgGrad = CGGradient(colorsSpace: cs, colors: bgCols, locations: [0.0, 0.52, 1.0])!
            ctx.drawLinearGradient(
                bgGrad,
                start: CGPoint(x: tileRect.midX, y: tileRect.maxY),
                end: CGPoint(x: tileRect.midX, y: tileRect.minY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )

            // Soft overhead satin diffuse sheen
            let sheenCenter = CGPoint(x: tileRect.midX, y: tileRect.maxY - tileRect.height * 0.12)
            let sheenCols = [
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.08])!,
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.02])!,
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.00])!
            ] as CFArray
            let sheen = CGGradient(colorsSpace: cs, colors: sheenCols, locations: [0.0, 0.45, 1.0])!
            ctx.drawRadialGradient(
                sheen,
                startCenter: sheenCenter, startRadius: 0,
                endCenter: sheenCenter, endRadius: tileRect.width * 0.65,
                options: [.drawsAfterEndLocation]
            )

            // Subtle PrismUI V3 bottom atmospheric gradient wash (wallpaper ice-blue -> mist -> warm amber, weak & refined)
            let leftGlowCenter = CGPoint(x: tileRect.minX + tileRect.width * 0.22, y: tileRect.minY - tileRect.height * 0.02)
            let leftGlowCols = [
                CGColor(colorSpace: cs, components: [0.29, 0.66, 1.00, 0.00])!,
                CGColor(colorSpace: cs, components: [0.29, 0.66, 1.00, 0.00])!,
                CGColor(colorSpace: cs, components: [0.29, 0.66, 1.00, 0.00])!
            ] as CFArray
            let leftGlow = CGGradient(colorsSpace: cs, colors: leftGlowCols, locations: [0.0, 0.48, 1.0])!
            ctx.drawRadialGradient(
                leftGlow,
                startCenter: leftGlowCenter, startRadius: 0,
                endCenter: leftGlowCenter, endRadius: tileRect.width * 0.56,
                options: [.drawsAfterEndLocation]
            )

            let midGlowCenter = CGPoint(x: tileRect.midX, y: tileRect.minY - tileRect.height * 0.04)
            let midGlowCols = [
                CGColor(colorSpace: cs, components: [0.88, 0.93, 1.00, 0.00])!,
                CGColor(colorSpace: cs, components: [0.88, 0.93, 1.00, 0.00])!
            ] as CFArray
            let midGlow = CGGradient(colorsSpace: cs, colors: midGlowCols, locations: [0.0, 1.0])!
            ctx.drawRadialGradient(
                midGlow,
                startCenter: midGlowCenter, startRadius: 0,
                endCenter: midGlowCenter, endRadius: tileRect.width * 0.40,
                options: [.drawsAfterEndLocation]
            )

            let rightGlowCenter = CGPoint(x: tileRect.maxX - tileRect.width * 0.22, y: tileRect.minY - tileRect.height * 0.02)
            let rightGlowCols = [
                CGColor(colorSpace: cs, components: [0.95, 0.57, 0.24, 0.00])!,
                CGColor(colorSpace: cs, components: [0.95, 0.57, 0.24, 0.00])!,
                CGColor(colorSpace: cs, components: [0.95, 0.57, 0.24, 0.00])!
            ] as CFArray
            let rightGlow = CGGradient(colorsSpace: cs, colors: rightGlowCols, locations: [0.0, 0.48, 1.0])!
            ctx.drawRadialGradient(
                rightGlow,
                startCenter: rightGlowCenter, startRadius: 0,
                endCenter: rightGlowCenter, endRadius: tileRect.width * 0.56,
                options: [.drawsAfterEndLocation]
            )

            // Render lower shard first, then upper lightning stem shard (clean 3D depth separation)
            draw3DChromeShard(
                makeLowerShard(in: tileRect),
                in: ctx, tileRect: tileRect, cs: cs,
                gradStart: mapPoint(44, 41, in: tileRect),
                gradEnd: mapPoint(18, 52, in: tileRect),
                brightTop: false
            )
            draw3DChromeShard(
                makeUpperShard(in: tileRect),
                in: ctx, tileRect: tileRect, cs: cs,
                gradStart: mapPoint(36, 13, in: tileRect),
                gradEnd: mapPoint(18, 41, in: tileRect),
                brightTop: true
            )

            // Subtle top-lit macOS glass squircle bevel rim
            let rimW = max(1.0, tileRect.width * (1.25 / 64.0))
            ctx.beginTransparencyLayer(in: tileRect, auxiliaryInfo: nil)
            ctx.addPath(bgPath)
            ctx.setLineWidth(rimW * 2.0)
            ctx.setStrokeColor(CGColor(colorSpace: cs, components: [1, 1, 1, 1])!)
            ctx.strokePath()
            ctx.setBlendMode(.sourceIn)
            let rimCols = [
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.24])!,
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.07])!,
                CGColor(colorSpace: cs, components: [1.0, 1.0, 1.0, 0.04])!
            ] as CFArray
            let rimGrad = CGGradient(colorsSpace: cs, colors: rimCols, locations: [0.0, 0.45, 1.0])!
            ctx.drawLinearGradient(
                rimGrad,
                start: CGPoint(x: tileRect.midX, y: tileRect.maxY),
                end: CGPoint(x: tileRect.midX, y: tileRect.minY),
                options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
            )
            ctx.endTransparencyLayer()

            ctx.restoreGState()
            return true
        }
    }
}

struct LenSMCIconView: View {
    let size: CGFloat

    private static let cachedBundleIcon: NSImage? = {
        if let url = Bundle.main.url(forResource: "AppIcon", withExtension: "icns") {
            return NSImage(contentsOf: url)
        }
        return nil
    }()

    var body: some View {
        if let img = Self.cachedBundleIcon {
            Image(nsImage: img)
                .resizable()
                .interpolation(.high)
                .frame(width: size / 0.805, height: size / 0.805)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.265, style: .continuous))
        } else {
            Image(nsImage: LenSMCIcon.fullColorNSImage(size: max(size * 2, 64), padded: false))
                .resizable()
                .interpolation(.high)
                .frame(width: size, height: size)
        }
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
