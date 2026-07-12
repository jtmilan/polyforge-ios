# PolyForge iOS

A native SwiftUI iOS app for **PolyForge** — a SaaS polyglot multi-harness agent development environment for managing and orchestrating fleets of AI coding agents (Claude Code, Codex, Cursor, Windsurf, MCP).

## Overview

This is the iOS companion to the PolyForge web app. It replicates the full dark-mode terminal-grid UI aesthetic using native SwiftUI components, Swift Charts, and SF Symbols.

## Requirements

- **iOS 16.0+** (Swift Charts require iOS 16)
- **Xcode 15+**
- **Swift 5.9+**

## Project Structure

```
PolyForge/
├── App/
│   ├── PolyForgeApp.swift        # @main entry point, TabView navigation
│   └── AppViewModel.swift         # ObservableObject — central state + mock data
├── DesignSystem/
│   ├── ColorTokens.swift         # All color tokens (Color extensions)
│   ├── Typography.swift           # Font helpers, gradients, glow modifier
│   └── HarnessTypes.swift        # Harness configs, status configs, enums
├── Models/
│   └── Models.swift               # Data models (Workspace, SwarmRun, AgentRun, etc.)
├── Components/
│   ├── Badges.swift              # StatusBadge + HarnessBadge
│   ├── SharedComponents.swift    # StatCard, PFSectionCard, PFButton, PFTextField
│   └── TerminalPaneView.swift    # Terminal pane component (agent interaction)
├── Utils/
│   └── AgentSimulator.swift      # Simulated agent terminal output
└── Views/
    ├── DashboardView.swift        # Fleet overview, stats, recent activity
    ├── WorkspacesView.swift       # Workspace grid + create sheet
    ├── WorkspaceDetailView.swift  # Terminal grid with multiple panes
    ├── PipelinesView.swift        # Pipeline cards + create sheet
    ├── SwarmsView.swift           # Swarm runs + template library + dispatch
    ├── HarnessesView.swift        # Harness connectors + connect sheet
    ├── AnalyticsView.swift        # Success rate + duration charts
    ├── UsageView.swift            # Usage metrics + plan comparison
    ├── TeamView.swift             # Team members + invite sheet
    └── SettingsView.swift         # Profile, API, GitHub, platform, sign out
```

## Design System

PolyForge uses a **dark-mode-only** design with:

- **Primary:** Violet `#7C3AED` — actions, active states
- **Accent:** Cyan `#06B6D4` — live indicators, accents
- **Background:** Near-black `#0D0F14` with dotted grid texture
- **Cards:** `#12141F` with 1px `#1A1D26` borders, 8px corner radius
- **Mono font:** Terminal output, code, badges
- **Harness brand colors:** Each AI harness has a dedicated color identity (violet/cyan/amber/emerald/purple)

## Navigation

iOS uses a bottom `TabView` with 5 tabs:
1. **Home** — Dashboard
2. **Workspaces** — Workspace grid → terminal detail
3. **Swarms** — Swarm runs + template library
4. **Analytics** — Charts and metrics
5. **Settings** — Account + integrations

## Current State

- ✅ Full UI with all 10 screens
- ✅ Design system (colors, typography, components)
- ✅ Mock data in `AppViewModel`
- ✅ Terminal pane with simulated agent output
- ✅ Swift Charts for analytics
- ⬜ Real API integration with Base44 backend
- ⬜ Push notifications
- ⬜ Real harness execution

## Getting Started

1. Open `PolyForge.xcodeproj` in Xcode (create project from these files)
2. Build and run on iOS 16+ simulator
3. All data is mock — see `AppViewModel.loadMockData()`

## Replacing Mock Data with Real API

The `AppViewModel` currently serves mock data. To connect to a real backend:

1. Replace the mock data methods in `AppViewModel` with real API calls
2. The view layer doesn't change — only the data source
3. See `CLAUDE.md` for detailed instructions