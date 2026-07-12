import SwiftUI

// MARK: - TerminalPane
// Mirrors src/components/TerminalPane.jsx
// A terminal-style pane for interacting with a single AI agent.
// Header (harness-colored) → output (mono) → prompt input (harness-colored)
struct TerminalPaneView: View {
    let pane: AgentPane
    let output: [TerminalLine]
    @Binding var promptValue: String
    var isRunning: Bool
    var onRun: () -> Void

    private var config: HarnessConfig { HarnessType.from(pane.harness_type).config }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(config.color)
                        .frame(width: 7, height: 7)
                    Text(config.label)
                        .font(.pfMonoSm)
                        .fontWeight(.medium)
                        .foregroundColor(config.color)
                    Text("· \(pane.name)")
                        .font(.pfMonoSm)
                        .foregroundColor(.pfIdle)
                }
                Spacer()
                HStack(spacing: 6) {
                    Text(pane.branch.isEmpty ? "main" : pane.branch)
                        .font(.pfMonoSm)
                        .foregroundColor(.pfIdle)
                    if isRunning {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(Color.pfRunning)
                                .frame(width: 5, height: 5)
                                .modifier(PulsingModifier(isPulsing: true))
                            Text("live")
                                .font(.pfMonoSm)
                                .foregroundColor(.pfRunning)
                        }
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .overlay(alignment: .bottom) {
                Rectangle().fill(config.color.opacity(0.13)).frame(height: 1)
            }

            // Output
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 2) {
                        if output.isEmpty {
                            Text("Waiting for prompt...")
                                .font(.pfMonoSm)
                                .foregroundColor(.pfIdle)
                                .italic()
                        } else {
                            ForEach(output) { line in
                                HStack(alignment: .top, spacing: 4) {
                                    if let prefix = line.prefix {
                                        Text(prefix)
                                            .font(.pfMonoSm)
                                            .foregroundColor(.pfIdle)
                                    }
                                    Text(line.content)
                                        .font(.pfMonoSm)
                                        .foregroundColor(line.color)
                                }
                                .id(line.id)
                            }
                            if isRunning {
                                HStack(spacing: 2) {
                                    Text("▋")
                                        .font(.pfMonoSm)
                                        .foregroundColor(.pfRunning)
                                    Text("█")
                                        .font(.pfMonoSm)
                                        .foregroundColor(.pfRunning)
                                        .modifier(BlinkingCursor())
                                }
                            }
                        }
                    }
                    .padding(12)
                }
                .onChange(of: output.count) { _ in
                    if let lastId = output.last?.id {
                        withAnimation { proxy.scrollTo(lastId, anchor: .bottom) }
                    }
                }
            }

            // Prompt input
            HStack(spacing: 8) {
                Text("❯")
                    .font(.pfMono)
                    .foregroundColor(config.color)
                TextField("Prompt \(config.label)...", text: $promptValue, onCommit: {
                    if !promptValue.trimmingCharacters(in: .whitespaces).isEmpty {
                        onRun()
                    }
                })
                .font(.pfMonoSm)
                .foregroundColor(.pfCardForeground)
                if !promptValue.trimmingCharacters(in: .whitespaces).isEmpty {
                    Button(action: onRun) {
                        Text("↵ Run")
                            .font(.pfMonoSm)
                            .foregroundColor(config.color)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(config.color.opacity(0.13))
                            .cornerRadius(4)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .overlay(alignment: .top) {
                Rectangle().fill(config.color.opacity(0.13)).frame(height: 1)
            }
        }
        .background(Color.pfTerminalBg)
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .stroke(config.color.opacity(0.2), lineWidth: 1)
        )
        .cornerRadius(6)
    }
}

// MARK: - Blinking Cursor
struct BlinkingCursor: ViewModifier {
    @State private var visible = true

    func body(content: Content) -> some View {
        content
            .opacity(visible ? 1 : 0)
            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: visible)
            .onAppear { visible = false }
    }
}