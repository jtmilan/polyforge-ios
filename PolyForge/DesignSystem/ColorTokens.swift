import SwiftUI

// MARK: - Core Color Tokens (matches CSS custom properties)
extension Color {
    // Backgrounds
    static let pfBackground = Color(red: 0.051, green: 0.059, blue: 0.078)   // #0D0F14
    static let pfTerminalBg = Color(red: 0.031, green: 0.039, blue: 0.059)   // #080A0F
    static let pfCard = Color(red: 0.071, green: 0.078, blue: 0.102)        // #12141F
    static let pfCardForeground = Color(red: 0.843, green: 0.843, blue: 0.843)
    static let pfPopover = Color(red: 0.051, green: 0.059, blue: 0.086)

    // Primary — Violet
    static let pfPrimary = Color(red: 0.486, green: 0.227, blue: 0.929)      // #7C3AED
    static let pfPrimaryForeground = Color.white

    // Accent — Cyan
    static let pfAccent = Color(red: 0.024, green: 0.714, blue: 0.929)       // #06B6D4
    static let pfAccentForeground = Color.white

    // Secondary / Muted
    static let pfSecondary = Color(red: 0.082, green: 0.086, blue: 0.114)
    static let pfSecondaryForeground = Color(red: 0.843, green: 0.843, blue: 0.843)
    static let pfMuted = Color(red: 0.078, green: 0.078, blue: 0.094)
    static let pfMutedForeground = Color(red: 0.427, green: 0.435, blue: 0.502)

    // Border
    static let pfBorder = Color(red: 0.106, green: 0.110, blue: 0.141)
    static let pfInputBorder = Color(red: 0.094, green: 0.098, blue: 0.129)

    // Destructive
    static let pfDestructive = Color(red: 0.929, green: 0.282, blue: 0.282)

    // Status Colors
    static let pfIdle = Color(red: 0.376, green: 0.376, blue: 0.400)         // zinc-500
    static let pfQueued = Color(red: 0.118, green: 0.376, blue: 0.882)        // blue-500
    static let pfRunning = Color(red: 0.024, green: 0.714, blue: 0.929)      // cyan-500
    static let pfCompleted = Color(red: 0.039, green: 0.722, blue: 0.506)    // emerald-500
    static let pfError = Color(red: 0.929, green: 0.263, blue: 0.263)        // red-500
    static let pfDraft = Color(red: 0.400, green: 0.400, blue: 0.435)        // zinc-400
    static let pfActive = Color(red: 0.039, green: 0.722, blue: 0.506)      // emerald-500
    static let pfArchived = Color(red: 0.376, green: 0.376, blue: 0.400)    // zinc-500

    // Harness Brand Colors
    static let pfClaudeCode = Color(red: 0.486, green: 0.227, blue: 0.929)   // #7C3AED violet
    static let pfCodex = Color(red: 0.024, green: 0.714, blue: 0.929)        // #06B6D4 cyan
    static let pfCursor = Color(red: 0.961, green: 0.620, blue: 0.043)       // #F59E0B amber
    static let pfWindsurf = Color(red: 0.039, green: 0.722, blue: 0.506)     // #10B981 emerald
    static let pfMCPGeneric = Color(red: 0.545, green: 0.361, blue: 0.965)   // #8B5CF6 purple

    // Role Colors
    static let pfRoleLead = Color(red: 0.486, green: 0.227, blue: 0.929)     // violet
    static let pfRoleExplore = Color(red: 0.024, green: 0.714, blue: 0.929)  // cyan
    static let pfRoleShip = Color(red: 0.961, green: 0.620, blue: 0.043)    // amber
    static let pfRoleReview = Color(red: 0.039, green: 0.722, blue: 0.506)  // emerald
}

// MARK: - Gradient Helpers
extension Color {
    /// Primary → Accent gradient for avatars and hero accents
    static var pfPrimaryAccentGradient: LinearGradient {
        LinearGradient(
            colors: [.pfPrimary, .pfAccent],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Hero banner gradient: primary/10 via card to accent/5
    static var pfHeroGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.pfPrimary.opacity(0.1),
                Color.pfCard,
                Color.pfAccent.opacity(0.05)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Grid background pattern overlay
    static var pfGridPattern: some View {
        GeometryReader { geo in
            let spacing: CGFloat = 24
            Path { path in
                var x: CGFloat = 0
                while x < geo.size.width {
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x, y: geo.size.height))
                    x += spacing
                }
                var y: CGFloat = 0
                while y < geo.size.height {
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    y += spacing
                }
            }
            .stroke(Color.pfPrimary.opacity(0.04), lineWidth: 1)
        }
    }
}

// MARK: - View Modifiers
struct PFCardStyle: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.pfCard)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.pfBorder, lineWidth: 1)
            )
    }
}

extension View {
    func pfCard(padding: CGFloat = 16) -> some View {
        modifier(PFCardStyle(padding: padding))
    }
}