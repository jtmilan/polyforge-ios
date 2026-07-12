import SwiftUI

// MARK: - StatusBadge
// Mirrors src/components/StatusBadge.jsx
struct StatusBadge: View {
    let status: PolyStatus
    var size: BadgeSize = .sm

    enum BadgeSize {
        case xs, sm, md

        var font: Font {
            switch self {
            case .xs: return .pfMonoSm
            case .sm: return .pfMono
            case .md: return .pfBodySm
            }
        }

        var padding: CGFloat {
            switch self {
            case .xs: return 2
            case .sm: return 2
            case .md: return 4
            }
        }

        var dotSize: CGFloat {
            switch self {
            case .xs: return 5
            case .sm: return 6
            case .md: return 6
            }
        }

        var spacing: CGFloat {
            switch self {
            case .xs: return 3
            case .sm: return 5
            case .md: return 5
            }
        }
    }

    private var config: StatusConfig { status.config }

    var body: some View {
        HStack(spacing: size.spacing) {
            Circle()
                .fill(config.dotColor)
                .frame(width: size.dotSize, height: size.dotSize)
                .modifier(PulsingModifier(isPulsing: config.pulses))

            Text(config.label)
                .font(size.font)
                .fontWeight(.medium)
                .foregroundColor(config.color)
        }
        .padding(.horizontal, size.padding + 2)
        .padding(.vertical, size.padding)
        .background(config.bgColor.opacity(0.1))
        .cornerRadius(6)
    }
}

// MARK: - HarnessBadge
// Mirrors src/components/HarnessBadge.jsx
struct HarnessBadge: View {
    let type: HarnessType
    var size: StatusBadge.BadgeSize = .sm
    var showDot: Bool = true

    private var config: HarnessConfig { type.config }

    var body: some View {
        HStack(spacing: size.spacing) {
            if showDot {
                Circle()
                    .fill(config.color)
                    .frame(width: size.dotSize, height: size.dotSize)
            }
            Text(config.label)
                .font(size.font)
                .fontWeight(.medium)
                .foregroundColor(config.color)
        }
        .padding(.horizontal, size.padding + 2)
        .padding(.vertical, size.padding)
        .background(config.color.opacity(0.1))
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(config.color.opacity(0.3), lineWidth: 1)
        )
        .cornerRadius(6)
    }
}

// MARK: - Pulsing Animation
struct PulsingModifier: ViewModifier {
    let isPulsing: Bool
    @State private var pulse = false

    func body(content: Content) -> some View {
        if isPulsing {
            content
                .scaleEffect(pulse ? 1.3 : 0.8)
                .opacity(pulse ? 0.6 : 1.0)
                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: pulse)
                .onAppear { pulse = true }
        } else {
            content
        }
    }
}