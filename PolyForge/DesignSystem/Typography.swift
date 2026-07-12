import SwiftUI

// MARK: - Typography
// PolyForge uses Inter for headings/body and JetBrains Mono for terminal/code.
// In SwiftUI, we map to system rounded/mono equivalents since custom fonts
// require bundled font files. Replace with .custom("Inter", ...) if added.

extension Font {
    // Headings — Inter Bold (system rounded fallback)
    static let pfHeading = Font.system(.body, design: .rounded).weight(.bold)
    static let pfHeadingSm = Font.system(.subheadline, design: .rounded).weight(.semibold)
    static let pfHeadingLg = Font.system(.title2, design: .rounded).weight(.bold)
    static let pfHeadingXl = Font.system(.largeTitle, design: .rounded).weight(.bold)

    // Body — Inter
    static let pfBody = Font.system(.body)
    static let pfBodySm = Font.system(.caption)
    static let pfBodyXs = Font.system(.caption2)

    // Mono — JetBrains Mono (system mono fallback)
    static let pfMono = Font.system(.caption, design: .monospaced)
    static let pfMonoSm = Font.system(.caption2, design: .monospaced)
    static let pfMonoMd = Font.system(.body, design: .monospaced)
}

// MARK: - Text Style Helpers
extension Text {
    var pfGradient: some View {
        foregroundStyle(
            LinearGradient(
                colors: [.pfPrimary, .pfAccent],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}

// MARK: - Glow Modifier
struct GlowEffect: ViewModifier {
    let color: Color
    let radius: CGFloat
    let opacity: Double

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(opacity), radius: radius)
            .overlay(
                content
                    .opacity(0)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func pfGlow(_ color: Color = .pfPrimary, radius: CGFloat = 10, opacity: Double = 0.15) -> some View {
        modifier(GlowEffect(color: color, radius: radius, opacity: opacity))
    }
}