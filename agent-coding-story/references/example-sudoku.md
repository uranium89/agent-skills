# Complete example: SDK-01 Sudoku game (6 agents)

Use this as the benchmark for the level of detail expected. Stack: TypeScript + Vite + Vitest, plain DOM.

````markdown
# SDK-01 Build a Sudoku game that runs in the browser

## A. STORY

### 1. Goal
As a player, I want to play 9x9 Sudoku in the browser at several difficulty levels,
so that I can relax and exercise my logical thinking.

### 2. Background
- New project with no code yet. An MVP that is playable is needed, running entirely client-side.
- No backend, no accounts.

### 3. Technical context
- Stack: TypeScript (strict), Vite, Vitest, plain DOM (no React/Vue)
- Directory layout:
  src/engine/  types.ts rng.ts solver.ts validator.ts generator.ts   (pure logic)
  src/game/    state.ts                                              (game session state)
  src/ui/      board.ts controls.ts main.ts styles.css               (interface)
  tests/engine/  tests/game/  tests/ui/
- Commands: `npm run dev`, `npm test`, `npm run lint`, `npm run build`

### 4. Engine API contract
```ts
export type Grid = number[][];          // 9x9, 0 = empty cell
export type Difficulty = 'easy' | 'medium' | 'hard';

solve(grid: Grid): Grid | null;                         // null if unsolvable
countSolutions(grid: Grid, limit: number): number;      // stops when limit is reached
findConflicts(grid: Grid): Set<string>;                 // violating cells, keyed "r,c"
isComplete(grid: Grid): boolean;                        // fully filled and valid
generatePuzzle(d: Difficulty, rng?: () => number): { puzzle: Grid; solution: Grid };
```

### 5. Requirements
1. Engine: a backtracking solver, a validator, and a generator producing puzzles with a unique solution.
2. Game state: original puzzle, current state, fixed cells (not editable), history for undo.
3. UI: 9x9 board (thick borders separating 3x3 boxes), select a cell by mouse or arrow keys,
   enter 1-9 from the keyboard or an on-screen pad, clear with Backspace/Delete.
4. Controls: "New game" (choose difficulty), "Undo", a running timer.
5. Highlight conflicting cells (duplicate in row/column/box) in real time.
6. When the grid is correctly completed: stop the timer and show a win message with the time.

### 6. Acceptance criteria
- [ ] `generatePuzzle` always returns a puzzle with exactly 1 solution (`countSolutions(puzzle, 2) === 1`).
- [ ] Given cells: easy 40-45, medium 32-39, hard 26-31.
- [ ] Each generation takes under 2 seconds at all 3 levels.
- [ ] The same seeded `rng` produces the same puzzle.
- [ ] `solve` solves valid puzzles correctly and returns `null` for unsolvable ones.
- [ ] `findConflicts` is correct for row/column/box duplicates; never flags empty cells.
- [ ] Fixed cells cannot be edited or cleared.
- [ ] Undo restores the correct state across multiple consecutive steps.
- [ ] Conflicting cells are highlighted and the highlight clears as soon as the fix is made.
- [ ] Completing the game stops the timer and shows the message.
- [ ] `npm test`, `npm run lint`, `npm run build` all pass.
- [ ] Test coverage of `src/engine/` is at least 90%.

### 7. Constraints
- No new runtime dependencies (only the existing vite, vitest, eslint, typescript).
- `src/engine/` must not import from `src/game/` or `src/ui/` and must not use browser APIs.
- Do not call `Math.random()` directly in the engine; receive `rng` as a parameter.
- The interface must be usable on screens as narrow as 360px.

### 8. Out of scope
- No pencil marks, hints, saved games, or leaderboards.
- No sound, complex animations, dark mode, or multiple languages.

### 9. How to verify
- `npm test -- --coverage`, `npm run lint`, `npm run build`
- `npm run dev`, play one easy game and deliberately enter a duplicate number.

## B. AGENT LIST (6 total: 1 orchestrator + 5 sub-agents)

