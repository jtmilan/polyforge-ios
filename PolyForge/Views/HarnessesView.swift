import SwiftUI

// MARK: - HarnessesView
// Mirrors src/pages/Harnesses.jsx
struct HarnessesView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var showCreate = false
    @State private var newName = ""
    @State private var newType = "claude_code"
    @State private var newApiKey = ""
    @State private var newMcpEndpoint = ""
    @State private var newDescription = ""
    @State private var newLanguages: Set<String> = ["javascript", "typescript", "python"]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("\(vm.connectedHarnessCount) of \(HarnessType.allCases.count) harness types connected")
                        .font(.pfBodySm).foregroundColor(.pfMutedForeground)
                    Spacer()
                    Button(action: { showCreate = true }) {
                        HStack(spacing: 4) {
                            Image(systemName: "plus").font(.system(size: 13))
                            Text("Connect")
                        }
                        .font(.pfBodySm).fontWeight(.medium)
                        .foregroundColor(.pfPrimaryForeground)
                        .padding(.horizontal, 16).padding(.vertical, 8)
                        .background(Color.pfPrimary).cornerRadius(6)
                    }
                }

                // Harness type overview grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(HarnessType.allCases) { type in
                        let count = vm.harnesses.filter { $0.type == type.rawValue }.count
                        VStack(alignment: .leading, spacing: 6) {
                            RoundedRectangle(cornerRadius: 6).fill(type.config.color.opacity(0.1)).frame(width: 36, height: 36)
                                .overlay(Circle().fill(type.config.color).frame(width: 14, height: 14))
                            Text(type.config.label).font(.pfBodySm).fontWeight(.semibold).foregroundColor(.pfCardForeground)
                            Text(type.config.description).font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(2)
                            Text(count > 0 ? "\(count) connected" : "Not connected")
                                .font(.pfBodyXs).fontWeight(.medium)
                                .foregroundColor(count > 0 ? type.config.color : .pfMutedForeground)
                        }
                        .padding(12)
                        .background(Color.pfCard)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(count > 0 ? Color.pfBorder : Color.pfBorder.opacity(0.5), lineWidth: 1))
                    }
                }

                // Connected harnesses list
                PFSectionCard(headerTrailing: { EmptyView() }, title: "Connected Harnesses") {
                    if vm.harnesses.isEmpty {
                        EmptyStateView(icon: "plug", message: "No harnesses connected yet. Connect Claude Code, Codex, Cursor, or Windsurf to start dispatching agents.")
                    } else {
                        VStack(spacing: 0) {
                            ForEach(vm.harnesses) { conn in
                                harnessRow(conn)
                                if conn.id != vm.harnesses.last?.id {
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
        .navigationTitle("Harnesses")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) { createSheet }
    }

    private func harnessRow(_ conn: HarnessConnector) -> some View {
        let config = HarnessType.from(conn.type).config
        return HStack {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 6).fill(config.color.opacity(0.1)).frame(width: 36, height: 36)
                    .overlay(Circle().fill(config.color).frame(width: 14, height: 14)
                        .modifier(PulsingModifier(isPulsing: conn.status == "connected")))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(conn.name).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground).lineLimit(1)
                        HarnessBadge(type: HarnessType.from(conn.type), size: .xs)
                    }
                    Text(conn.description ?? config.description)
                        .font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(1)
                    if !conn.language_scope.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 4) {
                                ForEach(conn.language_scope, id: \.self) { lang in
                                    Text(lang.capitalized)
                                        .font(.pfMonoSm)
                                        .foregroundColor(.pfMutedForeground)
                                        .padding(.horizontal, 6).padding(.vertical, 2)
                                        .background(Color.pfSecondary)
                                        .cornerRadius(4)
                                }
                            }
                        }
                    }
                }
            }
            Spacer()
            VStack(spacing: 8) {
                StatusBadge(status: PolyStatus.from(conn.status), size: .xs)
                Button(action: { vm.deleteHarness(conn.id) }) {
                    Image(systemName: "trash").font(.system(size: 13)).foregroundColor(.pfMutedForeground)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(16)
    }

    private var createSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    PFTextField(label: "Harness Name", text: $newName, placeholder: "My Claude Code Agent")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Harness Type").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Type", selection: $newType) {
                            ForEach(HarnessType.allCases) { t in
                                Text(t.config.label).tag(t.rawValue)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.pfBackground)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                        .cornerRadius(6)
                        Text(HarnessType.from(newType).config.description)
                            .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                    }
                    PFTextField(label: "API Key", text: $newApiKey, placeholder: "sk-...", isSecure: true, leadingIcon: "key.fill")
                    if newType == "mcp_generic" {
                        PFTextField(label: "MCP Endpoint URL", text: $newMcpEndpoint, placeholder: "https://mcp.example.com/v1", leadingIcon: "link")
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Language Scope").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(["javascript", "typescript", "python", "rust", "go", "java", "ruby", "swift", "kotlin"], id: \.self) { lang in
                                    Button(action: {
                                        if newLanguages.contains(lang) { newLanguages.remove(lang) }
                                        else { newLanguages.insert(lang) }
                                    }) {
                                        Text(lang.capitalized)
                                            .font(.pfBodyXs).fontWeight(.medium)
                                            .foregroundColor(newLanguages.contains(lang) ? .pfPrimary : .pfMutedForeground)
                                            .padding(.horizontal, 10).padding(.vertical, 4)
                                            .background(newLanguages.contains(lang) ? Color.pfPrimary.opacity(0.1) : Color.clear)
                                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(newLanguages.contains(lang) ? Color.pfPrimary.opacity(0.3) : Color.pfBorder, lineWidth: 1))
                                            .cornerRadius(6)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                        }
                    }
                    PFButton(title: "Connect Harness", icon: nil, isFullWidth: true) {
                        vm.createHarness(name: newName, type: newType, apiKey: newApiKey, mcpEndpoint: newMcpEndpoint, languages: Array(newLanguages), description: newDescription)
                        showCreate = false
                        resetForm()
                    }
                }
                .padding(16)
            }
            .background(Color.pfBackground)
            .navigationTitle("Connect AI Harness")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showCreate = false } } }
        }
    }

    private func resetForm() {
        newName = ""; newType = "claude_code"; newApiKey = ""; newMcpEndpoint = ""; newDescription = ""
        newLanguages = ["javascript", "typescript", "python"]
    }
}