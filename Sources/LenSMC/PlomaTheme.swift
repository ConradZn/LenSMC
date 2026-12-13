import SwiftUI

/// PrismUI V3 midnight obsidian + subtle spectral background wash & monochrome controls for LenSMC.
enum PlomaPalette {
    static let obsidian = Color(red: 0.0314, green: 0.0353, blue: 0.0471)   // #08090C
    static let surface = Color(red: 0.0588, green: 0.0667, blue: 0.0863)    // #0F1116
    static let surface2 = Color(red: 0.0784, green: 0.0902, blue: 0.1176)   // #14171E
    static let border = Color(red: 0.880, green: 0.920, blue: 1.0).opacity(0.09)
    static let borderBright = Color(red: 0.880, green: 0.920, blue: 1.0).opacity(0.17)

    static let textPrimary = Color(red: 0.961, green: 0.969, blue: 0.988)   // #F5F7FC
    static let textSecondary = Color(red: 0.612, green: 0.651, blue: 0.729) // #9CA6BA
    static let textMuted = Color(red: 0.424, green: 0.463, blue: 0.545)     // #6C768B

    // PrismUI V3 wallpaper background-only tints (cool ice-blue, misty sky, warm amber/copper — zero purple)
    static let prismCyan = Color(red: 0.294, green: 0.659, blue: 1.000)     // #4BA8FF
    static let prismMist = Color(red: 0.860, green: 0.915, blue: 0.985)     // #DBE9FB
    static let prismPeach = Color(red: 0.941, green: 0.573, blue: 0.243)    // #F0923E

