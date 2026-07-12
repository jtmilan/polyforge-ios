import SwiftUI

// MARK: - AppViewModel
// Central observable holding all app state and data.
// Currently serves mock data — replace API methods with real Base44 SDK calls.
// The view layer doesn't change; only the data source.

@MainActor
final class AppViewModel: ObservableObject {

    // MARK: Published State
    @Published var currentUser: TeamMember?
    @Published var workspaces: [Workspace] = []
    @Published var harnesses: [HarnessConnector] = []
    @Published var pipelines: [Pipeline] = []
    @Published var swarmRuns: [SwarmRun] = []
    @Published var agentRuns: [String: [AgentRun]] = [:]
    @Published var usageRecords: [UsageRecord] = []
    @Published var teamMembers: [TeamMember] = []
    @Published var swarmTemplates: [SwarmTemplate] = []
    @Published var isLoading = false

    // Terminal state
    @Published var paneOutputs: [String: [TerminalLine]] = [:]
    @Published var panePrompts: [String: String] = [:]
    @Published var runningPanes: Set<String> = []

    // MARK: Init — Load Mock Data
    init() {
        loadMockData()
    }

    // MARK: - Mock Data
    private func loadMockData() {
        let now = Date()

        currentUser = TeamMember(id: "u1", full_name: "Alex Chen", email: "alex@polyforge.dev", role: "admin", created_date: now)

        teamMembers = [
            TeamMember(id: "u1", full_name: "Alex Chen", email: "alex@polyforge.dev", role: "admin", created_date: now),
            TeamMember(id: "u2", full_name: "Sam Rivera", email: "sam@polyforge.dev", role: "user", created_date: now),
            TeamMember(id: "u3", full_name: "Jordan Lee", email: "jordan@polyforge.dev", role: "user", created_date: now),
        ]

        workspaces = [
            Workspace(id: "ws1", name: "Bridgemind API", description: "Multi-agent backend service", primary_language: "typescript", status: "active", pane_count: 4, icon: "cube.box.fill", repo_url: "https://github.com/org/bridgemind-api", branch: "main", last_commit_sha: "abc123", created_date: now),
            Workspace(id: "ws2", name: "Data Pipeline", description: "ETL and analytics infrastructure", primary_language: "python", status: "active", pane_count: 4, icon: "cylinder.split.1x2.fill", repo_url: nil, branch: "develop", last_commit_sha: nil, created_date: now),
            Workspace(id: "ws3", name: "Mobile App", description: "iOS + Android cross-platform", primary_language: "swift", status: "archived", pane_count: 2, icon: "iphone", repo_url: nil, branch: "main", last_commit_sha: nil, created_date: now),
        ]

        harnesses = [
            HarnessConnector(id: "h1", name: "Primary Claude Agent", type: "claude_code", api_key: "sk-...", mcp_endpoint: nil, language_scope: ["javascript", "typescript", "python"], status: "connected", last_connected: now, description: "Main Claude Code instance", created_date: now),
            HarnessConnector(id: "h2", name: "Codex Backup", type: "codex", api_key: "sk-...", mcp_endpoint: nil, language_scope: ["javascript", "typescript"], status: "connected", last_connected: now, description: "Backup OpenAI Codex agent", created_date: now),
            HarnessConnector(id: "h3", name: "Cursor Editor", type: "cursor", api_key: nil, mcp_endpoint: nil, language_scope: ["typescript"], status: "disconnected", last_connected: nil, description: "Cursor AI editor integration", created_date: now),
        ]

        pipelines = [
            Pipeline(id: "p1", name: "auth-feature-pipeline", workspace_id: "ws1", description: "Build auth feature end-to-end", status: "active", trigger: "on_commit", node_count: 4, last_run: now, created_date: now),
            Pipeline(id: "p2", name: "refactor-swarm", workspace_id: "ws1", description: "Parallel refactor across modules", status: "draft", trigger: "manual", node_count: 0, last_run: nil, created_date: now),
        ]

        swarmRuns = [
            SwarmRun(id: "s1", name: "auth-refactor-swarm", workspace_id: "ws1", pipeline_id: "p1", status: "completed", task_description: "Refactor authentication middleware to use JWT", team_preset: "lead_explore_ship_review", agent_count: 4, started_at: now.addingTimeInterval(-3600), completed_at: now, created_date: now),
            SwarmRun(id: "s2", name: "api-docs-swarm", workspace_id: "ws1", pipeline_id: nil, status: "running", task_description: "Generate API documentation from code", team_preset: "parallel_coders", agent_count: 4, started_at: now.addingTimeInterval(-300), completed_at: nil, created_date: now),
        ]

        agentRuns = [
            "s1": [
                AgentRun(id: "ar1", workspace_id: "ws1", swarm_run_id: "s1", pipeline_node_id: nil, harness_type: "claude_code", language: "typescript", prompt: "Explore auth patterns", status: "completed", output: "Found 3 patterns...", tokens_used: 3420, duration_seconds: 12.5, role: "lead", created_date: now),
                AgentRun(id: "ar2", workspace_id: "ws1", swarm_run_id: "s1", pipeline_node_id: nil, harness_type: "codex", language: "typescript", prompt: "Explore auth patterns", status: "completed", output: "Scanning codebase...", tokens_used: 2100, duration_seconds: 8.3, role: "explore", created_date: now),
                AgentRun(id: "ar3", workspace_id: "ws1", swarm_run_id: "s1", pipeline_node_id: nil, harness_type: "cursor", language: "typescript", prompt: "Implement changes", status: "completed", output: "Applied edits...", tokens_used: 5100, duration_seconds: 22.1, role: "ship", created_date: now),
                AgentRun(id: "ar4", workspace_id: "ws1", swarm_run_id: "s1", pipeline_node_id: nil, harness_type: "windsurf", language: "typescript", prompt: "Review changes", status: "failed", output: "Error: timeout", tokens_used: 1800, duration_seconds: 5.0, role: "review", created_date: now),
            ]
        ]

        usageRecords = [
            UsageRecord(id: "ur1", harness_type: "claude_code", runs: 145, tokens: 450000, compute_seconds: 3600, date: now, plan: "pro", overage: false),
            UsageRecord(id: "ur2", harness_type: "codex", runs: 82, tokens: 210000, compute_seconds: 1800, date: now, plan: "pro", overage: false),
            UsageRecord(id: "ur3", harness_type: "cursor", runs: 34, tokens: 98000, compute_seconds: 900, date: now, plan: "pro", overage: false),
            UsageRecord(id: "ur4", harness_type: "windsurf", runs: 12, tokens: 42000, compute_seconds: 600, date: now, plan: "pro", overage: false),
        ]

        swarmTemplates = [
            SwarmTemplate(id: "t1", name: "Code Review Squad", description: "Multiple reviewers checking different aspects", category: "review", roles: ["review", "review", "review"], harness_assignments: ["claude_code", "cursor", "windsurf"], default_task_prompt: "Review the latest PR for quality, security, and performance", icon: "checkmark.shield.fill", is_builtin: true, agent_count: 3),
            SwarmTemplate(id: "t2", name: "Feature Builder Team", description: "Full lifecycle team with coordinated roles", category: "feature", roles: ["lead", "explore", "ship", "review"], harness_assignments: ["claude_code", "codex", "cursor", "windsurf"], default_task_prompt: "Build a new feature end-to-end", icon: "hammer.fill", is_builtin: true, agent_count: 4),
            SwarmTemplate(id: "t3", name: "Parallel Coders", description: "Multiple agents coding in parallel on independent tasks", category: "feature", roles: ["ship", "ship", "ship", "ship"], harness_assignments: ["claude_code", "codex", "cursor", "windsurf"], default_task_prompt: "Implement independent modules in parallel", icon: "person.3.fill", is_builtin: true, agent_count: 4),
        ]
    }

