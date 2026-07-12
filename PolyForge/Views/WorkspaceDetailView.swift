import SwiftUI

// MARK: - WorkspaceDetailView
// Mirrors src/pages/WorkspaceDetail.jsx — terminal grid with panes
struct WorkspaceDetailView: View {
    @EnvironmentObject var vm: AppViewModel
    let workspaceId: String
    @State private var panes: [AgentPane] = []
    @State private var layoutCols: Int = 2

    private var workspace: Workspace? {
        vm.workspaces.first { $0.id == workspaceId }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(workspace?.name ?? "Workspace")
                        .font(.pfHeadingSm)
                        .foregroundColor(.pfCardForeground)
                        .lineLimit(1)
                    Text(workspace?.description.isEmpty ?? true ? "No description" : workspace!.description)
                        .font(.pfBodyXs)
                        .foregroundColor(.pfMutedForeground)
                        .lineLimit(1)
                }
                Spacer()
                Button(action: addPane) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 12))
                        Text("Add Pane")
                    }
                    .font(.pfBodyXs).fontWeight(.medium)
                    .foregroundColor(.pfCardForeground)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfBorder, lineWidth: 1))
                    .cornerRadius(6)
                }
            }
            .padding(16)
            .background(Color.pfCard.opacity(0.3))
            .overlay(alignment: .bottom) { Rectangle().fill(Color.pfBorder).frame(height: 1) }

            // Terminal grid
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: layoutCols), spacing: 12) {
                    ForEach(panes) { pane in
                        TerminalPaneView(
                            pane: pane,
                            output: vm.paneOutputs[pane.id] ?? [],
                            promptValue: Binding(
                                get: { vm.panePrompts[pane.id] ?? "" },
                                set: { vm.panePrompts[pane.id] = $0 }
                            ),
                            isRunning: vm.runningPanes.contains(pane.id),
                            onRun: {
                                vm.runAgent(paneId: pane.id, harnessType: pane.harness_type, language: pane.language, prompt: vm.panePrompts[pane.id] ?? "")
                            }
                        )
                        .frame(minHeight: 240)
                    }
                    // Add pane card
                    Button(action: addPane) {
                        VStack(spacing: 8) {
                            Image(systemName: "plus").font(.system(size: 22))
                            Text("Add Terminal Pane").font(.pfBodyXs).fontWeight(.medium)
                        }
                        .foregroundColor(.pfMutedForeground)
                        .frame(maxWidth: .infinity).minHeight(200)
                        .background(
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                                .foregroundColor(Color.pfBorder)
                        )
                    }
                }
                .padding(16)
            }
        }
        .background(Color.pfBackground)
        .navigationTitle(workspace?.name ?? "Workspace")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { initPanes() }
    }

    private func initPanes() {
        let defaults: [(String, String, String)] = [
            ("bridgemind-api", "claude_code", "typescript"),
            ("bridgemind-api", "codex", "typescript"),
            ("database", "cursor", "python"),
            ("bridgemind-api", "windsurf", "typescript"),
        ]
        let count = min(workspace?.pane_count ?? 4, 4)
        panes = (0..<count).map { i in
            let d = defaults[i % 4]
            return AgentPane(id: "pane-\(i)", workspace_id: workspaceId, name: d.0, harness_type: d.1, language: d.2, branch: workspace?.branch ?? "main", status: "idle", prompt: "", position: i, created_date: Date())
        }
    }

    private func addPane() {
        let types: [HarnessType] = HarnessType.allCases
        let next = types[panes.count % types.count]
        panes.append(AgentPane(id: "pane-\(panes.count)", workspace_id: workspaceId, name: workspace?.name ?? "pane", harness_type: next.rawValue, language: workspace?.primary_language ?? "typescript", branch: workspace?.branch ?? "main", status: "idle", prompt: "", position: panes.count, created_date: Date()))
    }
}