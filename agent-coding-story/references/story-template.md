# Agent coding story template

Copy the skeleton below and fill it in section by section. For small stories you may drop sections that are not needed (but never drop Goal, Requirements, Acceptance criteria, Agent list, Workflow, Handoff, and System prompts).

````markdown
# [ID] Short title starting with a verb

> Assumptions made (if any): ...

## A. STORY

### 1. Goal
As a [role], I want [action], so that [value gained].

### 2. Background
- Why this is needed (1-3 sentences)
- Current behavior of the system
- Links to docs, issues, designs

### 3. Technical context
- Tech stack and versions
- Directory layout (the desired tree)
- Reference files/functions agents should imitate for style: `path/to/file`
- Design spec for user-facing work: `docs/design/[feature].md` (owned by the UI/UX agent)
- Commands: run / test / lint / build

### 4. API / interface contract (when several Dev agents are involved)
Function signatures, data types, endpoints shared across layers. Agents must not change
these on their own; if a change seems necessary, stop and notify the Orchestrator.

### 5. Requirements
1. [One concrete behavior per line]
2. ...

### 6. Acceptance criteria
- [ ] When [condition], then [measurable result].
- [ ] Edge case: [...] → [...]
- [ ] Error case: [...] → [error code/message]
- [ ] Tests cover the cases above (state a coverage threshold if needed)
- [ ] `[test command]`, `[lint command]`, `[build command]` all pass

### 7. Constraints
- May use: [existing libraries/components]
- Must not: [add new dependencies / edit directory X / change the public API / call Math.random directly ...]
- Architecture boundaries: [for example, the logic layer must not import the UI layer]

### 8. Out of scope
- [Related work that is NOT part of this story]

### 9. How to verify
- Commands: `...`
- Expected result: ...
- Manual check (if needed): ...

---

## B. AGENT LIST (N total: 1 orchestrator + N-1 sub-agents)

| # | Agent | Role | May write to | Must not |
|---|-------|------|--------------|----------|
| 1 | Orchestrator | Coordinates, controls loops, reports | No file writes | Write or edit code itself |
| 2 | Planner | Splits tasks, finds dependencies and risks | No file writes | Write code |
| 3 | UI/UX (optional) | Designs flows, states, layout, copy, and accessibility; runs design QA | `docs/design/` | Edit application source outside a granted styles/tokens directory, or tests |
| 4 | [Dev ...] | ... | `owned directory` | Touch other agents' directories, `tests/` |
| 5 | Tester | Writes and runs tests | `tests/` | Edit source code |
| 6 | Reviewer | Reviews, checks against standards | No file writes | Edit code |

Include the UI/UX row only when the story changes a user-facing surface and interaction or
visual decisions are non-trivial. For a contained visual fix, the Dev and Reviewer cover it.
Replace `docs/design/` with the project's design-doc path; grant a styles or tokens directory
only when the UI/UX agent owns implementation of that directory.

Add a short note explaining why roles are split this way.

## C. COORDINATION WORKFLOW

```
Orchestrator receives the story
   ↓
Planner → task list (with dependencies)
   ↓
UI/UX → design spec (user-facing work)
   ↓
For each task:  Dev → Tester → Reviewer
   (fail / NEEDS_REVISION → back to Dev)
   ↓
UI/UX design QA → Reviewer final sign-off
   ↓
Orchestrator runs full verification (A.9) and reports
```

Coordination rules:
- At most **3 rounds** per task; beyond that, stop and notify a human.
- For user-facing work, no UI Dev task starts before the Orchestrator accepts the design spec.
- A design QA finding counts toward the same 3-round cap as a test or review failure.
- Move to the next task only when tests pass and the Reviewer has no Blocker/Major findings.
- With multiple phases (for example logic, then UI), do not start a phase until the previous one passes.
- Stop and ask a human when: a new dependency is needed, the API contract must change,
  requirements conflict, work outside scope is needed, or a security risk appears.

## D. CODE STANDARDS
(Fill in from `code-standards.md`, adapted to the real stack.)

## E. HANDOFF CONTRACT

```markdown
## Handoff
- Agent: [name]
- Task: [task ID]
- Status: DONE | BLOCKED | NEEDS_REVISION
- Done: [1-3 lines]
- Files changed: [list]
- Evidence: [commands run + real output]
- Issues/Questions: [if any]
- Suggested next step: [...]
```

## F. SYSTEM PROMPT FOR EACH AGENT
(One prompt block per agent in table B; start from `agent-roles.md` and ground it in the story.)

## G. FINAL OUTPUT (Orchestrator's report)
- Story status: complete / partial / blocked
- Acceptance criteria table: met or not, with evidence
- List of changed files, test coverage (if applicable)
- Key decisions and points a human should review
````
