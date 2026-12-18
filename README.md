# Force AI to Follow TDD - AI Assisted Development You Can Actually Trust

Build apps with Codex (or any other agent) using Test-Driven Development (TDD).
This project uses OCaml, Eio, and cohttp-eio for the backend, with HTML, CSS,
and minimal vanilla JavaScript for the frontend.

## Repository Files

- The project root contains the active OCaml configuration and specifications.
- `starter_files/` contains the original starter materials.

The OCaml dependency configuration is ready; the OCaml application and tests
still need to be implemented.

## Project Files Explained

- `AGENTS.md` — the TDD workflow the coding agent must follow.
- `SPEC.md` — what the application should do and how it should behave.
- `wireframe.png` — a visual reference for the page layout.
- `dune-project` — OCaml dependencies and the Playwright source pin.
- `dune-workspace` — enables Dune's integrated package management.

The TDD workflow is reusable; adjust the specification, dependencies, and
wireframe for each project.

## Try It Yourself

### 1. Set Up Your Environment

With Dune 3.21+ and Node.js 20+ already available, run these commands from the
project root:

```sh
dune build @pkg-install
dune exec -- ocaml-playwright install --with-deps chromium
```

Dune installs the OCaml dependencies, and the Playwright command installs its
matching driver, Chromium, and browser system dependencies. The system dependency
installation may require administrative privileges.

### 2. Initialize Git

For a new project, initialize Git once:

```sh
git init
git add .
git commit -m "Initialize TDD Workflow"
```

Keep the existing history when working in this repository so each RED and GREEN
step remains visible.

### 3. Build the App with Codex

```sh
codex
```

Copy the contents of PROMPT.md and send them to Codex.

Codex will build the entire application autonomously, following the TDD rules in AGENTS.md and the project requirements in SPEC.md.

### 4. Run the Tests

We use two types of tests:

- **Backend tests (Alcotest):** Test registration validation and HTTP responses.
- **Browser tests (OCaml Playwright):** Test the form in real Chromium.

After the OCaml application and tests are implemented, run:

```sh
dune build
dune runtest --force
```

To see the complete TDD development history:

```sh
git log --oneline --reverse
```

### 5. Launch the App

```sh
dune exec registration
```

Open http://127.0.0.1:5000 in your browser.
