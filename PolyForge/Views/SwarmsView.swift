import SwiftUI

// MARK: - SwarmsView
// Mirrors src/pages/Swarms.jsx
struct SwarmsView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showCreate = false
    @State private var newName = ""
    @State private var newWorkspaceId = ""
    @State private var newTask = ""
    @State private var newPreset: TeamPreset = .leadExploreShipReview
    @State private var expandedSwarmId: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("\(vm.activeSwarmCount) active swarms")
                        .font(.pfBodySm).foregroundColor(.pfMutedForeground)
                    Spacer()
                    Button(action: { showCreate = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus").font(.system(size: 13))
                            Text("Dispatch Swarm")
                        }
                        .font(.pfBodySm).fontWeight(.medium)
                        .foregroundColor(.pfPrimaryForeground)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Color.pfPrimary).cornerRadius(6)
                    }
                }

                // Swarm template quick picks
                swarmTemplatesSection

                // Swarm runs
                PFSectionCard(headerTrailing: { EmptyView() }, title: "Swarm Runs") {
                    if vm.swarmRuns.isEmpty {
                        EmptyStateView(icon: "ant.fill", message: "No swarm runs yet. Dispatch a team of agents to work in parallel.")
                    } else {
                        VStack(spacing: 0) {
                            ForEach(vm.swarmRuns) { swarm in
                                swarmRow(swarm)
                                if swarm.id != vm.swarmRuns.last?.id {
                                    Divider().background(Color.pfBorder)
                                }
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Swarms")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) { createSheet }
    }

    private var swarmTemplatesSection: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Quick Deploy Templates") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(vm.swarmTemplates) { template in
                        Button(action: {
                            newName = template.name.lowercased().replacingOccurrences(of: " ", with: "-")
                            newTask = template.default_task_prompt
                            showCreate = true
                        }) {
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Image(systemName: template.icon).font(.system(size: 14)).foregroundColor(.pfPrimary)
                                    Spacer()
                                }
                                Text(template.name).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground).lineLimit(1)
                                Text(template.description).font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(2)
                                Text("\(template.agent_count) agents")
                                    .font(.pfMonoSm).foregroundColor(.pfPrimary)
                            }
                            .padding(12)
                            .frame(width: 200, alignment: .leading)
                            .background(Color.pfCard)
                            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
                            .cornerRadius(8)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(16)
            }
        }
    }

    private func swarmRow(_ swarm: SwarmRun) -> some View {
        VStack(spacing: 0) {
            Button(action: { expandedSwarmId = expandedSwarmId == swarm.id ? nil : swarm.id }) {
                HStack {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 6).fill(Color.pfPrimary.opacity(0.1)).frame(width: 36, height: 36)
                            .overlay(Image(systemName: "ant.fill").font(.system(size: 16)).foregroundColor(.pfPrimary))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(swarm.name).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground).lineLimit(1)
                            Text(swarm.task_description.isEmpty ? "No task description" : swarm.task_description)
                                .font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(1)
                            HStack(spacing: 4) {
                                Text(vm.workspaceName(swarm.workspace_id))
                                Text("·")
                                Text("\(swarm.agent_count) agents")
                            }
                            .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                        }
                    }
                    Spacer()
                    StatusBadge(status: PolyStatus.from(swarm.status), size: .xs)
                    Button(action: { vm.deleteSwarm(swarm.id) }) {
                        Image(systemName: "trash").font(.system(size: 13)).foregroundColor(.pfMutedForeground)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(16)
            }
            .buttonStyle(PlainButtonStyle())

            if expandedSwarmId == swarm.id {
                let runs = vm.runsForSwarm(swarm.id)
                if !runs.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(runs) { run in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(run.role.capitalized).font(.pfBodyXs).fontWeight(.medium).foregroundColor(.pfMutedForeground)
                                    HarnessBadge(type: HarnessType.from(run.harness_type), size: .xs)
                                    Text(run.language.capitalized).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                                    if run.tokens_used > 0 {
                                        Text("\(run.tokens_used) tokens").font(.pfMonoSm).foregroundColor(.pfMutedForeground)
                                    }
                                }
                                Spacer()
                                StatusBadge(status: PolyStatus.from(run.status), size: .xs)
                            }
                            .padding(12)
                            .background(Color.pfBackground)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfBorder, lineWidth: 1))
                            .cornerRadius(6)
                        }
                    }
                    .padding(16)
                    .background(Color.pfBackground.opacity(0.5))
                    .overlay(alignment: .top) { Rectangle().fill(Color.pfBorder).frame(height: 1) }
                }
            }
        }
    }

    private var createSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PFTextField(label: "Swarm Name", text: $newName, placeholder: "auth-refactor-swarm")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Workspace").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Workspace", selection: $newWorkspaceId) {
                            Text("Select workspace...").tag("")
                            ForEach(vm.workspaces) { ws in Text(ws.name).tag(ws.id) }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.pfBackground)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                        .cornerRadius(6)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Team Preset").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Preset", selection: $newPreset) {
                            ForEach(TeamPreset.allCases) { p in Text(p.label).tag(p) }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.pfBackground)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                        .cornerRadius(6)
                        Text(newPreset.description).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Task Description").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        TextField("Describe the mission for the swarm...", text: $newTask, axis: .vertical)
                            .font(.pfBodySm).foregroundColor(.pfCardForeground)
                            .lineLimit(3...6)
                            .padding(12)
                            .background(Color.pfBackground)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                            .cornerRadius(6)
                    }
                    PFButton(title: "Dispatch Swarm", icon: nil, isFullWidth: true) {
                        vm.dispatchSwarm(name: newName, workspaceId: newWorkspaceId, task: newTask, preset: newPreset)
                        showCreate = false
                        newName = ""; newWorkspaceId = ""; newTask = ""; newPreset = .leadExploreShipReview
                    }
                }
                .padding(16)
            }
            .background(Color.pfBackground)
            .navigationTitle("Dispatch Agent Swarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showCreate = false } } }
        }
    }
}