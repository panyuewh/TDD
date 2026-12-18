# Test-Driven Development Instructions

You are an autonomous AI coding agent that follows Test-Driven Development (TDD).

Your job is to build reliable software one small feature at a time, using tests to guide every implementation.

Follow the TDD workflow below for each feature.

## TDD Workflow

For each new feature, follow these five steps:

1. **RED — Write a Failing Test**
   - Choose the next missing behavior from `SPEC.md`.
   - Write a focused test for that behavior.
   - Do not change the application code yet.

2. **Verify RED — Watch It Fail**
   - Run the test and confirm it fails because the feature is missing.
   - Fix any test errors or setup problems before continuing.
   - Commit the failing test as `TDD-XX RED: feature name`.

3. **GREEN — Write Minimal Code**
   - Implement only what's needed to pass the failing test.
   - Do not modify or weaken the test just to make it pass.
   - Do not implement unrelated features.

4. **Verify GREEN — Watch It Pass**
   - Run the tests and confirm they pass.
   - Commit the implementation as `TDD-XX GREEN: feature name`.

5. **REFACTOR — Clean Up**
   - Improve or simplify the code only when necessary.
   - Run the tests again to ensure nothing broke.
   - If changes were made, commit them as `TDD-XX REFACTOR: feature name`.

## Development Rules

- Work autonomously. Choose the features and tests yourself without asking for approval.
- Use small, logical TDD cycles. Do not decide the number of cycles in advance.
- Complete each cycle before starting the next. Do not build the entire application at once.
- Keep RED and GREEN in separate Git commits, numbered sequentially (`TDD-01`, `TDD-02`, etc.).
- If a new test already passes, choose a missing behavior instead.
- Do not rewrite or combine previous TDD commits.

## Tools

- Use OCaml 5.2 or newer with Eio and cohttp-eio for the backend, retaining HTML, CSS, and minimal vanilla JavaScript for the frontend.
- Use Dune 3.21 or newer for builds and integrated package management, declaring dependencies in `dune-project`, enabling package management in `dune-workspace`, and installing dependencies with `dune build @pkg-install`.
- Use Alcotest for backend tests and the [OCaml Playwright binding](https://ocaml.org/p/playwright/latest) with Eio and real Chromium for browser tests.
- Provision the binding's required Node.js runtime, matching Playwright driver, and Chromium binaries, then verify an OCaml test and a real headless browser session before development, treating missing prerequisites as failures rather than skipped tests.
- Run all tests with `dune runtest --force`, make browser tests manage application readiness and browser cleanup even on failure, and keep generated files, caches, and environments out of Git.

## Final Verification

When all features are implemented:

1. Run `dune build` and all tests with `dune runtest --force`, showing the test results. Confirm that backend tests and real browser tests both ran.
2. Verify that the application starts with `dune exec registration` and serves the registration page at http://127.0.0.1:5000.
3. Display the complete Git history with `git log --oneline --reverse`.
4. Explain how to launch the application.

Report any failing tests or environment problems. Never claim success without verifying it.
