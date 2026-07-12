import SwiftUI

// MARK: - Harness Type Configuration
// Mirrors src/lib/harnessData.js — each AI harness has a dedicated color identity.

struct HarnessConfig: Identifiable, Hashable {
    let id: String
    let label: String
    let color: Color
    let description: String

    /// Background tint for badges/icons (10% opacity)
    var bgOpacity: Double { 0.1 }
}

enum HarnessType: String, CaseIterable, Identifiable {
    case claudeCode = "claude_code"
    case codex
    case cursor
    case windsurf
    case mcpGeneric = "mcp_generic"

    var id: String { rawValue }

    var config: HarnessConfig {
        switch self {
        case .claudeCode:
            return HarnessConfig(id: rawValue, label: "Claude Code", color: .pfClaudeCode, description: "Anthropic's agentic coding CLI")
        case .codex:
            return HarnessConfig(id: rawValue, label: "OpenAI Codex", color: .pfCodex, description: "OpenAI's code generation agent")
        case .cursor:
            return HarnessConfig(id: rawValue, label: "Cursor", color: .pfCursor, description: "AI-first code editor")
        case .windsurf:
            return HarnessConfig(id: rawValue, label: "Windsurf", color: .pfWindsurf, description: "Codeium's agentic IDE")
        case .mcpGeneric:
            return HarnessConfig(id: rawValue, label: "MCP Generic", color: .pfMCPGeneric, description: "Any MCP-compatible tool")
        }
    }

    /// Parse from string (for API data)
    static func from(_ raw: String?) -> HarnessType {
        HarnessType(rawValue: raw ?? "") ?? .claudeCode
    }
}

// MARK: - Status Configuration
struct StatusConfig: Hashable {
    let label: String
    let color: Color
    let bgColor: Color
    let dotColor: Color
    let pulses: Bool
}

enum PolyStatus: String, CaseIterable {
    case idle, pending, queued, running, completed, error, failed
    case connected, disconnected, draft, active, archived

    var config: StatusConfig {
        switch self {
        case .idle:
            return StatusConfig(label: "Idle", color: .pfIdle, bgColor: .pfIdle, dotColor: .pfIdle, pulses: false)
        case .pending:
            return StatusConfig(label: "Pending", color: .pfDraft, bgColor: .pfIdle, dotColor: .pfDraft, pulses: false)
        case .queued:
            return StatusConfig(label: "Queued", color: .pfQueued, bgColor: .pfQueued, dotColor: .pfQueued, pulses: false)
        case .running:
            return StatusConfig(label: "Running", color: .pfRunning, bgColor: .pfRunning, dotColor: .pfRunning, pulses: true)
        case .completed:
            return StatusConfig(label: "Completed", color: .pfCompleted, bgColor: .pfCompleted, dotColor: .pfCompleted, pulses: false)
        case .error, .failed:
            return StatusConfig(label: self == .error ? "Error" : "Failed", color: .pfError, bgColor: .pfError, dotColor: .pfError, pulses: false)
        case .connected:
            return StatusConfig(label: "Connected", color: .pfCompleted, bgColor: .pfCompleted, dotColor: .pfCompleted, pulses: false)
        case .disconnected:
            return StatusConfig(label: "Disconnected", color: .pfIdle, bgColor: .pfIdle, dotColor: .pfIdle, pulses: false)
        case .draft:
            return StatusConfig(label: "Draft", color: .pfDraft, bgColor: .pfIdle, dotColor: .pfDraft, pulses: false)
        case .active:
            return StatusConfig(label: "Active", color: .pfCompleted, bgColor: .pfCompleted, dotColor: .pfCompleted, pulses: false)
        case .archived:
            return StatusConfig(label: "Archived", color: .pfIdle, bgColor: .pfIdle, dotColor: .pfIdle, pulses: false)
        }
    }

    static func from(_ raw: String?) -> PolyStatus {
        PolyStatus(rawValue: raw ?? "idle") ?? .idle
    }
}

// MARK: - Agent Role Configuration
enum AgentRole: String, CaseIterable, Identifiable {
    case lead, explore, ship, review, custom

    var id: String { rawValue }
    var label: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .lead: return .pfRoleLead
        case .explore: return .pfRoleExplore
        case .ship: return .pfRoleShip
        case .review: return .pfRoleReview
        case .custom: return .pfIdle
        }
    }

    var description: String {
        switch self {
        case .lead: return "Coordinating team and assigning tasks"
        case .explore: return "Scanning codebase for relevant patterns"
        case .ship: return "Implementing changes across files"
        case .review: return "Reviewing diffs for quality and security"
        case .custom: return "Processing task"
        }
    }
}

