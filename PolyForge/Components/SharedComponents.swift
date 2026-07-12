import SwiftUI

// MARK: - StatCard
// Reusable stat card matching the dashboard pattern:
// label (top-left) + icon (top-right in tinted square) + big value below
struct StatCard: View {
    let label: String
    let value: String
    let icon: String  // SF Symbol name
    let iconColor: Color
    let iconBg: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(label)
                    .font(.pfBodySm)
                    .fontWeight(.medium)
                    .foregroundColor(.pfMutedForeground)
                Spacer()
                RoundedRectangle(cornerRadius: 6)
                    .fill(iconBg)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: icon)
                            .font(.system(size: 13))
                            .foregroundColor(iconColor)
                    )
            }
            Text(value)
                .font(.pfHeadingLg)
                .foregroundColor(.pfCardForeground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pfCard()
    }
}

// MARK: - PolyForgeCard Header
// Card with header row (title + optional trailing view) and content
struct PFSectionCard<HeaderTrailing: View, Content: View>: View {
    let title: String
    var headerTrailing: HeaderTrailing
    let content: Content

    init(@ViewBuilder headerTrailing: () -> HeaderTrailing, title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.headerTrailing = headerTrailing()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.pfHeadingSm)
                    .foregroundColor(.pfCardForeground)
                Spacer()
                headerTrailing
            }
            .padding(16)
            .overlay(alignment: .bottom) {
                Rectangle().fill(Color.pfBorder).frame(height: 1)
            }

            content
        }
        .background(Color.pfCard)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
    }
}

// MARK: - EmptyStateView
struct EmptyStateView: View {
    let icon: String
    let message: String
    var actionLabel: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundColor(.pfMutedForeground)
            Text(message)
                .font(.pfBodySm)
                .foregroundColor(.pfMutedForeground)
                .multilineTextAlignment(.center)
            if let action, let actionLabel {
                Button(actionLabel, action: action)
                    .font(.pfBodySm)
                    .foregroundColor(.pfPrimary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

// MARK: - PFButton
struct PFButton: View {
    let title: String
    let icon: String?
    var style: ButtonStyle = .primary
    var isLoading: Bool = false
    var isFullWidth: Bool = false
    let action: () -> Void

    enum ButtonStyle {
        case primary, outline, destructive, ghost
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if isLoading {
                    ProgressView()
                        .tint(style == .primary ? .pfPrimaryForeground : .pfMutedForeground)
                } else if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 13))
                }
                Text(isLoading ? "..." : title)
                    .font(.pfBodySm)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: isFullWidth ? .infinity : nil)
            .background(bgColor)
            .foregroundColor(fgColor)
            .overlay(borderOverlay)
            .cornerRadius(6)
        }
        .disabled(isLoading)
    }

    private var bgColor: Color {
        switch style {
        case .primary: return .pfPrimary
        case .outline, .ghost: return .clear
        case .destructive: return .clear
        }
    }

    private var fgColor: Color {
        switch style {
        case .primary: return .pfPrimaryForeground
        case .outline, .ghost: return .pfCardForeground
        case .destructive: return .pfError
        }
    }

    @ViewBuilder
    private var borderOverlay: some View {
        switch style {
        case .outline:
            RoundedRectangle(cornerRadius: 6).stroke(Color.pfBorder, lineWidth: 1)
        case .destructive:
            RoundedRectangle(cornerRadius: 6).stroke(Color.pfError.opacity(0.3), lineWidth: 1)
        default:
            EmptyView()
        }
    }
}

// MARK: - PFTextField
struct PFTextField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var isSecure: Bool = false
    var isDisabled: Bool = false
    var leadingIcon: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.pfBodySm)
                .fontWeight(.medium)
                .foregroundColor(.pfCardForeground)
            HStack(spacing: 8) {
                if let leadingIcon {
                    Image(systemName: leadingIcon)
                        .font(.system(size: 13))
                        .foregroundColor(.pfMutedForeground)
                }
                if isSecure {
                    SecureField(placeholder, text: $text)
                        .font(.pfBody)
                        .foregroundColor(.pfCardForeground)
                        .disabled(isDisabled)
                } else {
                    TextField(placeholder, text: $text)
                        .font(.pfBody)
                        .foregroundColor(.pfCardForeground)
                        .disabled(isDisabled)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.pfBackground)
            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
            .cornerRadius(6)
        }
    }
}