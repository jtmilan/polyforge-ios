import Foundation

// MARK: - Data Models
// These mirror the Base44 entity schemas. In production, replace the mock
// data source in AppViewModel with real API calls to your Base44 backend.

// MARK: User
struct TeamMember: Identifiable, Hashable {
    let id: String
    let full_name: String
    let email: String
    let role: String  // "admin" or "user"
    let created_date: Date
}

// MARK: Workspace
struct Workspace: Identifiable, Hashable {
    let id: String
    let name: String
    var description: String
    var primary_language: String
    var status: String
    var pane_count: Int
    var icon: String
    var repo_url: String?
    var branch: String
    var last_commit_sha: String?
    let created_date: Date
}

// MARK: Harness Connector
struct HarnessConnector: Identifiable, Hashable {
    let id: String
    let name: String
    var type: String  // HarnessType raw value
    var api_key: String?
    var mcp_endpoint: String?
    var language_scope: [String]
    var status: String  // connected/disconnected/error
    var last_connected: Date?
    var description: String?
    let created_date: Date
}

// MARK: Agent Pane (Terminal)
struct AgentPane: Identifiable, Hashable {
    let id: String
    var workspace_id: String
    var name: String
    var harness_type: String
    var language: String
    var branch: String
    var status: String
    var prompt: String
    var position: Int
    let created_date: Date
}

// MARK: Pipeline
struct Pipeline: Identifiable, Hashable {
    let id: String
    let name: String
    var workspace_id: String
    var description: String
    var status: String
    var trigger: String
    var node_count: Int
    var last_run: Date?
    let created_date: Date
}

// MARK: Pipeline Node
struct PipelineNode: Identifiable, Hashable {
    let id: String
    var pipeline_id: String
    var name: String
    var harness_type: String
    var language: String
    var prompt: String
    var role: String
    var position_x: CGFloat
    var position_y: CGFloat
    var status: String
}

// MARK: Pipeline Edge
struct PipelineEdge: Identifiable, Hashable {
    let id: String
    var pipeline_id: String
    var source_node_id: String
    var target_node_id: String
    var condition: String?
    var label: String?
}

// MARK: Swarm Run
struct SwarmRun: Identifiable, Hashable {
    let id: String
    let name: String
    var workspace_id: String
    var pipeline_id: String?
    var status: String
    var task_description: String
    var team_preset: String
    var agent_count: Int
    var started_at: Date?
    var completed_at: Date?
    let created_date: Date
}

// MARK: Agent Run
struct AgentRun: Identifiable, Hashable {
    let id: String
    var workspace_id: String
    var swarm_run_id: String?
    var pipeline_node_id: String?
    var harness_type: String
    var language: String
    var prompt: String
    var status: String
    var output: String?
    var tokens_used: Int
    var duration_seconds: Double
    var role: String
    let created_date: Date
}

// MARK: Usage Record
struct UsageRecord: Identifiable, Hashable {
    let id: String
    var harness_type: String
    var runs: Int
    var tokens: Int
    var compute_seconds: Double
    var date: Date
    var plan: String
    var overage: Bool
}

// MARK: Swarm Template
struct SwarmTemplate: Identifiable, Hashable {
    let id: String
    let name: String
    var description: String
    var category: String
    var roles: [String]
    var harness_assignments: [String]
    var default_task_prompt: String
    var icon: String
    var is_builtin: Bool
    var agent_count: Int
}

// MARK: - Terminal Output Line
struct TerminalLine: Identifiable, Hashable {
    let id = UUID()
    let type: LineType
    var prefix: String?
    let content: String

    enum LineType {
        case info, success, error, text
    }

    var color: Color {
        switch type {
        case .info: return .pfAccent
        case .success: return .pfCompleted
        case .error: return .pfError
        case .text: return Color(red: 0.804, green: 0.804, blue: 0.827) // zinc-300
        }
    }
}

import SwiftUI