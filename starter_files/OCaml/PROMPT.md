Build the OCaml registration application described in SPEC.md, using `wireframe.png` as the visual reference.

Follow the Test-Driven Development workflow in `AGENTS.md`. Independently discover the features and implement them autonomously in small, complete TDD cycles.

Use latest Astra model for Arch agent and Sol model for Dev agent.

When finished, show the verbose test results, ordered Git history, and instructions to launch the application. Report any blockers instead of claiming success.

====== Subagents ======

Build the OCaml registration application described in `SPEC.md`, using `wireframe.png` as the visual reference.

Follow all instructions and the Test-Driven Development workflow in `AGENTS.md`.

Delegate work to subagents with explicit model selections:

- **Arch (latest Astra model):** Requirements analysis, feature planning, acceptance criteria, and code review.
- **Dev (latest Sol model):** Environment setup, implementation, testing, refactoring, and Git commits.

Resolve the latest available models before spawning subagents and announce their exact model names. If either model is unavailable, report the blocker instead of silently substituting another model.

Work autonomously. Independently discover features from `SPEC.md` and implement them in small, complete TDD cycles without predetermining the number of cycles.

For each cycle, have Arch plan the next feature, Dev complete the RED–GREEN–REFACTOR workflow, and Arch review the resulting changes. Have Dev resolve any review findings and rerun the relevant tests before proceeding to the next cycle.

Preserve the separate, sequential TDD commits required by `AGENTS.md`.

Once all features are implemented, have Arch perform a final review against `SPEC.md`, `wireframe.png`, and `AGENTS.md`. Resolve any outstanding findings and complete all required verification.

When finished, present:

- Exact models used by each subagent.
- A summary of implemented features.
- Build results and verbose test results, confirming both backend and real Chromium browser tests ran.
- Visual comparison against `wireframe.png`.
- Complete chronological Git history using `git log --oneline --reverse`.
- Verified instructions to launch the application using `dune exec app`.
- Any remaining issues or blockers.

Continue autonomously until all requirements are implemented, reviewed, and verified, or a genuine blocker prevents further progress. Never claim success without verification.


====== Agent Team ======

Build the OCaml registration application described in `SPEC.md`, using `wireframe.png` as the visual reference.

Follow all instructions and the Test-Driven Development workflow in `AGENTS.md`.

## Agent Team

Create a persistent agent team with yourself as the Team Lead and two dedicated teammates:

- **Arch (latest Astra model)** — Responsible for requirements analysis, architecture, feature planning, acceptance criteria, and code review.
- **Dev (latest Sol model)** — Responsible for environment setup, implementation, testing, refactoring, and Git commits.

Resolve the latest available models before creating the team. Announce each teammate's name, exact model, and responsibilities.

As Team Lead, coordinate the team, maintain a shared task list, track progress, resolve disagreements, and verify completion. Delegate planning and review to Arch and implementation and testing to Dev.

Keep both teammates active throughout the project so they retain context across TDD cycles. Encourage direct communication between teammates for handoffs, clarification, and review feedback.

If agent teams or either required model are unavailable, report the limitation instead of silently substituting another execution strategy or model.

## Development Workflow

Work autonomously without waiting for my approval between cycles.

Independently discover features from `SPEC.md`. Do not predetermine the number of TDD cycles or implement the entire application at once.

For each cycle:

1. **PLAN — Arch:** Identify the next missing behavior and define acceptance criteria.
2. **RED — Dev:** Write a focused failing test, verify the expected failure, and commit it.
3. **GREEN — Dev:** Implement the minimum necessary code, verify passing tests, and commit it.
4. **REFACTOR — Dev:** Improve the code if necessary, rerun tests, and commit any changes.
5. **REVIEW — Arch:** Review the implementation, tests, visual fidelity, and TDD compliance.
6. **RESOLVE — Dev:** Address review findings and rerun relevant tests.
7. **APPROVE — Arch:** Confirm that the cycle is complete.
8. **TRACK — Team Lead:** Update the shared task list and proceed to the next cycle.

Allow parallel work where tasks are independent, such as environment preparation and requirements analysis. Keep dependent TDD steps strictly sequential.

Preserve separate, sequentially numbered RED, GREEN, and optional REFACTOR commits as required by `AGENTS.md`. Never rewrite or combine completed TDD commits.

## Final Verification

Have Arch perform a final independent review against `SPEC.md`, `wireframe.png`, and `AGENTS.md`. Have Dev resolve outstanding findings and complete all required verification.

When finished, present:

- Team members, exact models, and responsibilities.
- Summary of implemented features and completed TDD cycles.
- Build results and verbose test results, confirming that both backend and real Chromium browser tests ran.
- Visual comparison of the running application against `wireframe.png`.
- Complete chronological Git history using `git log --oneline --reverse`.
- Verified instructions to launch the application using `dune exec app` and access it at http://127.0.0.1:5000.
- Any remaining issues, failed tests, or environmental blockers.

Continue autonomously until all requirements are implemented, reviewed, and verified, or a genuine blocker prevents further progress.

Never claim success without supporting evidence.