    // MARK: - Computed Helpers
    func workspaceName(_ id: String?) -> String {
        guard let id else { return "Unknown" }
        return workspaces.first { $0.id == id }?.name ?? "Unknown"
    }

    func runsForSwarm(_ id: String) -> [AgentRun] {
        agentRuns[id] ?? []
    }

    var connectedHarnessCount: Int {
        harnesses.filter { $0.status == "connected" }.count
    }

    var activeSwarmCount: Int {
        swarmRuns.filter { $0.status == "running" }.count
    }

    // MARK: - Terminal Actions
    func runAgent(paneId: String, harnessType: String, language: String, prompt: String) {
        guard !prompt.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        runningPanes.insert(paneId)
        paneOutputs[paneId] = [TerminalLine(type: .info, prefix: "▸", content: "Starting agent...")]

        let fullOutput = AgentSimulator.generateAgentOutput(harnessType: harnessType, language: language, prompt: prompt)

        for (i, line) in fullOutput.enumerated() {
            let delay = Double(i) * 0.4
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                guard let self else { return }
                self.paneOutputs[paneId]?.append(line)
                if i == fullOutput.count - 1 {
                    self.runningPanes.remove(paneId)
                }
            }
        }
    }

    func resetPane(_ paneId: String) {
        paneOutputs.removeValue(forKey: paneId)
        panePrompts.removeValue(forKey: paneId)
    }

    // MARK: - CRUD (Mock — replace with real API)
    func createWorkspace(name: String, description: String, language: String, branch: String, repoUrl: String) {
        let ws = Workspace(id: UUID().uuidString, name: name, description: description, primary_language: language, status: "active", pane_count: 4, icon: "cube.box.fill", repo_url: repoUrl.isEmpty ? nil : repoUrl, branch: branch, last_commit_sha: nil, created_date: Date())
        workspaces.insert(ws, at: 0)
    }

    func createPipeline(name: String, workspaceId: String, description: String, trigger: String) {
        let p = Pipeline(id: UUID().uuidString, name: name, workspace_id: workspaceId, description: description, status: "draft", trigger: trigger, node_count: 0, last_run: nil, created_date: Date())
        pipelines.insert(p, at: 0)
    }

    func dispatchSwarm(name: String, workspaceId: String, task: String, preset: TeamPreset) {
        let swarm = SwarmRun(id: UUID().uuidString, name: name, workspace_id: workspaceId, pipeline_id: nil, status: "running", task_description: task, team_preset: preset.rawValue, agent_count: preset.roles.count, started_at: Date(), completed_at: nil, created_date: Date())
        swarmRuns.insert(swarm, at: 0)

        let harnessKeys: [HarnessType] = [.claudeCode, .codex, .cursor, .windsurf]
        let roles = preset.roles.isEmpty ? [.lead, .explore, .ship, .review] : preset.roles
        let runs = roles.enumerated().map { (i, role) in
            AgentRun(id: UUID().uuidString, workspace_id: workspaceId, swarm_run_id: swarm.id, pipeline_node_id: nil, harness_type: harnessKeys[i % 4].rawValue, language: "typescript", prompt: task, status: "running", output: nil, tokens_used: 0, duration_seconds: 0, role: role.rawValue, created_date: Date())
        }
        agentRuns[swarm.id] = runs
    }

    func deleteSwarm(_ id: String) {
        swarmRuns.removeAll { $0.id == id }
        agentRuns.removeValue(forKey: id)
    }

    func createHarness(name: String, type: String, apiKey: String, mcpEndpoint: String, languages: [String], description: String) {
        let h = HarnessConnector(id: UUID().uuidString, name: name, type: type, api_key: apiKey, mcp_endpoint: mcpEndpoint.isEmpty ? nil : mcpEndpoint, language_scope: languages, status: "connected", last_connected: Date(), description: description, created_date: Date())
        harnesses.insert(h, at: 0)
    }

    func deleteHarness(_ id: String) {
        harnesses.removeAll { $0.id == id }
    }

    func inviteMember(email: String, role: String) {
        let member = TeamMember(id: UUID().uuidString, full_name: email.components(separatedBy: "@").first ?? email, email: email, role: role, created_date: Date())
        teamMembers.append(member)
    }
}