import SwiftUI
import Charts

// MARK: - AnalyticsView
// Mirrors src/pages/Analytics.jsx — swarm execution and success rate metrics.
// Uses Swift Charts (iOS 16+) instead of Recharts.
struct AnalyticsView: View {
    @EnvironmentObject var vm: AppViewModel

    private var completedSwarms: [SwarmRun] {
        vm.swarmRuns.filter { $0.status == "completed" || $0.status == "failed" }
    }
    private var successfulSwarms: [SwarmRun] {
        vm.swarmRuns.filter { $0.status == "completed" }
    }
    private var successRate: Double {
        completedSwarms.isEmpty ? 0 : Double(successfulSwarms.count) / Double(completedSwarms.count) * 100
    }
    private var allRuns: [AgentRun] {
        vm.agentRuns.values.flatMap { $0 }
    }
    private var runSuccessRate: Double {
        allRuns.isEmpty ? 0 : Double(allRuns.filter { $0.status == "completed" }.count) / Double(allRuns.count) * 100
    }

    private func fmtDuration(_ sec: Double) -> String {
        if sec < 60 { return String(format: "%.1fs", sec) }
        if sec < 3600 { return "\(Int(sec / 60))m \(Int(sec.truncatingRemainder(dividingBy: 60)))s" }
        return "\(Int(sec / 3600))h \(Int((sec.truncatingRemainder(dividingBy: 3600)) / 60))m"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Execution time and success rate metrics across agent swarms")
                    .font(.pfBodySm).foregroundColor(.pfMutedForeground)

                statsGrid

                successRateChart
                durationChart
                harnessPerformanceChart

                presetTable
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Swarm Analytics")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(label: "Swarm Success", value: String(format: "%.0f%%", successRate), icon: "target", iconColor: successRate >= 75 ? .pfCompleted : .pfCursor, iconBg: (successRate >= 75 ? Color.pfCompleted : Color.pfCursor).opacity(0.1))
            StatCard(label: "Agent Success", value: String(format: "%.0f%%", runSuccessRate), icon: "checkmark.circle.fill", iconColor: runSuccessRate >= 75 ? .pfCompleted : .pfCursor, iconBg: (runSuccessRate >= 75 ? Color.pfCompleted : Color.pfCursor).opacity(0.1))
        }
    }

    private var successRateChart: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Success Rate by Preset") {
            VStack(spacing: 12) {
                ForEach(TeamPreset.allCases) { preset in
                    let swarms = vm.swarmRuns.filter { TeamPreset.from($0.team_preset) == preset }
                    let rate = swarms.isEmpty ? 0 : Double(swarms.filter { $0.status == "completed" }.count) / Double(swarms.count) * 100
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(preset.label).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                            Text("\(swarms.count) runs").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                        }
                        Spacer()
                        Text(String(format: "%.0f%%", rate))
                            .font(.pfHeadingSm)
                            .foregroundColor(rate >= 75 ? .pfCompleted : rate >= 50 ? .pfCursor : .pfError)
                    }
                    .padding(12)
                    if preset != TeamPreset.allCases.last { Divider().background(Color.pfBorder) }
                }
            }
        }
    }

    private var durationChart: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Agent Run Durations") {
            if allRuns.isEmpty {
                EmptyStateView(icon: "clock", message: "No duration data yet")
            } else {
                VStack(spacing: 8) {
                    ForEach(allRuns.prefix(10)) { run in
                        HStack {
                            HarnessBadge(type: HarnessType.from(run.harness_type), size: .xs)
                            Spacer()
                            Text(fmtDuration(run.duration_seconds))
                                .font(.pfMono)
                                .foregroundColor(.pfClaudeCode)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(16)
            }
        }
    }

    private var harnessPerformanceChart: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Performance by Harness") {
            if #available(iOS 16, *) {
                VStack {
                    Chart(HarnessType.allCases) { type in
                        let runs = allRuns.filter { $0.harness_type == type.rawValue }
                        let rate = runs.isEmpty ? 0 : Double(runs.filter { $0.status == "completed" }.count) / Double(runs.count) * 100
                        BarMark(
                            x: .value("Harness", type.config.label),
                            y: .value("Success %", rate)
                        )
                        .foregroundStyle(type.config.color)
                        .cornerRadius(4)
                    }
                    .frame(height: 200)
                    .chartYScale(domain: 0...100)
                    .chartYAxis {
                        AxisMarks(values: [0, 25, 50, 75, 100])
                    }
                }
                .padding(16)
            } else {
                Text("Charts require iOS 16+").font(.pfBodySm).foregroundColor(.pfMutedForeground).padding()
            }
        }
    }

    private var presetTable: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Performance by Team Preset") {
            VStack(spacing: 0) {
                ForEach(TeamPreset.allCases) { preset in
                    let swarms = vm.swarmRuns.filter { TeamPreset.from($0.team_preset) == preset }
                    let rate = swarms.isEmpty ? 0 : Double(swarms.filter { $0.status == "completed" }.count) / Double(swarms.count) * 100
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(preset.label).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                            Text("\(swarms.count) swarm runs").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(String(format: "%.0f%%", rate))
                                .font(.pfBodySm).fontWeight(.semibold)
                                .foregroundColor(rate >= 75 ? .pfCompleted : rate >= 50 ? .pfCursor : .pfError)
                            Text("Success").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                        }
                    }
                    .padding(16)
                    if preset != TeamPreset.allCases.last { Divider().background(Color.pfBorder) }
                }
            }
        }
    }
}