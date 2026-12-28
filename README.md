# OCaml Registration

A responsive registration form built with OCaml, Eio, and cohttp-eio, plus HTML,
CSS, and minimal vanilla JavaScript. Its layout follows `wireframe.png`.

Usernames require ASCII letters and numbers only. Passwords require at least
six characters, including an ASCII uppercase letter, lowercase letter, number,
and punctuation character. Whitespace does not count as punctuation. The browser
updates field feedback and enables Register only when both fields are valid.
The server independently validates every submission and returns a confirmation
or a helpful rejection page. Credentials are never stored or shown in responses.
This demonstration has no database, account persistence, or login system.

## Requirements and Setup

Use OCaml 5.2+, Dune 3.21+, Node.js 20+, and a Linux display for the headed
Chromium prerequisite test. This checkout reuses the installed OCaml 5.5.2
compiler; no compiler download or compilation is required.

```sh
ALL_PROXY=socks5h://127.0.0.1:1080 \
HTTPS_PROXY=socks5h://127.0.0.1:1080 \
HTTP_PROXY=socks5h://127.0.0.1:1080 dune build @pkg-install
./tools/setup-browser.sh
```

Dependencies are declared in `dune-project` and installed through Dune's
integrated package manager enabled in `dune-workspace`. The local compiler pin
runs the installed compiler's `share/ocaml/clone` script. A different compatible
compiler installation needs a matching version in the pin and
`tools/system-compiler/reuse.sh`, plus that clone script.

The setup script checks Node, reuses cached Playwright driver 1.65.0 and Chromium
158.0.8127.18 (revision 1254), or downloads missing copies through the SOCKS proxy.
It then runs an OCaml Alcotest check and a real **headed** Chromium session.
Missing prerequisites fail the test suite. On a server without a display, use:

```sh
xvfb-run -a ./tools/setup-browser.sh
```

## Launch

```sh
dune exec app
```

Open http://127.0.0.1:5000. Press Ctrl+C to stop the application.

## Tests

Build and run the entire suite, with verbose Alcotest results:

```sh
dune build --display verbose
dune runtest --force --display verbose
```

The forced suite runs backend validation and direct HTTP tests, a real headed
Chromium prerequisite session, and registration browser tests in real Chromium.
Browser tests start an Eio/cohttp-eio server on an ephemeral loopback port, check
HTTP readiness, and close their browser/context/server even on failure. They
cover labels, guidance, password visibility, eligibility, feedback, bypassed
validation, confirmation, keyboard focus, touch targets, and four viewport sizes.

Use `xvfb-run -a dune runtest --force --display verbose` without a desktop display.
To watch the registration browser tests as well:

```sh
REGISTRATION_HEADED=1 dune runtest --force --display verbose
```

Individual verbose runners:

```sh
dune exec tests/backend.exe -- --verbose
dune exec tests/prerequisite.exe -- --verbose
dune exec tests/browser.exe -- --verbose
```

Running the browser executable from the project root saves initial, feedback,
and confirmation screenshots for desktop, wireframe, mobile, and narrow mobile
sizes in ignored `test-results/`. Dune's forced suite also captures screenshots
inside its temporary test sandbox. Build artifacts, browser runtimes, and test
outputs stay out of Git.

## Project and TDD History

- `lib/` — validation, Eio HTTP handlers, and generated embedded frontend assets.
- `bin/` — the `app` executable.
- `web/` — HTML template, CSS, and JavaScript.
- `tests/` — Alcotest backend tests and OCaml Playwright browser tests.
- `tools/` — compiler reuse and browser prerequisite setup.
- `starter_files/` — preserved reference materials, excluded from Dune builds.

Development follows `AGENTS.md`: Explorer plans, Worker implements one small
feature at a time with separate failing RED and passing GREEN commits, and
Reviewer reviews completed work. All previous history is preserved; this build
adds cycles `TDD-81` through `TDD-90`.

Show the complete ordered history:

```sh
git log --oneline --reverse
```
