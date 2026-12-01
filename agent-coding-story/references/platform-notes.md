# Platform notes

The story, handoff contract, and role prompts are plain Markdown on purpose. Only three things change between agent runtimes: the instruction file that holds shared configuration, the tool that dispatches a subagent, and where skills are installed.

| Platform | Project instruction file | Subagent dispatch | User skills | Project skills |
|---|---|---|---|---|
| Claude Code | `CLAUDE.md` | `Task` tool with `subagent_type` | `~/.claude/skills` | `.claude/skills` |
| Codex | `AGENTS.md` | `spawn_agent` | `~/.agents/skills` | `.agents/skills` |
| Cursor | `AGENTS.md` or `.cursor/rules` | `Task` / Agent tool | `~/.agents/skills` (also `~/.cursor/skills`) | `.agents/skills` (also `.cursor/skills`) |
| OpenCode | `AGENTS.md` | `subagent` / `task` tool | `~/.agents/skills` (also `~/.config/opencode/skills`) | `.agents/skills` (also `.opencode/skills`) |
| Antigravity CLI (`agy`) | `AGENTS.md` or `GEMINI.md` | `invoke_subagent` | `~/.gemini/config/skills` | `.agents/skills` |

## Writing prompts that survive a runtime swap

- Name the role, not the vendor tool. Write "the Orchestrator dispatches the Planner" rather than "call `spawn_agent`". Add one line to the Orchestrator prompt: use the runtime's subagent tool, or run the roles sequentially when the runtime has none.
- Refer to the instruction file generically: "the project instruction file (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, or `.cursor/rules`)". Do not assume one filename.
- Do not hardcode model names in role prompts. State the capability the role needs, or let the Orchestrator pick from the models its runtime exposes.
- Keep evidence in text. Command output, exit codes, and file lists work in every handoff format; links to a vendor's chat UI do not.
- State permissions twice: in the agent table and in the runtime's own configuration (sandbox, permission mode, or tool allowlist). A prompt is not an enforcement boundary.

## Runtimes without subagents

A single-session agent can still follow the story. Run the roles in order, keep each role's output in its own handoff block, and do not let the same pass both write and approve the same change. The independent review gate stays closed unless a separate reviewer actually runs.