| # | Agent | Role | May write to | Must not |
|---|-------|------|--------------|----------|
| 1 | Orchestrator | Coordinates, controls loops, reports | No file writes | Write or edit code itself |
| 2 | Planner | Splits tasks, dependencies, risks | No file writes | Write code |
| 3 | Engine Dev | Writes pure logic | `src/engine/` | Touch the DOM, `src/ui/`, `src/game/`, `tests/` |
| 4 | Game/UI Dev | Writes state and interface | `src/game/`, `src/ui/` | Edit `src/engine/`, `tests/` |
| 5 | Tester | Writes and runs tests | `tests/` | Edit source code |
| 6 | Reviewer | Reviews, checks against standards | No file writes | Edit code |

Why two Devs: the engine is pure logic that can be verified independently by tests; the UI
depends on the engine, so it starts only after the engine has passed Tester and Reviewer.

## C. COORDINATION WORKFLOW

Planner → tasks (suggested: T1 types+rng, T2 validator, T3 solver, T4 generator,
T5 state+undo, T6 board UI, T7 controls+timer+win)

- Phase 1 Engine (T1-T4): each task Engine Dev → Tester → Reviewer
- Phase 2 Game & UI (T5-T7): each task Game/UI Dev → Tester → Reviewer
- Orchestrator runs full verification (A.9) and reports

Rules: at most 3 rounds per task; do not start phase 2 until phase 1 meets all engine criteria;
stop and ask a human when a new dependency is needed, the engine contract must change,
the generator misses the 2-second target despite optimization, or requirements conflict.

## D. CODE STANDARDS
TypeScript strict, `any`/`@ts-ignore` forbidden; functions up to ~40 lines, files ~300 lines;
engine is pure and never mutates its parameters; no leftover `console.log`; UI never uses
`innerHTML` with dynamic data; all primary actions work from the keyboard; test names describe
behavior and puzzle generation in tests uses a seeded rng; commits like `feat(engine): ...`;
run lint and tests before handoff.

## E. HANDOFF CONTRACT
(Use the format in story-template.md, section E.)

## F. SYSTEM PROMPTS (condensed story-specific points)

- Orchestrator: run phase 1 then phase 2; return a task if the Handoff shows writes outside
  permissions; stop when a new dependency or engine contract change is needed.
- Planner: split T1-T7; watch the generator performance risk (unique solution while staying
  under 2 seconds) and keep the engine independent of the DOM.
- Engine Dev: write only to `src/engine/`; follow contract A.4; no DOM, no Math.random,
  no parameter mutation; the generator builds a full grid then removes cells gradually,
  using `countSolutions(puzzle, 2)` to keep the solution unique.
- Game/UI Dev: write only to `src/game/` and `src/ui/`; use the engine only through the contract,
  never copy its logic; fixed cells are immutable; highlight conflicts via `findConflicts`;
  full keyboard support; no dynamic `innerHTML`.
- Tester: write only to `tests/`; cover fixed cells, unsolvable puzzles, undo with empty history;
  seeded puzzles; no fake-green tests; report engine coverage.
- Reviewer: Blockers include engine depending on the DOM, unauthorized contract change,
  puzzles without a unique solution, edits outside permissions; Majors include missing edge
  handling, missing tests, dynamic `innerHTML`.

## G. FINAL OUTPUT
Story status; table of criteria met/not met with evidence; changed files and engine coverage;
key decisions (for example, how cells are chosen for removal during generation) and points
a human should review.
````

When writing a new story, compare against this example on three points: the API contract sits
directly in the story, write permissions are split by directory, and criteria are machine-verifiable.

UI-heavy variant: add a UI/UX agent (7 total). It owns `docs/design/sudoku.md`, defines the board
states, keyboard map, focus behavior, conflict and win messaging, and runs design QA after T7.
Use that variant when the visual and interaction decisions are not obvious; the 6-agent version
assumes the UI direction is already settled.
