import Foundation

// MARK: - Agent Output Simulator
// Mirrors src/lib/agentSimulator.js — generates simulated terminal output
// for each harness type. Replace with real agent API calls in production.

enum AgentSimulator {

    private static let codeSnippets: [String: [String]] = [
        "javascript": [
            "const handler = async (req, res) => {",
            "  const { id } = req.params;",
            "  const user = await User.findById(id);",
            "  if (!user) return res.status(404).json({ error: 'Not found' });",
            "  return res.json(user);",
            "};"
        ],
        "typescript": [
            "interface UserProps {",
            "  id: string;",
            "  name: string;",
            "  email: string;",
            "}",
            "",
            "export const getUser = async (id: string): Promise<UserProps> => {",
            "  const response = await fetch(`/api/users/${id}`);",
            "  return response.json();",
            "};"
        ],
        "python": [
            "def process_data(items: list[dict]) -> list[dict]:",
            "    results = []",
            "    for item in items:",
            "        if item.get('active'):",
            "            results.append(transform(item))",
            "    return results"
        ],
        "swift": [
            "func processData(_ items: [Item]) -> [Item] {",
            "    items.filter { $0.active }",
            "         .map(transform)",
            "}"
        ]
    ]

    private static let agentPhrases: [String: [String]] = [
        "claude_code": [
            "Analyzing repository structure...",
            "Found 3 files to modify. Planning changes...",
            "Editing src/handlers/user.ts — adding validation",
            "Creating test file: tests/user.test.ts",
            "Running typecheck... ✓ All types valid",
            "Generating commit message: 'feat: add user validation'",
        ],
        "codex": [
            "Understanding intent from prompt...",
            "Generating code solution...",
            "Reviewing generated code for edge cases...",
            "Applying best practices for error handling",
            "Code generation complete. 142 tokens used.",
        ],
        "cursor": [
            "Indexing workspace files...",
            "Building context graph from 47 files...",
            "Applying inline edit to src/api/routes.ts",
            "Suggesting 3 improvements based on codebase patterns",
            "Tab completion ready. Press Tab to accept.",
        ],
        "windsurf": [
            "Initializing Cascade agent...",
            "Reading project configuration...",
            "Drafting implementation plan...",
            "Executing multi-file edit across 4 files",
            "Verifying changes with LSP diagnostics... ✓ Clean",
        ],
        "mcp_generic": [
            "Connecting via MCP protocol...",
            "Fetching tool definitions from server...",
            "Executing tool: search_codebase",
            "Processing results from MCP endpoint",
            "Response received. Routing to harness.",
        ]
    ]

    static func generateAgentOutput(harnessType: String, language: String, prompt: String) -> [TerminalLine] {
        let phrases = agentPhrases[harnessType] ?? agentPhrases["claude_code"]!
        let snippets = codeSnippets[language] ?? codeSnippets["typescript"]!
        var lines: [TerminalLine] = []

        lines.append(TerminalLine(type: .info, prefix: "▸", content: "Prompt: \(prompt)"))
        lines.append(TerminalLine(type: .text, prefix: nil, content: ""))

        for (i, phrase) in phrases.enumerated() {
            let num = String(format: "%02d", i + 1)
            lines.append(TerminalLine(type: .text, prefix: "[\(num)]", content: phrase))
        }

        lines.append(TerminalLine(type: .text, prefix: nil, content: ""))
        lines.append(TerminalLine(type: .success, prefix: "✓", content: "Changes applied successfully"))
        lines.append(TerminalLine(type: .text, prefix: nil, content: ""))

        for snippet in snippets {
            lines.append(TerminalLine(type: .text, prefix: nil, content: "  \(snippet)"))
        }

        lines.append(TerminalLine(type: .text, prefix: nil, content: ""))
        lines.append(TerminalLine(type: .info, prefix: "▸", content: "Done. 3 files changed, 47 insertions, 12 deletions."))

        return lines
    }

    static func generateSwarmOutput(role: AgentRole, harnessType: HarnessType, task: String) -> [TerminalLine] {
        return [
            TerminalLine(type: .info, prefix: "▸", content: "Role: \(role.label.uppercased()) | Harness: \(harnessType.config.label)"),
            TerminalLine(type: .text, prefix: "▸", content: "Task: \(task)"),
            TerminalLine(type: .text, prefix: nil, content: ""),
            TerminalLine(type: .text, prefix: "[01]", content: role.description),
            TerminalLine(type: .text, prefix: "[02]", content: "Analyzing context and dependencies..."),
            TerminalLine(type: .success, prefix: "✓", content: "Task completed. Output routed to next node."),
        ]
    }
}