// MARK: - Team Presets
enum TeamPreset: String, CaseIterable, Identifiable {
    case leadExploreShipReview = "lead_explore_ship_review"
    case parallelCoders = "parallel_coders"
    case reviewSquad = "review_squad"
    case custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .leadExploreShipReview: return "Lead → Explore → Ship → Review"
        case .parallelCoders: return "Parallel Coders"
        case .reviewSquad: return "Review Squad"
        case .custom: return "Custom DAG"
        }
    }

    var description: String {
        switch self {
        case .leadExploreShipReview: return "Full lifecycle team with coordinated roles"
        case .parallelCoders: return "Multiple agents coding in parallel on independent tasks"
        case .reviewSquad: return "Multiple reviewers checking different aspects"
        case .custom: return "Define your own workflow"
        }
    }

    var roles: [AgentRole] {
        switch self {
        case .leadExploreShipReview: return [.lead, .explore, .ship, .review]
        case .parallelCoders: return [.ship, .ship, .ship, .ship]
        case .reviewSquad: return [.review, .review, .review]
        case .custom: return []
        }
    }

    static func from(_ raw: String?) -> TeamPreset {
        TeamPreset(rawValue: raw ?? "") ?? .custom
    }
}

// MARK: - Programming Languages
struct LanguageOption: Identifiable, Hashable {
    let id: String
    let label: String
    let icon: String

    static let all: [LanguageOption] = [
        LanguageOption(id: "javascript", label: "JavaScript", icon: "JS"),
        LanguageOption(id: "typescript", label: "TypeScript", icon: "TS"),
        LanguageOption(id: "python", label: "Python", icon: "PY"),
        LanguageOption(id: "rust", label: "Rust", icon: "RS"),
        LanguageOption(id: "go", label: "Go", icon: "GO"),
        LanguageOption(id: "java", label: "Java", icon: "JV"),
        LanguageOption(id: "csharp", label: "C#", icon: "C#"),
        LanguageOption(id: "ruby", label: "Ruby", icon: "RB"),
        LanguageOption(id: "php", label: "PHP", icon: "PHP"),
        LanguageOption(id: "swift", label: "Swift", icon: "SW"),
        LanguageOption(id: "kotlin", label: "Kotlin", icon: "KT"),
        LanguageOption(id: "polyglot", label: "Polyglot", icon: "★"),
    ]

    static func find(_ value: String?) -> LanguageOption? {
        all.first { $0.id == value }
    }
}

// MARK: - Subscription Plans
struct PlanConfig: Identifiable, Hashable {
    let id: String
    let label: String
    let price: Int
    let runsLimit: Int
    let tokensLimit: Int
    let color: Color
    let features: [String]
}

enum SubscriptionPlan: String, CaseIterable, Identifiable {
    case starter, pro, ultra

    var id: String { rawValue }

    var config: PlanConfig {
        switch self {
        case .starter:
            return PlanConfig(
                id: rawValue, label: "Starter", price: 20, runsLimit: 500,
                tokensLimit: 500_000, color: .pfIdle,
                features: ["1 workspace", "2 harnesses", "4 parallel panes", "Basic pipelines"]
            )
        case .pro:
            return PlanConfig(
                id: rawValue, label: "Pro", price: 49, runsLimit: 5_000,
                tokensLimit: 5_000_000, color: .pfClaudeCode,
                features: ["10 workspaces", "All harnesses", "16 parallel panes", "DAG pipelines", "Swarm orchestration"]
            )
        case .ultra:
            return PlanConfig(
                id: rawValue, label: "Ultra", price: 99, runsLimit: 50_000,
                tokensLimit: 50_000_000, color: .pfCodex,
                features: ["Unlimited workspaces", "All harnesses + MCP", "Unlimited panes", "Advanced DAGs", "Swarm + auto-fix", "Priority compute"]
            )
        }
    }

    static func from(_ raw: String?) -> SubscriptionPlan {
        SubscriptionPlan(rawValue: raw ?? "") ?? .pro
    }
}

// MARK: - Pipeline Trigger
enum PipelineTrigger: String, CaseIterable, Identifiable {
    case manual, onCommit = "on_commit", onSchedule = "on_schedule"

    var id: String { rawValue }
    var label: String {
        switch self {
        case .manual: return "Manual"
        case .onCommit: return "On Commit"
        case .onSchedule: return "On Schedule"
        }
    }
}

// MARK: - Swarm Template Category
enum TemplateCategory: String, CaseIterable, Identifiable {
    case review, feature, refactor, testing, devops, custom

    var id: String { rawValue }
    var label: String { rawValue.capitalized }
}