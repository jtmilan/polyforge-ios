import SwiftUI

// MARK: - PolyForgeApp
// Entry point. Sets up the environment object and preferred color scheme.
@main
struct PolyForgeApp: App {
    @StateObject private var vm = AppViewModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(vm)
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - MainTabView
// Bottom tab navigation — iOS equivalent of the web sidebar.
// Groups 10 routes into 5 tabs for mobile ergonomics.
struct MainTabView: View {
    @EnvironmentObject var vm: AppViewModel

    var body: some View {
        TabView {
            // Tab 1: Home (Dashboard + Workspaces + Pipelines)
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Home", systemImage: "square.grid.2x2.fill")
            }

            // Tab 2: Workspaces
            NavigationStack {
                WorkspacesView()
            }
            .tabItem {
                Label("Workspaces", systemImage: "cube.box.fill")
            }

            // Tab 3: Swarms
            NavigationStack {
                SwarmsView()
            }
            .tabItem {
                Label("Swarms", systemImage: "ant.fill")
            }

            // Tab 4: Analytics + Usage
            NavigationStack {
                AnalyticsView()
            }
            .tabItem {
                Label("Analytics", systemImage: "chart.bar.fill")
            }

            // Tab 5: Settings + Team + Harnesses
            NavigationStack {
                SettingsView()
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .tint(.pfPrimary)
    }
}