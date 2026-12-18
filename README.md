# OCaml registration

A responsive registration page based on `wireframe.png`, served by OCaml with
Eio and cohttp-eio. The frontend uses HTML, CSS, and vanilla JavaScript.
The server and browser enforce the same username and password requirements.
Successful submissions show a confirmation; no accounts or passwords are stored.

## Prerequisites and installation

Use OCaml 5.2+, Dune 3.21+, and Node.js 20+ on Linux, with `curl`, `openssl`,
`tar`, and `unzip` available. OCaml packages are managed exclusively by Dune:

```sh
dune build @pkg-install
./tools/setup-browser.sh
```

The setup script downloads Playwright 1.65.0 and matching Chromium
158.0.8127.18 (revision 1254) through `socks5h://127.0.0.1:1080`, verifies the
driver's pinned SHA-512 checksum, and runs an OCaml test against real headless
Chromium. It uses the standard user caches outside Git. Node.js must already
be on `PATH`; the script rejects older versions.

On systems with ordinary HTTP proxy access, the binding's standard installer is
also available: `dune exec -- ocaml-playwright install chromium`. Its Node
downloader does not accept the local SOCKS URL, so use the supplied setup script
in this environment. Tests set `NODE_USE_ENV_PROXY=0` to prevent Node 24's generic
HTTP proxy handler from rejecting inherited SOCKS variables; browser tests use
only the local application. They explicitly launch the full Chromium binary
with `channel="chromium"` in headless mode.

Chromium also needs the usual Linux browser libraries. On a fresh system,
`dune exec -- ocaml-playwright install-deps chromium` can install them with
administrative privileges. Missing binaries or system libraries fail the
prerequisite test; browser tests are never skipped.

## Run

```sh
dune exec registration
```

Open http://127.0.0.1:5000. Press Ctrl+C to stop. A different local port is available
with `dune exec registration -- --port 5001`.

The server binds only to loopback. Dune embeds the HTML, CSS, and JavaScript in
the executable, so serving assets does not depend on the runtime directory.
`POST /register` accepts URL-encoded `username` and `password` fields, returning
JSON and HTTP 200 for success or HTTP 400 for invalid input.

## Verify

```sh
dune build
dune runtest --force
git log --oneline --reverse
```

All test actions pass `--verbose` to Alcotest. Backend tests cover validation,
ASCII punctuation, Unicode character length, bypassed submissions, and responses.
Browser tests are written in OCaml with the Playwright binding and Eio; they
exercise the actual cohttp-eio server in real Chromium, including registration,
error recovery, password visibility, accessibility, and mobile layout.
Each browser case binds an ephemeral application port before navigation,
starts the server in an Eio fiber, and closes the browser and stops the server
through protected cleanup even if an assertion fails.

The runtime smoke test verifies OCaml and real Chromium separately. Screenshots
are generated at `_build/default/tests/desktop.png` and
`_build/default/tests/mobile.png`. Build output, runtime downloads, screenshots,
and caches stay out of Git.

The original repository history is preserved. The OCaml implementation continues
its numbered RED/GREEN history at TDD-11. See `AGENTS.md` for the workflow and
`SPEC.md` for all required behavior.
