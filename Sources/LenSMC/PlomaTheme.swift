import SwiftUI

/// PrismUI monochrome obsidian + brushed silver palette & reusable Bento / Pill controls for LenSMC.
enum PlomaPalette {
    static let obsidian = Color(red: 0.0353, green: 0.0353, blue: 0.0431)   // #09090B
    static let surface = Color(red: 0.0706, green: 0.0706, blue: 0.0784)    // #121214
    static let surface2 = Color(red: 0.0824, green: 0.0824, blue: 0.0902)   // #151517
    static let border = Color.white.opacity(0.09)
    static let borderBright = Color.white.opacity(0.16)

    static let textPrimary = Color(red: 0.961, green: 0.961, blue: 0.961)   // #F5F5F5
    static let textSecondary = Color(red: 0.639, green: 0.639, blue: 0.639) // #A3A3A3
    static let textMuted = Color(red: 0.443, green: 0.443, blue: 0.478)     // #71717A

    // Brushed Silver Chrome tokens (kept under legacy property names for source compatibility)
    static let violet = Color(red: 0.831, green: 0.831, blue: 0.847)        // #D4D4D8 brushed silver
    static let indigo = Color(red: 0.541, green: 0.541, blue: 0.584)        // #8A8A95 deep chrome
    static let lilac = Color(red: 0.957, green: 0.957, blue: 0.961)         // #F4F4F5 specular platinum
    static let emerald = Color(red: 0.224, green: 0.851, blue: 0.541)       // #39D98A
    static let amber = Color(red: 0.980, green: 0.729, blue: 0.278)         // #FABA47
    static let rose = Color(red: 0.984, green: 0.400, blue: 0.545)          // #FB668B
    static let sky = Color(red: 0.345, green: 0.733, blue: 0.992)           // #58BBFD

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [lilac, violet, indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var softGlowGradient: LinearGradient {
        LinearGradient(colors: [lilac.opacity(0.16), violet.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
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
            .animation(.spring(response: 0.22, dampingFraction: 0.82), value: isOn)
        }
        .buttonStyle(.plain)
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
                                    : AnyShapeStyle(Color.clear)
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(isSelected ? Color.white.opacity(0.18) : Color.clear, lineWidth: 0.8)
                    )
                }
                .buttonStyle(.plain)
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