    // Brushed Silver Chrome tokens (kept monochrome on foreground controls)
    static let violet = Color(red: 0.831, green: 0.839, blue: 0.867)        // #D4D6DD brushed silver
    static let indigo = Color(red: 0.541, green: 0.557, blue: 0.616)        // #8A8E9D deep chrome
    static let lilac = Color(red: 0.957, green: 0.965, blue: 0.980)         // #F4F6FA specular platinum
    static let emerald = Color(red: 0.224, green: 0.851, blue: 0.541)       // #39D98A
    static let amber = Color(red: 0.980, green: 0.729, blue: 0.278)         // #FABA47
    static let rose = Color(red: 0.984, green: 0.400, blue: 0.545)          // #FB668B
    static let sky = Color(red: 0.345, green: 0.733, blue: 0.992)           // #58BBFD

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [lilac, violet, indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var softGlowGradient: LinearGradient {
        LinearGradient(colors: [lilac.opacity(0.14), violet.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

/// Shared PrismUI V3 atmospheric background: deep obsidian with subtle ice-blue & warm-amber bottom wash strictly in the background.
struct PrismV3Background: View {
    var cornerRadius: CGFloat = 20
    var showBorder: Bool = true

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        ZStack {
            shape.fill(PlomaPalette.obsidian.opacity(cornerRadius > 0 ? 0.97 : 1.0))

            RadialGradient(
                colors: [PlomaPalette.prismCyan.opacity(0.095), Color.clear],
                center: .bottomLeading,
                startRadius: 8,
                endRadius: cornerRadius > 0 ? 240 : 520
            )
            .clipShape(shape)

            RadialGradient(
                colors: [PlomaPalette.prismMist.opacity(0.045), Color.clear],
                center: .bottom,
                startRadius: 6,
                endRadius: cornerRadius > 0 ? 190 : 380
            )
            .clipShape(shape)

            RadialGradient(
                colors: [PlomaPalette.prismPeach.opacity(0.095), Color.clear],
                center: .bottomTrailing,
                startRadius: 8,
                endRadius: cornerRadius > 0 ? 240 : 520
            )
            .clipShape(shape)

            if showBorder && cornerRadius > 0 {
                shape.strokeBorder(
                    LinearGradient(
                        colors: [
                            Color(red: 0.880, green: 0.920, blue: 1.0).opacity(0.18),
                            Color(red: 0.880, green: 0.920, blue: 1.0).opacity(0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
            }
        }
    }
}

/// Elevated Ploma Bento Card with optional top-right accent radial glow and subtle glass border.
struct PlomaBentoCard<Content: View>: View {
    let accentGlow: Color?
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    init(accentGlow: Color? = nil, padding: CGFloat = 16, @ViewBuilder content: @escaping () -> Content) {
        self.accentGlow = accentGlow
        self.padding = padding
        self.content = content
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PlomaPalette.surface)
                .overlay {
                    if let glow = accentGlow {
                        RadialGradient(
                            colors: [glow.opacity(0.14), Color.clear],
                            center: .topTrailing,
                            startRadius: 6,
                            endRadius: 210
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    (accentGlow ?? Color.white).opacity(accentGlow != nil ? 0.24 : 0.10),
                                    Color.white.opacity(0.05)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )

            content()
                .padding(padding)
        }
    }
}

/// Custom Ploma violet pill toggle switch (no generic macOS blue checkboxes).
struct PlomaPillToggle: View {
    let isOn: Bool
    var tint: Color = PlomaPalette.violet
    var disabled: Bool = false
    let action: (Bool) -> Void

    var body: some View {
        Button {
            guard !disabled else { return }
            action(!isOn)
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule(style: .continuous)
                    .fill(
                        isOn
                            ? AnyShapeStyle(LinearGradient(colors: [PlomaPalette.indigo, tint], startPoint: .leading, endPoint: .trailing))
                            : AnyShapeStyle(Color.white.opacity(0.11))
                    )
                    .frame(width: 40, height: 22)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(isOn ? tint.opacity(0.55) : Color.white.opacity(0.10), lineWidth: 0.8)
                    )

                Circle()
                    .fill(isOn ? PlomaPalette.obsidian : Color.white)
                    .frame(width: 16, height: 16)
                    .shadow(color: Color.black.opacity(0.35), radius: 2, y: 1)
                    .padding(3)
            }
            .contentShape(Capsule(style: .continuous))
            .animation(.spring(response: 0.22, dampingFraction: 0.82), value: isOn)
        }
        .buttonStyle(.plain)
        .contentShape(Capsule(style: .continuous))
        .opacity(disabled ? 0.38 : 1.0)
    }
}

/// Interactive horizontal segmented pill control styled in Ploma obsidian/violet.
struct PlomaSegmentedBar<Option: Hashable>: View {
    struct Item: Identifiable {
        let id: Option
        let title: String
        let icon: String?
    }

    let items: [Item]
    let selected: Option
    var tint: Color = PlomaPalette.violet
    var disabled: Bool = false
    let onSelect: (Option) -> Void

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items) { item in
                let isSelected = (item.id == selected)
                Button {
                    guard !disabled else { return }
                    onSelect(item.id)
                } label: {
                    HStack(spacing: 5) {
                        if let icon = item.icon {
                            Image(systemName: icon)
                                .font(.system(size: 11, weight: .semibold))
                        }
                        Text(item.title)
                            .font(.system(size: 11.5, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                    }
                    .foregroundColor(isSelected ? PlomaPalette.obsidian : PlomaPalette.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(
                                isSelected
                                    ? AnyShapeStyle(LinearGradient(colors: [Color.white, tint], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    : AnyShapeStyle(Color.white.opacity(0.001))
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(isSelected ? Color.white.opacity(0.18) : Color.clear, lineWidth: 0.8)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
                .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 13, style: .continuous)
                .fill(PlomaPalette.obsidian)
                .overlay(
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .strokeBorder(PlomaPalette.border, lineWidth: 1)
                )
        )
        .opacity(disabled ? 0.45 : 1.0)
    }
}

/// Compact telemetry status pill badge.
struct PlomaStatusBadge: View {
    let icon: String?
    let text: String
    let color: Color
    var pulsingDot: Bool = false

    var body: some View {
        HStack(spacing: 5) {
            if pulsingDot {
                Circle()
                    .fill(color)
                    .frame(width: 6.5, height: 6.5)
                    .shadow(color: color.opacity(0.8), radius: 3)
            } else if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(PlomaPalette.textPrimary)
                .lineLimit(1)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4.5)
        .background(
            Capsule(style: .continuous)
                .fill(color.opacity(0.13))
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(color.opacity(0.32), lineWidth: 0.8)
                )
        )
    }
}
