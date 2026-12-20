# Force AI to Follow TDD - AI Assisted Development You Can Actually Trust

Build apps with Codex (or any other agent) using Test-Driven Development (TDD).
This version uses OCaml, Eio, and cohttp-eio with HTML, CSS, and vanilla JavaScript.

The registration form checks usernames and passwords in the browser and again
on the server. A successful submission shows a confirmation. The demo does not
store credentials or create persistent accounts.

With dependencies installed, run `dune exec app` and open
[http://127.0.0.1:5000](http://127.0.0.1:5000).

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

Use OCaml 5.2+, Dune 3.21+, and Node.js 20+ on Linux x86-64. From the project root, run:

```sh
ALL_PROXY=socks5h://127.0.0.1:1080 \
HTTPS_PROXY=socks5h://127.0.0.1:1080 \
HTTP_PROXY=socks5h://127.0.0.1:1080 dune build @pkg-install
./tools/setup-browser.sh
```

Dune manages the OCaml packages. The setup script reuses cached copies of
Playwright driver 1.65.0 and Chromium 158.0.8127.18 (revision 1254). It downloads
missing files through the local SOCKS proxy using `curl`, `tar`, and `unzip`,
then verifies a headed browser session. The setup check and complete suite
require a display. On a server, use `xvfb-run -a ./tools/setup-browser.sh`
and `xvfb-run -a dune runtest --force`.

This checkout reuses the existing OCaml 5.5.2 installation through the local
`tools/system-compiler` Dune pin. Its install script discovers `ocamlc` on `PATH`,
checks its version, and copies the compiler using its `share/ocaml/clone` script.
It never downloads or recompiles OCaml. For another compatible installation,
update the pin's compiler version in `dune-project` and the matching version check
in `tools/system-compiler/reuse.sh`; that installation must provide the clone script.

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
dune exec tests/backend.exe -- --verbose

# Browser tests, including the Chromium prerequisite check
dune exec tests/prerequisite.exe -- --verbose
dune exec tests/browser.exe -- --verbose
```

Run the complete build and test suite with verbose output:

```sh
dune build --display verbose
dune runtest --force --display verbose
```

The complete suite prints verbose Alcotest results, verifies the OCaml runtime and a real
headed Chromium session, and runs registration tests in headless Chromium.
Missing runtime or browser prerequisites fail the suite.

To watch all registration tests in headed Chromium:

```sh
REGISTRATION_HEADED=1 dune runtest --force --display verbose
```

Browser tests start the Eio/cohttp-eio application on an ephemeral local port and
close the server and browser even when a test fails. To keep the screenshots
outside Dune's test sandbox, run the browser executable from the project root:

```sh
dune exec tests/browser.exe -- --verbose
```

The browser tests save `desktop.png`, `mobile.png`, `narrow.png`, and
`wireframe-viewport.png`, plus a matching `confirmation-` image for each size
and `feedback-mobile.png` for live field validation. Git ignores these files.

To see the complete TDD development history:

```sh
git log --oneline --reverse
```

### 5. Launch the App

```sh
dune exec app
```

Open http://127.0.0.1:5000 in your browser. Press Ctrl+C to stop.
