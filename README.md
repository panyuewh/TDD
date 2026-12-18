# Force AI to Follow TDD - AI Assisted Development You Can Actually Trust

Build apps with Codex (or any other agent) using Test-Driven Development (TDD).
This version uses OCaml, Eio, and cohttp-eio with HTML, CSS, and vanilla JavaScript.

## Repository Files

- `starter_files/` — the OCaml and Python starter materials.
- `bin/`, `lib/`, and `web/` — the completed OCaml application.
- `tests/` — backend and real Chromium browser tests.

The TDD workflow in `AGENTS.md` is reusable. Adjust the specification, dependencies,
prompt, and wireframe for your own project.

## Starter Files Explained

- `AGENTS.md` — instructions the agent follows to develop using TDD.
- `SPEC.md` — what the application should do and how it should behave.
- `starter_files/OCaml/PROMPT.md` — the initial prompt to send to Codex.
- `wireframe.png` — a visual reference for the application's layout.
- `dune-project` — the OCaml package dependencies.
- `dune-workspace` — enables Dune's integrated package management.

## Try It Yourself

### 1. Set Up Your Environment

Use OCaml 5.2+, Dune 3.21+, and Node.js 20+ on Linux. From the project root, run:

```sh
dune build @pkg-install
./tools/setup-browser.sh
```

Dune manages the OCaml packages. The setup script installs the matching Playwright
driver and Chromium through the local SOCKS proxy at `127.0.0.1:1080`, then verifies
a headed browser session. It also requires `curl`, `openssl`, `tar`, and `unzip`.

### 2. Initialize Git

For a new project:

```sh
git init
git add .
git commit -m "Initialize TDD Workflow"
```

Git tracks each RED and GREEN step. Keep the existing history in this repository.

### 3. Build the App with Codex

```sh
codex
```

Copy the contents of `starter_files/OCaml/PROMPT.md` and send them to Codex.
The agent builds the application autonomously, following `AGENTS.md` and `SPEC.md`.

### 4. Run the Tests

- **Backend tests (Alcotest):** Test server validation and registration responses.
- **Browser tests (OCaml Playwright):** Test the application in real Chromium.

```sh
dune build

# Backend tests
dune build @runtest-backend --force

# Browser tests, including the Chromium prerequisite check
dune build @runtest-browser --force
```

Browser tests run headless by default. To open visible browser windows:

```sh
REGISTRATION_HEADED=1 dune build @runtest-browser --force
```

Or pass `--headed` directly to the browser test runner:

```sh
dune exec tests/browser.exe -- --headed --verbose
```

Dune's `build` command does not accept custom flags such as `--headed`.
Headed mode requires a graphical display. Both test suites print verbose results.
Run everything with `dune runtest --force`.

To see the complete TDD development history:

```sh
git log --oneline --reverse
```

### 5. Launch the App

```sh
dune exec registration
```

Open http://127.0.0.1:5000 in your browser. Press Ctrl+C to stop.
