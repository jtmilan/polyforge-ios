import SwiftUI

// MARK: - SettingsView
// Mirrors src/pages/Settings.jsx
struct SettingsView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Manage your account, integrations, and preferences")
                    .font(.pfBodySm).foregroundColor(.pfMutedForeground)

                // Profile section
                PFSectionCard(headerTrailing: { EmptyView() }, title: "Profile") {
                    VStack(spacing: 12) {
                        PFTextField(label: "Full Name", text: .constant(vm.currentUser?.full_name ?? ""), placeholder: "Your name")
                        PFTextField(label: "Email", text: .constant(vm.currentUser?.email ?? ""), placeholder: "you@example.com", isDisabled: true)
                        PFButton(title: "Save Changes", icon: nil, style: .outline, isFullWidth: true) {}
                    }
                }

                // API Access section
                PFSectionCard(headerTrailing: { EmptyView() }, title: "API Access") {
                    VStack(spacing: 12) {
                        PFTextField(label: "API Key", text: .constant(""), placeholder: "Generate an API key for CLI access", leadingIcon: "key.fill")
                        PFButton(title: "Save Changes", icon: nil, style: .outline, isFullWidth: true) {}
                    }
                }

                // GitHub integration
                PFSectionCard(headerTrailing: { EmptyView() }, title: "GitHub Integration") {
                    VStack(spacing: 12) {
                        HStack {
                            Image(systemName: "powerplug.fill").font(.system(size: 14)).foregroundColor(.pfCompleted)
                            Text("Connected").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCompleted)
                            Spacer()
                            Text("repo scope").font(.pfMonoSm).foregroundColor(.pfMutedForeground)
                        }
                        .padding(12)
                        .background(Color.pfCompleted.opacity(0.05))
                        .cornerRadius(6)
                        Text("Polls commits every 5 minutes to trigger on_commit pipelines automatically.")
                            .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                    }
                }

                // Platform section
                PFSectionCard(headerTrailing: { EmptyView() }, title: "Platform") {
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("PolyForge").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                                Text("Polyglot Multi-Harness Agent Development Environment").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                            }
                            Spacer()
                            Text("v1.0.0").font(.pfMonoSm).foregroundColor(.pfMutedForeground)
                        }
                        Divider().background(Color.pfBorder)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Notifications").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                                Text("Agent run completions and swarm alerts").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                            }
                            Spacer()
                            PFButton(title: "Configure", icon: "bell.fill", style: .outline) {}
                        }
                    }
                }

                // Sign out
                VStack(alignment: .leading, spacing: 8) {
                    Text("Sign Out").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfError)
                    Text("End your session on this device").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                    PFButton(title: "Sign Out", icon: "rectangle.portrait.and.arrow.right", style: .destructive, isFullWidth: true) {}
                }
                .padding(16)
                .background(Color.pfError.opacity(0.05))
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfError.opacity(0.2), lineWidth: 1))
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}