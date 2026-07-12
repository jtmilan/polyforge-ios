import SwiftUI

// MARK: - DashboardView
// Mirrors src/pages/Dashboard.jsx
struct DashboardView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroBanner
                statsGrid
                recentActivitySection
                harnessFleetSection
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: Hero
    private var heroBanner: some View {
        ZStack {
            Color.pfHeroGradient
            Color.pfGridPattern.opacity(0.3)
            VStack(alignment: .leading, spacing: 8) {
                Text("Command your ") + Text("agent fleet").pfGradient + Text(".")
                Text("Polyglot multi-harness development — run Claude Code, Codex, Cursor, and Windsurf in parallel across languages.")
                    .font(.pfBodySm)
                    .foregroundColor(.pfMutedForeground)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .frame(maxWidth: .infinity)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
    }

    // MARK: Stats
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(label: "Workspaces", value: "\(vm.workspaces.count)", icon: "cube.box.fill", iconColor: .pfClaudeCode, iconBg: .pfClaudeCode.opacity(0.1))
            StatCard(label: "Harnesses", value: "\(vm.connectedHarnessCount)", icon: "plug.fill", iconColor: .pfCodex, iconBg: .pfCodex.opacity(0.1))
            StatCard(label: "Agent Runs", value: "\(vm.usageRecords.reduce(0) { $0 + $1.runs })", icon: "waveform", iconColor: .pfCompleted, iconBg: .pfCompleted.opacity(0.1))
            StatCard(label: "Tokens Used", value: "\(vm.usageRecords.reduce(0) { $0 + $1.tokens })", icon: "creditcard.fill", iconColor: .pfCursor, iconBg: .pfCursor.opacity(0.1))
        }
    }

    // MARK: Recent Activity
    private var recentActivitySection: some View {
        VStack(spacing: 12) {
            PFSectionCard(headerTrailing: {
                NavigationLink(destination: WorkspacesView()) {
                    HStack(spacing: 2) {
                        Text("View all")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.pfBodySm)
                    .foregroundColor(.pfPrimary)
                }
            }, title: "Recent Workspaces") {
                VStack(spacing: 0) {
                    ForEach(vm.workspaces.prefix(4)) { ws in
                        NavigationLink(destination: WorkspaceDetailView(workspaceId: ws.id)) {
                            HStack {
                                HStack(spacing: 12) {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(Color.pfPrimary.opacity(0.1))
                                        .frame(width: 36, height: 36)
                                        .overlay(Image(systemName: "cube.box.fill").font(.system(size: 15)).foregroundColor(.pfPrimary))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(ws.name).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground).lineLimit(1)
                                        Text(ws.primary_language.capitalized).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                                    }
                                }
                                Spacer()
                                StatusBadge(status: PolyStatus.from(ws.status), size: .xs)
                            }
                            .padding(16)
                        }
                        .buttonStyle(PlainButtonStyle())
                        if ws.id != vm.workspaces.prefix(4).last?.id {
                            Divider().background(Color.pfBorder)
                        }
                    }
                }
            }

            PFSectionCard(headerTrailing: {
                NavigationLink(destination: SwarmsView()) {
                    HStack(spacing: 2) {
                        Text("View all")
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.pfBodySm)
                    .foregroundColor(.pfPrimary)
                }
            }, title: "Recent Agent Runs") {
                VStack(spacing: 0) {
                    ForEach(Array(vm.agentRuns.values.flatMap { $0 }.prefix(4))) { run in
                        HStack {
                            HStack(spacing: 12) {
                                Image(systemName: "bolt.fill")
                                    .font(.system(size: 15))
                                    .foregroundColor(.pfMutedForeground)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(run.prompt.isEmpty ? "Untitled run" : run.prompt)
                                        .font(.pfBodySm).fontWeight(.medium)
                                        .foregroundColor(.pfCardForeground).lineLimit(1)
                                    HStack(spacing: 6) {
                                        HarnessBadge(type: HarnessType.from(run.harness_type), size: .xs)
                                        Text(run.language.capitalized).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                                    }
                                }
                            }
                            Spacer()
                            StatusBadge(status: PolyStatus.from(run.status), size: .xs)
                        }
                        .padding(16)
                        if run.id != vm.agentRuns.values.flatMap { $0 }.prefix(4).last?.id {
                            Divider().background(Color.pfBorder)
                        }
                    }
                }
            }
        }
    }

    // MARK: Harness Fleet
    private var harnessFleetSection: some View {
        PFSectionCard(headerTrailing: {
            NavigationLink(destination: HarnessesView()) {
                HStack(spacing: 2) {
                    Text("Manage")
                    Image(systemName: "arrow.up.right")
                }
                .font(.pfBodySm)
                .foregroundColor(.pfPrimary)
            }
        }, title: "Harness Fleet") {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(HarnessType.allCases) { type in
                    let count = vm.harnesses.filter { $0.type == type.rawValue && $0.status == "connected" }.count
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(type.config.color.opacity(0.1))
                            .frame(width: 32, height: 32)
                            .overlay(Circle().fill(type.config.color).frame(width: 12, height: 12))
                        Text(type.config.label)
                            .font(.pfBodyXs)
                            .fontWeight(.medium)
                            .foregroundColor(.pfCardForeground)
                        Text(count > 0 ? "\(count) connected" : "Not connected")
                            .font(.pfBodyXs)
                            .foregroundColor(count > 0 ? type.config.color : .pfMutedForeground)
                    }
                }
            }
            .padding(16)
        }
    }
}