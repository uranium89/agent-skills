---
name: agent-coding-story
description: Write an "agent coding story" - a work-assignment document for MULTIPLE AI agents collaborating on a coding task (orchestrator + planner + UI/UX + dev + tester + reviewer). It covers the story itself, how many agents participate, the coordination workflow, code standards, handoff contracts, and a dedicated system prompt for each agent. Make sure to use this skill whenever the user mentions agent story, agent-coding-story, coding story for AI agents, multi-agent coding, UI/UX designer for an agent team, orchestrator, system prompts for each agent, splitting coding work across several agents, or wants to turn a feature or project (game, API, app, etc.) into an assignment for a team of agents, even if they never say "agent coding story" exactly. Also use for writing user stories intended to be implemented by multiple AI coding agents.
---

# Agent Coding Story

Produce a single document that an **Orchestrator** can read to coordinate several sub-agents building one feature. Unlike a traditional user story (short, relying on verbal follow-up), agents cannot ask a colleague a quick question, so everything must be **explicit, verifiable, and bounded by clear permissions**.

"Agent coding story" is not an official standard; it is a practical template. Say so if the user asks.

## Workflow

### Step 1: Gather inputs
Pull what you can from the conversation and ask only for what is missing (batch it into one short round of questions):
- The feature or product to build, and the user-facing goal
- Tech stack, directory layout, commands for test/lint/build
- Size of the work (small / medium / large), which decides the number of agents
- Hard constraints (no new dependencies, forbidden directories, API must not change)

If the user cannot answer, make reasonable assumptions, list them at the top of the document, and proceed rather than waiting.

### Step 2: Choose the number of agents
Fewer agents is usually better, because every added agent adds handoff cost and another point of failure. Split roles only when an **independent viewpoint** is needed (the author should not grade their own work).

| Size | Agents | Roles |
|---|---|---|
| Small (one file / single function) | 3 | Orchestrator, Dev, Reviewer |
| Medium (several files, one layer) | 5-6 | Orchestrator, Planner, Dev, Tester, Reviewer (+ UI/UX for user-facing work) |
| Large (multiple layers: logic + UI/API) | 6+ | Orchestrator, Planner, UI/UX, several Devs split by directory, Tester, Reviewer (+ Security if auth, payments, or sensitive data are involved) |

Add the UI/UX role when the story changes a user-facing surface and interaction or visual decisions are non-trivial (a new screen, a flow, a component system, responsive behavior, accessibility). Skip it for a contained visual fix; the Dev and Reviewer cover that.

When splitting across several Devs, divide by **directory ownership** so nobody overwrites another agent's work.

### Step 3: Write the document from the template
Read `references/story-template.md` and fill in sections A-G. Pay particular attention to:
- **API/interface contract** between layers (when there are several Devs). Put it directly in the story so agents can work in parallel without drifting on signatures.
- **Machine-verifiable acceptance criteria** (test commands, error codes, numbers). Avoid "works well" or "looks nice".
- **Per-agent write permissions** in the agent table. Note that these should be enforced through tooling, not only through prompts.
- **A design spec** for user-facing work, covering flows, states, layout, copy, keyboard behavior, and accessibility, with each decision tied to a verifiable acceptance criterion.
- **An explicit out-of-scope list** so agents do not expand the work on their own.

### Step 4: Write a system prompt for each agent
Read `references/agent-roles.md`, take the base prompt for each role, and **tailor it to this story**: story ID, directories the agent may write to, the API contract, story-specific risks. A generic prompt is no substitute for grounding it in the story's context.

Keep the prompts runtime-neutral. Name the role, not one vendor's tool, and let the Orchestrator map a role to its own subagent mechanism. If the story must run on Claude Code, Codex, Cursor, OpenCode, and `agy`, see `references/platform-notes.md` for the instruction file, dispatch tool, and skill path each one uses. State permissions in the runtime's own configuration as well as in the prompt.

### Step 5: Code standards and handoff
Read `references/code-standards.md`, then select and adapt rules for the user's stack (do not paste verbatim if the stack differs). Use the handoff contract from the template exactly, so the Orchestrator can parse results from every agent.

### Step 6: Self-check before delivering
Run through this checklist and fix any gaps:
- [ ] Agent count is stated; each agent has a role, write permissions, prohibitions, inputs and outputs
- [ ] The workflow has transition conditions, a maximum loop count (default 3), and stop/escalate conditions
- [ ] Every acceptance criterion has a way to be verified
- [ ] Constraints and out-of-scope items are present
- [ ] Each agent has its own system prompt, grounded in the story
- [ ] The Orchestrator never writes code; the Tester never edits source code; the Reviewer never edits code
- [ ] For user-facing work, a design spec exists and design QA ran; the agent that approved the change did not implement it
- [ ] No contradictions between sections (for example, forbidding new dependencies while requiring one)

### Step 7: Deliver
Save as a `.md` file (named `<ID>-<short-name>.md`) in the location the user requests. If the session provides an output or artifact directory, use it; otherwise put the file next to the project's docs (for example `docs/agent-stories/`) and present it to the user. Summarize briefly: number of agents, coordination order, and any assumptions made. Offer to trim down to fewer agents if the real scope is small.

## Agent platforms

This skill follows the Agent Skills format, so the same `SKILL.md` loads in Claude Code, Codex, Cursor, OpenCode, and Antigravity CLI (`agy`). The story itself stays portable: role names, permissions, acceptance criteria, and the handoff contract are plain Markdown.

Only the surrounding conventions differ. `references/platform-notes.md` maps each platform's project instruction file, subagent dispatch tool, and skill directory. Read it when the user names a target platform or wants the same story to run on more than one.

## Core principles (and why)

- **The Orchestrator does not code.** If it both coordinates and writes, the separation between doer and checker disappears.
- **Do not trust "done"; demand evidence.** An agent may claim completion before tests have run, so each Handoff must include the commands run and their real output.
- **Cap the loops.** Without a ceiling, two agents can revise back and forth indefinitely; after 3 rounds, stop and notify a human.
- **No fake-green tests.** Skipping tests, loosening assertions, or mocking away failures destroys the value of verification.
- **Small stories, one goal.** Beyond roughly 5 requirements, split into several stories, because agents drift when the task is too large.
- **Design and implementation stay separate.** A UI/UX agent defines and checks the user-facing behavior; the Dev implements it. One agent should not approve the visual work it wrote.
- **Shared configuration belongs in the project's agent instruction file** (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`, or `.cursor/rules`) for long-lived projects, so each story only holds what is specific to it.

## References

- `references/story-template.md`: the full A-G skeleton to fill in
- `references/agent-roles.md`: base system prompts for each role
- `references/code-standards.md`: sample code standards and a general rule set
- `references/example-sudoku.md`: a complete worked example (Sudoku game, 6 agents) showing the expected level of detail
- `references/platform-notes.md`: per-runtime instruction file, subagent tool, and skill directory for Claude Code, Codex, Cursor, OpenCode, and `agy`
