import SwiftUI

// MARK: - TeamView
// Mirrors src/pages/Team.jsx
struct TeamView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showInvite = false
    @State private var inviteEmail = ""
    @State private var inviteRole = "user"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("\(vm.teamMembers.count) team member\(vm.teamMembers.count != 1 ? "s" : "")")
                        .font(.pfBodySm).foregroundColor(.pfMutedForeground)
                    Spacer()
                    Button(action: { showInvite = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "person.badge.plus").font(.system(size: 13))
                            Text("Invite")
                        }
                        .font(.pfBodySm).fontWeight(.medium)
                        .foregroundColor(.pfPrimaryForeground)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Color.pfPrimary).cornerRadius(6)
                    }
                }

                // Members list
                PFSectionCard(headerTrailing: { EmptyView() }, title: "Team Members") {
                    if vm.teamMembers.isEmpty {
                        EmptyStateView(icon: "person.3", message: "No team members yet.")
                    } else {
                        VStack(spacing: 0) {
                            ForEach(vm.teamMembers) { member in
                                memberRow(member)
                                if member.id != vm.teamMembers.last?.id {
                                    Divider().background(Color.pfBorder)
                                }
                            }
                        }
                    }
                }

                // Role descriptions
                VStack(spacing: 12) {
                    roleCard(icon: "crown.fill", title: "Admin", color: .pfClaudeCode, description: "Full access. Manages team billing, integrations, harness credentials, and can invite or remove members.")
                    roleCard(icon: "shield.fill", title: "Developer", color: .pfCodex, description: "Creates and runs workspaces, pipelines, and swarms. Connects harnesses and reads all team activity.")
                }
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Team")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showInvite) { inviteSheet }
    }

    private func memberRow(_ member: TeamMember) -> some View {
        let isAdmin = member.role == "admin"
        let isCurrentUser = member.id == vm.currentUser?.id
        return HStack {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.pfPrimaryAccentGradient)
                    .frame(width: 36, height: 36)
                    .overlay(
                        Text(String(member.full_name.first ?? "?").uppercased())
                            .font(.pfBodySm).fontWeight(.semibold)
                            .foregroundColor(.white)
                    )
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(member.full_name.isEmpty ? member.email : member.full_name)
                            .font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        if isCurrentUser {
                            Text("You")
                                .font(.pfMonoSm).foregroundColor(.pfMutedForeground)
                                .padding(.horizontal, 6).padding(.vertical, 1)
                                .background(Color.pfSecondary).cornerRadius(4)
                        }
                    }
                    Text(member.email).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                }
            }
            Spacer()
            HStack(spacing: 3) {
                Image(systemName: isAdmin ? "crown.fill" : "shield.fill").font(.system(size: 10))
                Text(isAdmin ? "Admin" : "Developer")
            }
            .font(.pfBodyXs).fontWeight(.medium)
            .foregroundColor(isAdmin ? .pfClaudeCode : .pfCodex)
            .padding(.horizontal, 8).padding(.vertical, 2)
            .background((isAdmin ? Color.pfClaudeCode : Color.pfCodex).opacity(0.1))
            .cornerRadius(6)
        }
        .padding(16)
    }

    private func roleCard(icon: String, title: String, color: Color, description: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 14)).foregroundColor(color)
                Text(title).font(.pfHeadingSm).foregroundColor(.pfCardForeground)
            }
            Text(description).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
        }
        .padding(16)
        .background(Color.pfCard)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
    }

    private var inviteSheet: some View {
        NavigationStack {
            VStack(spacing: 16) {
                PFTextField(label: "Email Address", text: $inviteEmail, placeholder: "developer@company.com", leadingIcon: "envelope")
                VStack(alignment: .leading, spacing: 6) {
                    Text("Role").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                    Picker("Role", selection: $inviteRole) {
                        Text("Developer").tag("user")
                        Text("Admin").tag("admin")
                    }
                    .pickerStyle(.segmented)
                }
                PFButton(title: "Send Invitation", icon: nil, isFullWidth: true) {
                    vm.inviteMember(email: inviteEmail, role: inviteRole)
                    showInvite = false
                    inviteEmail = ""
                }
                Spacer()
            }
            .padding(16)
            .background(Color.pfBackground)
            .navigationTitle("Invite Team Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showInvite = false } } }
        }
    }
}