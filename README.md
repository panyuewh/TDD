# OCaml Registration

A responsive registration page built with OCaml, Eio and cohttp-eio, plus HTML,
CSS and minimal vanilla JavaScript. The centered form follows `wireframe.png`.

Usernames must contain only ASCII letters and numbers. Passwords need at least
six characters, including an ASCII uppercase letter, lowercase letter, digit and
punctuation character. Unicode counts as characters; whitespace does not supply
punctuation. Live feedback explains the rules, and Register is enabled only when
both fields are valid. An accessible eye button shows or hides the password.

The server validates every POST independently, including submissions that bypass
browser checks. Invalid forms return HTTP 400 with a helpful explanation and retry
link; valid forms return a confirmation. Credentials are not reflected or stored.
This demonstration has no database, account persistence or login system.

## Setup

Use OCaml 5.2+, Dune 3.21+, Node.js 20+, and a display for the headed Chromium
prerequisite test. This checkout reuses the installed OCaml 5.5.2 compiler without
installing or compiling OCaml. A different compatible installation needs a matching
compiler version in `dune-project` and `tools/system-compiler/reuse.sh`, and its
`share/ocaml/clone` script.

```sh
ALL_PROXY=socks5h://127.0.0.1:1080 \
HTTPS_PROXY=socks5h://127.0.0.1:1080 \
HTTP_PROXY=socks5h://127.0.0.1:1080 dune build @pkg-install
./tools/setup-browser.sh
```

Dependencies are declared in `dune-project` and installed using Dune's integrated
package manager enabled in `dune-workspace`. No Opam package installation or
switch management is used. The Playwright OCaml binding is pinned to a fixed
source revision because the registry's version is unavailable.

The browser setup script checks Node, reuses cached Playwright driver 1.65.0 and
Chromium 158.0.8127.18 (revision 1254), or downloads missing copies through the
SOCKS proxy. It runs an OCaml Alcotest check and a real **headed** Chromium session
with page assertions. Missing prerequisites fail rather than skip. Without a
desktop display, use `xvfb-run -a ./tools/setup-browser.sh`.

## Launch

```sh
dune exec app
```

Open http://127.0.0.1:5000. Press Ctrl+C to stop the server.

## Tests

```sh
dune build
dune runtest --force
```

The forced suite prints verbose Alcotest results and runs 5 backend tests,
2 prerequisite tests (including headed Chromium), and 11 registration tests
in real Chromium. Backend tests include direct HTTP requests and validation
boundaries. Browser tests cover labels, guidance, password visibility, live
eligibility and feedback, bypassed validation, retry and confirmation, keyboard
focus, touch targets and four viewport sizes (1280×900, 701×948, 390×844, 320×740).

Browser tests start the same Eio/cohttp-eio server on an ephemeral loopback port,
check HTTP readiness with a timeout, and clean up the server, context and browser
even when a test fails. The registration tests are headless by default; use
`REGISTRATION_HEADED=1 dune runtest --force` to watch them. The prerequisite
browser always runs headed. Without a display, use
`xvfb-run -a dune runtest --force`.

Individual runners:

```sh
dune exec tests/backend.exe -- --verbose
dune exec tests/prerequisite.exe -- --verbose
dune exec tests/browser.exe -- --verbose
```

Running the browser executable from the project root saves initial, feedback,
confirmation and rejection screenshots for all four sizes in ignored
`test-results/`. Dune's test alias captures them inside its test working directory.
Generated assets, build outputs, dependency locks and browser caches stay out of Git.

## Project and TDD History

- `lib/` — username/password validation, HTTP server and embedded frontend assets.
- `bin/` — the public `app` executable.
- `web/` — HTML, CSS and JavaScript.
- `tests/` — Alcotest backend tests, prerequisite checks and OCaml Playwright tests.
- `tools/` — compiler reuse and browser setup scripts.
- `starter_files/` — preserved reference materials, excluded from Dune builds.

Issue #1 was implemented from Explorer's issue handoff in separate failing RED
and passing GREEN commits, cycles `TDD-91` through `TDD-100`. Previous history is
preserved. Show the complete ordered history with:

```sh
git log --oneline --reverse
```
