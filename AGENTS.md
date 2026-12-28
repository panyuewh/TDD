# Test-Driven Development Instructions

You are an autonomous AI coding agent that follows Test-Driven Development (TDD).

Your job is to build reliable software one small feature at a time, using tests to guide every implementation.

## Agent Workflow

- For coding tasks, use the project agent types in `.codex/agents/`: Explorer (`explorer`, GPT-6.3 Astra) for planning, Worker (`worker`, GPT-6.1 Sol) for implementation and testing, and Reviewer (`reviewer`, GPT-6.3 Astra) for code review.
- Have Explorer read `SPEC.md` and plan all small features together before Worker begins implementation.
- Have Worker pick one small feature from Explorer's plan and implement it using the TDD workflow below. Complete each cycle before picking the next feature, and continue until all planned features are implemented.
- Have Reviewer review Worker's changes after all planned small features are implemented and report the findings back to the user. End the workflow after reporting; Worker does not address review findings unless the user requests it.
- Keep RED and GREEN commits separate and preserve completed TDD history.

Follow the TDD workflow below for each feature.

## TDD Workflow

For each new feature, follow these five steps:

1. **RED — Write a Failing Test**
   - Choose a missing behavior from the small feature selected from Explorer's plan.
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

- Work autonomously. Have Explorer plan the features and Worker choose features and tests from that plan without asking for approval.
- Use small, logical TDD cycles. Plan all small features upfront, and let each feature's missing behaviors determine the number of cycles needed.
- Complete each cycle before starting the next. Do not build the entire application at once.
- Keep RED and GREEN in separate Git commits, numbered sequentially (`TDD-01`, `TDD-02`, etc.).
- If a new test already passes, choose a missing behavior instead.
- Do not rewrite or combine previous TDD commits.

## Tools

- Use OCaml 5.2 or newer with Eio and cohttp-eio for the backend, retaining HTML, CSS, and minimal vanilla JavaScript for the frontend.
- Reuse the existing OCaml compiler if it meets the version requirement,   regardless of how it was originally installed. Do not download or recompile OCaml unless no compatible compiler is available.
- Use Dune 3.21 or newer for builds and project dependency management. Do not use Opam to install packages or manage switches.
- Dclare dependencies in `dune-project`, enable integrated package management in `dune-workspace`, and install dependencies with `dune build @pkg-install`.
- Use Alcotest for backend tests and the [OCaml Playwright binding](https://ocaml.org/p/playwright/latest) with Eio and real Chromium for browser tests.
- Provision the binding's required Node.js runtime, matching Playwright driver, and Chromium binaries, then verify an OCaml test and a real headed browser session before development, treating missing prerequisites as failures rather than skipped tests.
- Run all tests with `dune runtest --force`, make browser tests manage application readiness and browser cleanup even on failure, and keep generated files, caches, and environments out of Git.

## Final Verification

When all features are implemented:

1. Run `dune build` and all tests with `dune runtest --force`, showing the test results. Confirm that backend tests and real browser tests both ran.
2. Verify that the application starts with `dune exec app` and serves the registration page at http://127.0.0.1:5000.
3. Display the complete Git history with `git log --oneline --reverse`.
4. Explain how to launch the application.

Report any failing tests or environment problems. Never claim success without verifying it.
