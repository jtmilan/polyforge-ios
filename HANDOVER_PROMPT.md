# Claude Code Handover Prompt — PolyForge iOS

> Copy everything below this line into Claude Code when you open the `polyforge-ios` repository.

---

## Context

You're working on **PolyForge iOS** — a native SwiftUI app located at https://github.com/jtmilan/polyforge-ios

This is the iOS companion to a web app (React + Tailwind + Base44 BaaS) called PolyForge, which is a SaaS platform for managing fleets of AI coding agents (Claude Code, OpenAI Codex, Cursor, Windsurf, MCP-compatible tools). The web app uses a terminal-grid dashboard paradigm with DAG-based workflow pipelines and swarm orchestration.

The iOS app replicates the full web UI in native SwiftUI with a dark-mode-only aesthetic.

## Getting Started

1. **Clone the repo:**
   ```bash
   git clone https://github.com/jtmilan/polyforge-ios.git
   cd polyforge-ios
   ```

2. **Create an Xcode project from these files:**
   - Open Xcode → File → New → Project
   - Choose iOS → App
   - Product Name: `PolyForge`
   - Interface: SwiftUI
   - Language: Swift
   - Minimum Deployments: iOS 16.0 (required for Swift Charts)
   - Create the project inside the `PolyForge/` folder (or drag the existing `.swift` files into the project navigator)
   - Delete the auto-generated `ContentView.swift` and `PolyForgeApp.swift` (use the ones in the repo)
   - Drag all `.swift` files from the repo into the Xcode project navigator (check "Copy items if needed")

3. **Build and run** on an iOS 16+ simulator.

## Current State

### What's Done ✅
- **Full design system** — all color tokens, typography, harness brand colors, status configs
- **All 10 screens** — Dashboard, Workspaces, WorkspaceDetail (terminal grid), Pipelines, Swarms, Harnesses, Analytics, Usage, Team, Settings
- **Reusable components** — StatusBadge, HarnessBadge, StatCard, PFSectionCard, PFButton, PFTextField, TerminalPaneView, EmptyStateView
- **Terminal pane** with simulated streaming agent output and blinking cursor
- **Swift Charts** integration for analytics (success rates, durations)
- **Mock data** in `AppViewModel` — fully functional UI with sample workspaces, swarms, harnesses, usage records, team members, and swarm templates
- **Bottom tab navigation** (5 tabs: Home, Workspaces, Swarms, Analytics, Settings)
- **Create sheets** for Workspaces, Pipelines, Swarms, Harnesses, and Team invites

### What's Not Done ⬜
- Real API integration with the Base44 backend (currently mock data)
- Push notifications
- Real harness execution (currently simulated terminal output)
- Pipeline DAG editor (web has a drag-and-drop canvas; iOS just has the pipeline list)
- User authentication / login flow
- Data persistence
- iPad layout optimization

## Design System Reference

Read `CLAUDE.md` in the repo root for the complete design system reference including:
- All color tokens and their hex values
- Typography font tokens
- Harness brand color mapping
- Status color mapping
- Icon mapping (lucide → SF Symbols)
- Reusable component API reference

## Key Design Rules

1. **Dark mode only** — never add light mode. Use `.preferredColorScheme(.dark)`.
2. **Token-based colors** — always use `Color.pfPrimary`, `Color.pfCard`, `Color.pfBorder`, etc. Never hardcode RGB/hex in views.
3. **Font tokens** — use `.pfHeading`, `.pfBody`, `.pfMono`, etc. Only use `.system(size:)` for SF Symbol icons.
4. **Cards** — use `.pfCard()` modifier or `PFSectionCard` wrapper. 8px corner radius, 1px `pfBorder` stroke.
5. **Harness colors** — always look up from `HarnessType.from(string).config`. Never hardcode.
6. **Status colors** — always look up from `PolyStatus.from(string).config`.
7. **Terminal aesthetic** — monospace fonts for terminal output, code, badges. Sharp 6px corners. Harness-colored borders with alpha.
8. **SF Symbols** — use instead of custom icons.

## Architecture

- **MVVM pattern**: `AppViewModel` (ObservableObject) holds all state; views observe via `@EnvironmentObject`
- **Mock data**: `AppViewModel.loadMockData()` — replace with real API calls without changing the view layer
- **File structure**: `App/`, `DesignSystem/`, `Models/`, `Components/`, `Utils/`, `Views/`

## How to Connect Real API

The app currently uses mock data in `AppViewModel`. To connect to the PolyForge Base44 backend:

