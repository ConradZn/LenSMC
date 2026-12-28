import SwiftUI
import AppKit

/// Native macOS 26 Tahoe adaptive Apple UI palette for LenSMC.
enum PlomaPalette {
    static let obsidian = Color(nsColor: .windowBackgroundColor)
    static let surface = Color(nsColor: .controlBackgroundColor).opacity(0.65)
    static let surface2 = Color(nsColor: .quaternaryLabelColor).opacity(0.28)
    static let border = Color(nsColor: .separatorColor).opacity(0.55)
    static let borderBright = Color(nsColor: .separatorColor).opacity(0.85)

    static let textPrimary = Color.primary
    static let textSecondary = Color.secondary
    static let textMuted = Color.secondary.opacity(0.75)

    static let prismCyan = Color.accentColor
    static let prismMist = Color.accentColor
    static let prismPeach = Color.accentColor

    static let violet = Color.accentColor
    static let indigo = Color(nsColor: .systemIndigo)
    static let lilac = Color.accentColor
    static let emerald = Color(nsColor: .systemGreen)
    static let amber = Color(nsColor: .systemOrange)
    static let rose = Color(nsColor: .systemRed)
    static let sky = Color(nsColor: .systemBlue)

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [Color.accentColor, Color(nsColor: .systemBlue)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var softGlowGradient: LinearGradient {
        LinearGradient(colors: [Color.accentColor.opacity(0.14), Color.accentColor.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

private struct LenVisualEffectFallback: NSViewRepresentable {
    let cornerRadius: CGFloat
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .popover
        v.blendingMode = .behindWindow
        v.state = .active
        v.wantsLayer = true
        v.layer?.cornerRadius = cornerRadius
        v.layer?.masksToBounds = true
        return v
    }
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

struct LenPopoverGlassModifier: ViewModifier {
    var cornerRadius: CGFloat = 20
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(macOS 26.0, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content
                .background(LenVisualEffectFallback(cornerRadius: cornerRadius))
                .clipShape(shape)
                .overlay(shape.strokeBorder(Color(nsColor: .separatorColor).opacity(0.45), lineWidth: 0.75))
        }
    }
}

/// Glossy 3D Apple System Settings sidebar icon badge (18×18).
struct LenSettingsIconBadge: View {
    let symbol: String
    let topColor: Color
    let bottomColor: Color

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4.8, style: .continuous)
                .fill(LinearGradient(colors: [topColor, bottomColor], startPoint: .top, endPoint: .bottom))
                .overlay(
                    RoundedRectangle(cornerRadius: 4.8, style: .continuous)
                        .fill(LinearGradient(colors: [Color.white.opacity(0.32), Color.clear], startPoint: .top, endPoint: .center))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 4.8, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.22), lineWidth: 0.5)
                )
                .shadow(color: bottomColor.opacity(0.32), radius: 1.5, y: 0.8)

            Image(systemName: symbol)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.18), radius: 0.5, y: 0.5)
        }
        .frame(width: 18, height: 18)
    }
}

/// Adaptive native window/popover background.
struct PrismV3Background: View {
    var cornerRadius: CGFloat = 20
    var showBorder: Bool = true

    var body: some View {
        if cornerRadius > 0 {
            Color.clear
        } else {
            Color(nsColor: .windowBackgroundColor)
        }
    }
}

/// Native Apple System Settings grouped section card.
struct PlomaBentoCard<Content: View>: View {
    let accentGlow: Color?
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    init(accentGlow: Color? = nil, padding: CGFloat = 14, @ViewBuilder content: @escaping () -> Content) {
        self.accentGlow = accentGlow
        self.padding = padding
        self.content = content
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(PlomaPalette.surface))
            .overlay(
                shape.strokeBorder(
                    accentGlow != nil ? accentGlow!.opacity(0.35) : PlomaPalette.border,
                    lineWidth: 0.75
                )
            )
    }
}

/// Native Apple macOS switch toggle.
struct PlomaPillToggle: View {
    let isOn: Bool
    var tint: Color = Color.accentColor
    var disabled: Bool = false
    let action: (Bool) -> Void

    var body: some View {
        Toggle("", isOn: Binding(get: { isOn }, set: { guard !disabled else { return }; action($0) }))
            .toggleStyle(.switch)
            .controlSize(.small)
            .labelsHidden()
            .disabled(disabled)
    }
}

/// Native Apple segmented control bar.
struct PlomaSegmentedBar<Option: Hashable>: View {
    struct Item: Identifiable {
        let id: Option
        let title: String
        let icon: String?
    }

    let items: [Item]
    let selected: Option
    var tint: Color = Color.accentColor
    var disabled: Bool = false
    let onSelect: (Option) -> Void

    var body: some View {
        HStack(spacing: 3) {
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
                    .foregroundColor(isSelected ? .white : .secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(isSelected ? Color.accentColor : Color.clear)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(PlomaPalette.surface2)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(PlomaPalette.border, lineWidth: 0.75)
                )
        )
        .opacity(disabled ? 0.45 : 1.0)
    }
}

/// Native capsule status badge.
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
            } else if let icon = icon {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(
            Capsule(style: .continuous)
                .fill(color.opacity(0.14))
                .overlay(Capsule().strokeBorder(color.opacity(0.32), lineWidth: 0.75))
        )
    }
}
