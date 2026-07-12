import SwiftUI

// MARK: - PipelinesView
// Mirrors src/pages/Pipelines.jsx
struct PipelinesView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var searchText = ""
    @State private var showCreate = false
    @State private var newName = ""
    @State private var newWorkspaceId = ""
    @State private var newDescription = ""
    @State private var newTrigger = "manual"

    private var filtered: [Pipeline] {
        guard !searchText.isEmpty else { return vm.pipelines }
        return vm.pipelines.filter { $0.name.lowercased().contains(searchText.lowercased()) }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").font(.system(size: 13)).foregroundColor(.pfMutedForeground)
                        TextField("Search pipelines...", text: $searchText).font(.pfBodySm)
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(Color.pfCard)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfBorder, lineWidth: 1))
                    .cornerRadius(6)

                    Button(action: { showCreate = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus").font(.system(size: 13))
                            Text("New")
                        }
                        .font(.pfBodySm).fontWeight(.medium)
                        .foregroundColor(.pfPrimaryForeground)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Color.pfPrimary).cornerRadius(6)
                    }
                }

                if filtered.isEmpty {
                    EmptyStateView(icon: "flowchart.fill", message: "No pipelines yet. Create a DAG workflow to chain agents together.")
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(filtered) { pipeline in
                            pipelineCard(pipeline)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Pipelines")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) { createSheet }
    }

    private func pipelineCard(_ p: Pipeline) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                RoundedRectangle(cornerRadius: 6).fill(Color.pfPrimary.opacity(0.1)).frame(width: 36, height: 36)
                    .overlay(Image(systemName: "flowchart.fill").font(.system(size: 16)).foregroundColor(.pfPrimary))
                Spacer()
                StatusBadge(status: PolyStatus.from(p.status), size: .xs)
            }
            Text(p.name).font(.pfHeadingSm).foregroundColor(.pfCardForeground).lineLimit(1)
            if !p.description.isEmpty {
                Text(p.description).font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(2)
            }
            HStack(spacing: 10) {
                Label(vm.workspaceName(p.workspace_id), systemImage: "arrow.triangle.branch")
                Label("\(p.node_count) nodes", systemImage: "flowchart")
            }
            .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
            .padding(.top, 4)
            .overlay(alignment: .top) { Rectangle().fill(Color.pfBorder).frame(height: 1) }
        }
        .padding(16)
        .background(Color.pfCard)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
    }

    private var createSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PFTextField(label: "Pipeline Name", text: $newName, placeholder: "auth-feature-pipeline")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Workspace").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Workspace", selection: $newWorkspaceId) {
                            Text("Select workspace...").tag("")
                            ForEach(vm.workspaces) { ws in
                                Text(ws.name).tag(ws.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.pfBackground)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                        .cornerRadius(6)
                    }
                    PFTextField(label: "Description", text: $newDescription, placeholder: "What does this pipeline do?")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Trigger").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Trigger", selection: $newTrigger) {
                            ForEach(PipelineTrigger.allCases) { t in Text(t.label).tag(t.rawValue) }
                        }
                        .pickerStyle(.segmented)
                    }
                    PFButton(title: "Create Pipeline", icon: nil, isFullWidth: true) {
                        vm.createPipeline(name: newName, workspaceId: newWorkspaceId, description: newDescription, trigger: newTrigger)
                        showCreate = false
                        newName = ""; newWorkspaceId = ""; newDescription = ""; newTrigger = "manual"
                    }
                }
                .padding(16)
            }
            .background(Color.pfBackground)
            .navigationTitle("Create Pipeline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showCreate = false } } }
        }
    }
}