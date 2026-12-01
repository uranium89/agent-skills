# Agent Skills

Portable [Agent Skills](https://agentskills.io) for Claude Code, Codex, Cursor, OpenCode, and Antigravity CLI (`agy`).

Each skill is a folder with a `SKILL.md` file, YAML frontmatter (`name`, `description`), and optional `references/`, `scripts/`, and `assets/` directories. That is the format every agent below loads.

## Skills

| Skill | What it does |
|---|---|
| [`agent-coding-story`](agent-coding-story/SKILL.md) | Write a work-assignment document for a team of AI coding agents: roles (including optional UI/UX and security), coordination workflow, handoff contract, code standards, and a system prompt per agent. |

## Install

```bash
./install.sh                      # all agents, user scope, symlinks
./install.sh --agent claude       # one agent
./install.sh --agent codex,cursor # several agents
./install.sh --project .          # project scope
./install.sh --copy               # copy instead of symlink
./install.sh --list               # show paths and discovered skills
./install.sh --check              # validate cross-agent compatibility
./install.sh --uninstall          # remove the installed skills
```

Without skill arguments, every folder containing `SKILL.md` is installed. Pass skill names to install a subset:

```bash
./install.sh --agent claude agent-coding-story
```

## Where skills are installed

| Agent | User scope | Project scope |
|---|---|---|
| Claude Code | `~/.claude/skills` | `.claude/skills` |
| Codex | `~/.agents/skills` | `.agents/skills` |
| Cursor | `~/.agents/skills` | `.agents/skills` |
| OpenCode | `~/.agents/skills` | `.agents/skills` |
| Antigravity CLI (`agy`) | `~/.gemini/config/skills` | `.agents/skills` |

Codex, Cursor, and OpenCode all read `.agents/skills`, so the installer writes one copy there instead of duplicating the same skill across three directories.

Each agent also has its own directory (`~/.codex/skills`, `~/.cursor/skills`, `~/.config/opencode/skills`). The shared directory is used because it avoids duplicate skill IDs, and Codex documents `.agents/skills` as its user location. Cursor Cloud Agents sync only `~/.cursor/skills`; copy a skill there if you need it in Cloud Agents.

Symlinks are the default. Codex follows symlinked skill folders. Use `--copy` for tools or filesystems that do not, or when syncing to a cloud agent.

## Authoring rules

Keep a skill portable across all five agents:

- Include `name` and `description` in YAML frontmatter. Use a lowercase kebab-case `name` that matches the folder, because Cursor requires the match.
- Put the trigger words in `description`. It is the only text an agent sees before deciding to load the skill.
- Keep `SKILL.md` under 24 KB. `agy` loads only the first 24,000 bytes of a skill body.
- Link supporting files with relative paths (`references/...`, `scripts/...`). Do not use machine-specific absolute paths.
- Describe tools by capability, not by one vendor's tool name. For example, say "dispatch a subagent" rather than naming a single agent's API. Per-platform equivalents are in [`agent-coding-story/references/platform-notes.md`](agent-coding-story/references/platform-notes.md).
- Run `./install.sh --check` before committing. It validates frontmatter, name/folder agreement, file size, and every referenced path.

## Platform notes

All five agents share the Agent Skills format, but they differ in instruction files, subagent tools, and model names. See [`agent-coding-story/references/platform-notes.md`](agent-coding-story/references/platform-notes.md) for the mapping used when a story names an agent role.
