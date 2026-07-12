import SwiftUI

// MARK: - WorkspacesView
// Mirrors src/pages/Workspaces.jsx
struct WorkspacesView: View {
    @EnvironmentObject var vm: AppViewModel
    @State private var searchText = ""
    @State private var showCreate = false
    @State private var newName = ""
    @State private var newDescription = ""
    @State private var newLanguage = "polyglot"
    @State private var newBranch = "main"
    @State private var newRepoUrl = ""

    private var filtered: [Workspace] {
        guard !searchText.isEmpty else { return vm.workspaces }
        return vm.workspaces.filter {
            $0.name.lowercased().contains(searchText.lowercased()) ||
            $0.description.lowercased().contains(searchText.lowercased())
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass").font(.system(size: 13)).foregroundColor(.pfMutedForeground)
                        TextField("Search workspaces...", text: $searchText)
                            .font(.pfBodySm)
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
                    EmptyStateView(icon: "cube.box", message: "No workspaces found. Create one to get started.")
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(filtered) { ws in
                            NavigationLink(destination: WorkspaceDetailView(workspaceId: ws.id)) {
                                workspaceCard(ws)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Workspaces")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) {
            createSheet
        }
    }

    private func workspaceCard(_ ws: Workspace) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.pfPrimary.opacity(0.1))
                    .frame(width: 36, height: 36)
                    .overlay(Image(systemName: "cube.box.fill").font(.system(size: 16)).foregroundColor(.pfPrimary))
                Spacer()
                StatusBadge(status: PolyStatus.from(ws.status), size: .xs)
            }
            Text(ws.name).font(.pfHeadingSm).foregroundColor(.pfCardForeground).lineLimit(1)
            if !ws.description.isEmpty {
                Text(ws.description).font(.pfBodyXs).foregroundColor(.pfMutedForeground).lineLimit(2)
            }
            HStack(spacing: 6) {
                Text(LanguageOption.find(ws.primary_language)?.label ?? ws.primary_language.capitalized)
                    .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                Text("·").foregroundColor(.pfMutedForeground)
                Text(ws.branch).font(.pfMonoSm).foregroundColor(.pfMutedForeground)
            }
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
                    PFTextField(label: "Name", text: $newName, placeholder: "my-awesome-project")
                    PFTextField(label: "Description", text: $newDescription, placeholder: "What are you building?")
                    PFTextField(label: "Default Branch", text: $newBranch, placeholder: "main")
                    PFTextField(label: "Repository URL (optional)", text: $newRepoUrl, placeholder: "https://github.com/org/repo")

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Primary Language").font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                        Picker("Language", selection: $newLanguage) {
                            ForEach(LanguageOption.all) { lang in
                                Text(lang.label).tag(lang.id)
                            }
                        }
                        .pickerStyle(.menu)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Color.pfBackground)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.pfInputBorder, lineWidth: 1))
                        .cornerRadius(6)
                    }

                    PFButton(title: "Create Workspace", icon: nil, isFullWidth: true) {
                        vm.createWorkspace(name: newName, description: newDescription, language: newLanguage, branch: newBranch, repoUrl: newRepoUrl)
                        showCreate = false
                        resetForm()
                    }
                }
                .padding(16)
            }
            .background(Color.pfBackground)
            .navigationTitle("Create Workspace")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showCreate = false }
                }
            }
        }
    }

    private func resetForm() {
        newName = ""; newDescription = ""; newLanguage = "polyglot"; newBranch = "main"; newRepoUrl = ""
    }
}