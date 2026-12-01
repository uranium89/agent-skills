# Sample code standards for agent coding stories

Pick the sections that fit the user's stack and adapt them; do not paste verbatim if the stack differs.
Good standards for agents are ones **checkable by a command** (lint, type-check, test) or that
**state plainly what is forbidden**, rather than general advice.

## General rule set (any stack)

- One function, one job; functions up to roughly 40 lines, files up to roughly 300 lines.
- Pure logic functions never mutate their input parameters (copy before modifying).
- Never swallow errors silently; handle errors following the reference file's pattern.
- No leftover debug `console.log`/print, no hard-coded secrets, no TODO without an ID.
- Do not add new dependencies unless the story allows it; use only what is already declared.
- Each behavior in the acceptance criteria has at least one test; test names describe behavior.
- Sources of randomness (random, time) are passed in as parameters so tests are repeatable.
- Commits: one task per commit, in the form `feat(scope): short description`.
- Run lint and the relevant tests before handoff, and include the output in the Handoff.
- State architecture boundaries explicitly (for example, the logic layer must not import the
  UI layer or use browser APIs).

## Stack variants

### TypeScript / JavaScript
- TypeScript strict mode; `any` and `@ts-ignore` are forbidden (unless commented with a reason).
- Naming: camelCase for variables/functions, PascalCase for types/components, kebab-case for files.
- UI: no `innerHTML` with dynamic data; use `createElement`/`textContent`.
- Accessibility: all primary actions must work from the keyboard.

### Python
- Type hints on public functions; `ruff`/`flake8` and `mypy` must pass if the project configures them.
- snake_case for functions/variables, PascalCase for classes.
- No bare `except:`; catch the specific exception type.
- Test with `pytest`; use fixtures instead of repeated hard-coded data.

### UI/UX (web or app)
- Every interactive control has an accessible name, a visible focus state, and a keyboard path.
- Text meets WCAG AA contrast (4.5:1 for normal text, 3:1 for large text); color is never the
  only signal for state.
- Empty, loading, error, success, and disabled states are specified and implemented.
- The layout holds at the story's breakpoints, with no horizontal scrolling at the narrowest width.
- Honor `prefers-reduced-motion` (or the platform equivalent) for non-essential animation.
- Reuse existing components and design tokens; do not introduce a second visual system.

### Backend API (any language)
- Validate input at the system boundary; return consistent error codes and messages following the reference file.
- Never store passwords/tokens in plaintext; never leak sensitive information through error messages.
- Schema changes go through migrations, never by hand-editing live tables.
- Sensitive endpoints have rate limiting.

## How to present this in the story (section D)

```markdown
- Language/version: ...
- Naming: ...
- Structure: ...
- Error handling: follow the pattern in `path/to/file`
- Forbidden: ...
- Tests: ...
- Commits: ...
- Must pass before handoff: `[lint command]`, `[test command]`
- Libraries: use only those already installed
```
