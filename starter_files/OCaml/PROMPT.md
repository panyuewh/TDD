Build the OCaml registration application described in SPEC.md, using `wireframe.png` as the visual reference.

Follow the Test-Driven Development workflow in `AGENTS.md`. Independently discover the features and implement them autonomously in small, complete TDD cycles.

Use Alcotest for backend tests, and the OCaml Playwright binding with real Chromium for browser tests. Only use Dune to manage OCaml packages.

When finished, show the verbose test results, ordered Git history, and instructions to launch the application. Report any blockers instead of claiming success.




Build the OCaml registration application described in SPEC.md, using wireframe.png as the visual reference. Use an agent swarm and follow all instructions in AGENTS.md.

Act as the coordinator. Spawn specialist agents within the available concurrency limits and delegate concrete tasks:
- Requirements and visual review: inspect SPEC.md and wireframe.png, identify missing behaviors, and review each completed feature.
- Testing and environment: verify prerequisites, write focused Alcotest and OCaml Playwright tests, and investigate failures.
- Implementation: implement the current behavior after its failing test has been verified and committed.

Work autonomously. Share findings between agents, define file ownership before edits, and coordinate changes to shared files. The coordinator owns Git commits, cycle numbering, integration, and final verification.

Parallelize independent analysis, prerequisite checks, and reviews. Complete one global TDD cycle before starting the next; choose the next missing behavior as work progresses rather than deciding the number of cycles in advance.

For every feature:
1. RED: Have the testing agent write a focused test without changing application code.
2. Verify RED: Run the test and confirm it fails because the behavior is missing. Resolve test or setup errors first. If it already passes, select a missing behavior. Commit as `TDD-XX RED: feature name`.
3. GREEN: Have the implementation agent write only the code needed to pass the test, preserving the test.
4. Verify GREEN: Run the tests and commit the passing implementation as `TDD-XX GREEN: feature name`.
5. REFACTOR: Review and simplify only when needed. Rerun the tests and commit any changes as `TDD-XX REFACTOR: feature name`.

Keep cycle numbers sequential, RED and GREEN in separate commits, and previous TDD commits intact.

Use OCaml 5.2 or newer, Eio, and cohttp-eio for the backend; HTML, CSS, and minimal vanilla JavaScript for the frontend; Alcotest for backend tests; and the OCaml Playwright binding with Eio and real Chromium for browser tests.

Use only Dune 3.21 or newer for OCaml package management. Declare dependencies in dune-project, enable package management in dune-workspace, and install dependencies with `dune build @pkg-install`.

Before feature development, provision the required Node.js runtime, matching Playwright driver, and Chromium binaries. Verify an OCaml test and a real headed browser session. Treat missing prerequisites as failures. Browser tests must manage application readiness and clean up processes and browsers even on failure. Keep generated files, caches, and environments out of Git.

When finished:
- Run `dune build` and `dune runtest --force` with verbose output, and show the results. Confirm backend tests and real Chromium browser tests both ran.
- Verify `dune exec registration` starts the application and serves the registration page at http://127.0.0.1:5000.
- Show the complete ordered Git history using `git log --oneline --reverse`.
- Explain how to launch the application.

Report failing tests, environment problems, and remaining blockers accurately. Claim completion only after the required verification succeeds.