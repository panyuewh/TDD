(lang dune 3.21)
(name registration)
(generate_opam_files false)

; Reuse the installed compiler without downloading or rebuilding OCaml.
(pin
 (url "tools/system-compiler")
 (package (name ocaml-compiler) (version 5.5.2)))

; The registry's playwright 0.1.1 is unavailable, so use this fixed source revision.
(pin
 (url "git+https://github.com/dmytro-melno/ocaml-playwright.git#53ae1dcf4ea16e6f3980e8cab7baa9056612f662")
 (package (name playwright) (version 0.2.0)))

(package
 (name registration)
 (synopsis "OCaml registration backend with Eio and Playwright tests")
 (description
  "Eio and cohttp-eio backend with the existing HTML, CSS, and vanilla JavaScript frontend. Tests use Alcotest and the OCaml Playwright binding with real Chromium. Node.js and the binding's matching Playwright driver and browser binaries are runtime prerequisites.")
 (depends
  (ocaml (>= 5.2.0))
  (dune (>= 3.21))
  (eio (>= 1.0))
  eio_main
  cohttp-eio
  uri
  (alcotest :with-test)
  (playwright :with-test)))