1. **Create an API client** (`Utils/APIClient.swift`):
   ```swift
   class APIClient {
       let baseURL = "https://your-base44-app.base44.dev"
       let token: String // Bearer token from auth

       func list<T: Decodable>(_ endpoint: String) async throws -> [T]
       func get<T: Decodable>(_ endpoint: String, id: String) async throws -> T
       func create<T: Decodable>(_ endpoint: String, body: [String: Any]) async throws -> T
       func update<T: Decodable>(_ endpoint: String, id: String, body: [String: Any]) async throws -> T
       func delete(_ endpoint: String, id: String) async throws
   }
   ```

2. **Replace mock methods in `AppViewModel`**:
   ```swift
   func loadWorkspaces() async {
       isLoading = true
       do {
           workspaces = try await apiClient.list("Workspace")
       } catch { /* handle error */ }
       isLoading = false
   }
   ```

3. **Add authentication** — integrate with your auth provider, store the token, pass to `APIClient`

4. **The view layer doesn't change** — only the data source in `AppViewModel`

## Entity Endpoints (Base44)

The web app uses these entities (accessible via Base44 SDK):
- `Workspace` — project environments
- `HarnessConnector` — AI agent connections (Claude Code, Codex, Cursor, Windsurf, MCP)
- `AgentPane` — terminal panes in workspaces
- `Pipeline` — DAG workflows
- `PipelineNode` / `PipelineEdge` — DAG graph structure
- `SwarmRun` — multi-agent execution
- `AgentRun` — individual agent execution
- `UsageRecord` — billing/usage tracking
- `SwarmTemplate` — reusable agent configs

## Tasks to Complete

Here's what you should work on, in priority order:

### 1. Real API Integration
- Create `APIClient.swift` with generic CRUD methods
- Replace all mock data loading in `AppViewModel` with async API calls
- Add proper error handling with user-facing alerts
- Add pull-to-refresh on list views

### 2. Authentication
- Create a login screen (email + password, or OAuth)
- Store auth token securely (Keychain)
- Gate the app behind authentication
- Add logout functionality (wire up the Settings sign-out button)

### 3. Pipeline DAG Editor
- The web app has a visual DAG editor (`PipelineEditor.jsx`) with drag-and-drop nodes and SVG edges
- iOS version should use a `Canvas` or `ZStack` with `DragGesture` for node positioning
- Draw edges between nodes using `Path` shapes
- Include a node properties panel (slide-over sheet on iOS)

### 4. Real Terminal Output
- Replace `AgentSimulator` with real harness API calls
- Stream output from the backend (WebSocket or polling)
- Support sending prompts to actual AI agents

### 5. Polish
- Add loading states (skeleton views) for all data-driven screens
- Add pull-to-refresh on all list views
- Add haptic feedback on key actions
- Optimize for iPad (split view layout)
- Add deep linking

## File Structure

```
polyforge-ios/
├── README.md                      # Project overview
├── CLAUDE.md                      # This file (design system reference)
├── .gitignore
└── PolyForge/
    ├── App/
    │   ├── PolyForgeApp.swift     # @main entry, TabView navigation
    │   └── AppViewModel.swift      # ObservableObject — all state + mock data
    ├── DesignSystem/
    │   ├── ColorTokens.swift      # Color extensions (all tokens)
    │   ├── Typography.swift        # Font tokens, gradients, glow
    │   └── HarnessTypes.swift      # Harness configs, statuses, enums
    ├── Models/
    │   └── Models.swift           # Data models matching Base44 entities
    ├── Components/
    │   ├── Badges.swift            # StatusBadge + HarnessBadge
    │   ├── SharedComponents.swift  # StatCard, PFSectionCard, PFButton, PFTextField
    │   └── TerminalPaneView.swift  # Terminal pane with agent output
    ├── Utils/
    │   └── AgentSimulator.swift    # Simulated agent terminal output
    └── Views/
        ├── DashboardView.swift
        ├── WorkspacesView.swift
        ├── WorkspaceDetailView.swift
        ├── PipelinesView.swift
        ├── SwarmsView.swift
        ├── HarnessesView.swift
        ├── AnalyticsView.swift
        ├── UsageView.swift
        ├── TeamView.swift
        └── SettingsView.swift
```

## Questions?

The web app source code (React + Tailwind) is the source of truth for all UI/UX decisions. If you're unsure how a screen should look or behave, refer to the corresponding `.jsx` file in the web app. The iOS views are commented with `// Mirrors src/pages/ExampleView.jsx` to make cross-referencing easy.