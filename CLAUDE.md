# CLAUDE.md — PolyForge iOS Development Guide

> This file provides context for Claude Code (or any AI coding assistant) working on the PolyForge iOS app.

## Project Context

PolyForge iOS is a native SwiftUI app that replicates the PolyForge web app (React + Tailwind). It's a SaaS platform for managing fleets of AI coding agents (Claude Code, Codex, Cursor, Windsurf) with terminal-grid dashboards, DAG pipelines, and swarm orchestration.

**Tech Stack:** SwiftUI, iOS 16+, Swift 5.9+, Swift Charts, SF Symbols

## Architecture

- **MVVM pattern**: `AppViewModel` (ObservableObject) holds all state; views observe via `@EnvironmentObject`
- **Design system**: All colors, fonts, and component styles live in `DesignSystem/` — never hardcode values in views
- **Mock data**: `AppViewModel.loadMockData()` provides sample data — replace with real API calls without changing the view layer

## Design Rules

1. **Dark mode only** — never add light mode. Use `.preferredColorScheme(.dark)` on root.
2. **Token-based colors** — always use `Color.pfPrimary`, `Color.pfCard`, `Color.pfBorder`, etc. Never use `.black`, `.white`, or raw RGB in views.
3. **Font tokens** — use `.pfHeading`, `.pfBody`, `.pfMono`, etc. Never use `.system(size:)` for body text (only for SF Symbol icons).
4. **Cards** — use `.pfCard()` modifier or `PFSectionCard` wrapper. 8px corner radius, 1px `pfBorder` stroke.
5. **Harness colors** — always look up from `HarnessType.from(string).config`. Never hardcode harness colors.
6. **Status colors** — always look up from `PolyStatus.from(string).config`.
7. **Terminal aesthetic** — monospace fonts for terminal output, code, badges. Sharp 6px corners. Harness-colored borders with alpha.
8. **SF Symbols** — use instead of custom icons. Map lucide-react icons to closest SF Symbol equivalent.

## Color Token Reference

| Token | Hex | Usage |
|-------|-----|-------|
| `.pfBackground` | `#0D0F14` | App background |
| `.pfTerminalBg` | `#080A0F` | Terminal panes |
| `.pfCard` | `#12141F` | Card surfaces |
| `.pfPrimary` | `#7C3AED` | Primary actions (violet) |
| `.pfAccent` | `#06B6D4` | Accents (cyan) |
| `.pfMutedForeground` | `#6B7280` | Secondary text |
| `.pfBorder` | `#1A1D26` | All borders |
| `.pfError` | `#ED4747` | Errors |
| `.pfCompleted` | `#10B981` | Success/completed |

## Harness Brand Colors

| Harness | Color | Token |
|---------|-------|-------|
| Claude Code | Violet `#7C3AED` | `.pfClaudeCode` |
| OpenAI Codex | Cyan `#06B6D4` | `.pfCodex` |
| Cursor | Amber `#F59E0B` | `.pfCursor` |
| Windsurf | Emerald `#10B981` | `.pfWindsurf` |
| MCP Generic | Purple `#8B5CF6` | `.pfMCPGeneric` |

## Icon Mapping (lucide → SF Symbols)

| Web (lucide-react) | iOS (SF Symbol) |
|--------------------|-----------------|
| LayoutDashboard | square.grid.2x2.fill |
| Boxes | cube.box.fill |
| Workflow | flowchart.fill |
| Bug | ant.fill |
| Plug | plug.fill |
| BarChart3 | chart.bar.fill |
| Activity | waveform |
| Users | person.3.fill |
| Settings | gearshape.fill |
| Plus | plus |
| Search | magnifyingglass |
| Trash2 | trash |
| Zap | bolt.fill |
| Clock | clock |
| CheckCircle2 | checkmark.circle.fill |
| AlertTriangle | exclamationmark.triangle.fill |
| Key | key.fill |
| LogOut | rectangle.portrait.and.arrow.right |

## Reusable Components

- `StatusBadge(status:size:)` — status pill with pulsing dot for running
- `HarnessBadge(type:size:showDot:)` — harness type pill with brand color
- `StatCard(label:value:icon:iconColor:iconBg:)` — dashboard stat card
- `PFSectionCard(title:headerTrailing:content:)` — card with header row
- `PFButton(title:icon:style:isFullWidth:action:)` — styled button (primary/outline/destructive)
- `PFTextField(label:text:placeholder:isSecure:leadingIcon:)` — labeled input field
- `TerminalPaneView(pane:output:promptValue:isRunning:onRun:)` — terminal pane
- `EmptyStateView(icon:message:actionLabel:action:)` — empty state placeholder

## TODO: Real API Integration

The app currently uses mock data. To connect to the PolyForge Base44 backend:

1. **Create an API client** (`Utils/APIClient.swift`):
   - Base URL: your Base44 app's API endpoint
   - Auth: Bearer token from user login
   - Methods: `list()`, `get(id:)`, `create(data:)`, `update(id:data:)`, `delete(id:)`

2. **Replace mock methods in `AppViewModel`**:
   ```swift
   func loadWorkspaces() async {
       isLoading = true
       workspaces = await apiClient.listWorkspaces()
       isLoading = false
   }
   ```

3. **Add loading/empty states** — views already support `isLoading` flag

4. **Add error handling** — show alerts on API failures

## File Conventions

- One view/struct per file
- Files grouped by purpose (Views/, Components/, DesignSystem/, etc.)
- All SwiftUI views use `.pf` prefixed tokens
- Keep views under 200 lines — extract subviews if larger
- Use `@EnvironmentObject var vm: AppViewModel` in all views that need data

## Testing Checklist

When adding or modifying views, verify:
- [ ] Uses token colors (no hardcoded RGB/hex)
- [ ] Uses font tokens (no `.system(size:)` for body text)
- [ ] Has loading state
- [ ] Has empty state
- [ ] Works on iPhone SE (small screen) and iPhone 15 Pro Max (large screen)
- [ ] Dark mode only — no light mode artifacts
- [ ] Harness/status colors come from config, not hardcoded