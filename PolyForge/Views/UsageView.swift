import SwiftUI

// MARK: - UsageView
// Mirrors src/pages/Usage.jsx — usage metrics, billing, plan comparison
struct UsageView: View {
    @EnvironmentObject var vm: AppViewModel

    private var totalRuns: Int { vm.usageRecords.reduce(0) { $0 + $1.runs } }
    private var totalTokens: Int { vm.usageRecords.reduce(0) { $0 + $1.tokens } }
    private var totalCompute: Double { vm.usageRecords.reduce(0) { $0 + $1.compute_seconds } }
    private var currentPlan: SubscriptionPlan {
        SubscriptionPlan.from(vm.usageRecords.first?.plan)
    }
    private var hasOverage: Bool { vm.usageRecords.contains { $0.overage } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                planBanner
                statsGrid
                harnessBreakdown
                planComparison
            }
            .padding(16)
        }
        .background(Color.pfBackground)
        .navigationTitle("Usage & Billing")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var planBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("\(currentPlan.config.label) Plan")
                        .font(.pfHeadingSm)
                        .foregroundColor(.pfCardForeground)
                    HStack(spacing: 3) {
                        Image(systemName: hasOverage ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                            .font(.system(size: 10))
                        Text(hasOverage ? "Usage Overage" : "Within Limits")
                    }
                    .font(.pfMonoSm)
                    .foregroundColor(hasOverage ? .pfError : .pfCompleted)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background((hasOverage ? Color.pfError : Color.pfCompleted).opacity(0.1))
                    .cornerRadius(6)
                }
                Text("$\(currentPlan.config.price)/month + usage overage")
                    .font(.pfBodyXs).foregroundColor(.pfMutedForeground)
            }
            Spacer()
            VStack(spacing: 6) {
                PFButton(title: "View Plans", icon: nil, style: .outline) {}
                PFButton(title: "Upgrade", icon: nil) {}
            }
        }
        .padding(16)
        .background(Color.pfHeroGradient)
        .cornerRadius(8)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.pfBorder, lineWidth: 1))
    }

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(label: "Total Runs", value: "\(totalRuns)", icon: "waveform", iconColor: .pfCompleted, iconBg: Color.pfCompleted.opacity(0.1))
            StatCard(label: "Tokens Used", value: "\(totalTokens)", icon: "creditcard.fill", iconColor: .pfCursor, iconBg: Color.pfCursor.opacity(0.1))
            StatCard(label: "Compute Time", value: "\(Int(totalCompute / 60))m \(Int(totalCompute.truncatingRemainder(dividingBy: 60)))s", icon: "clock", iconColor: .pfCodex, iconBg: Color.pfCodex.opacity(0.1))
            StatCard(label: "Current Plan", value: currentPlan.config.label, icon: "chart.line.uptrend.xyaxis", iconColor: currentPlan.config.color, iconBg: currentPlan.config.color.opacity(0.1))
        }
    }

    private var harnessBreakdown: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Runs by Harness") {
            VStack(spacing: 0) {
                ForEach(HarnessType.allCases) { type in
                    let records = vm.usageRecords.filter { $0.harness_type == type.rawValue }
                    let runs = records.reduce(0) { $0 + $1.runs }
                    let tokens = records.reduce(0) { $0 + $1.tokens }
                    if runs > 0 || tokens > 0 {
                        HStack {
                            HStack(spacing: 8) {
                                Circle().fill(type.config.color).frame(width: 8, height: 8)
                                Text(type.config.label).font(.pfBodySm).fontWeight(.medium).foregroundColor(.pfCardForeground)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(runs) runs").font(.pfBodySm).fontWeight(.semibold).foregroundColor(type.config.color)
                                Text("\(tokens) tokens").font(.pfMonoSm).foregroundColor(.pfMutedForeground)
                            }
                        }
                        .padding(12)
                        Divider().background(Color.pfBorder)
                    }
                }
            }
        }
    }

    private var planComparison: some View {
        PFSectionCard(headerTrailing: { EmptyView() }, title: "Plan Comparison") {
            VStack(spacing: 12) {
                ForEach(SubscriptionPlan.allCases) { plan in
                    let isCurrent = plan == currentPlan
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(plan.config.label)
                                .font(.pfHeadingSm)
                                .foregroundColor(plan.config.color)
                            Spacer()
                            if isCurrent {
                                Text("Current")
                                    .font(.pfMonoSm)
                                    .foregroundColor(.pfPrimary)
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(Color.pfPrimary.opacity(0.2))
                                    .cornerRadius(4)
                            }
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 2) {
                            Text("$\(plan.config.price)").font(.pfHeadingLg).foregroundColor(.pfCardForeground)
                            Text("/mo").font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            ForEach(plan.config.features, id: \.self) { feature in
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill").font(.system(size: 10)).foregroundColor(.pfCompleted)
                                    Text(feature).font(.pfBodyXs).foregroundColor(.pfMutedForeground)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(isCurrent ? Color.pfPrimary.opacity(0.05) : Color.clear)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(isCurrent ? Color.pfPrimary.opacity(0.4) : Color.pfBorder, lineWidth: 1))
                    .cornerRadius(8)
                }
            }
            .padding(16)
        }
    }
}