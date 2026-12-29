let runtime () =
  Alcotest.(check bool) "compatible OCaml" true
    (Scanf.sscanf Sys.ocaml_version "%d.%d" (fun major minor -> major > 5 || major = 5 && minor >= 2));
  Printf.printf "OCaml %s verified\n%!" Sys.ocaml_version

let headed_browser () =
  let rec find_cache directory =
    let cache = Filename.concat directory ".runtime/cache" in
    if Sys.file_exists cache then Some cache
    else let parent = Filename.dirname directory in
      if parent = directory then None else find_cache parent
  in
  (match find_cache (Sys.getcwd ()) with
   | None -> failwith "Browser runtime missing: run tools/setup-browser.sh"
   | Some cache ->
       Unix.putenv "PLAYWRIGHT_OCAML_DRIVER" (Filename.concat cache "ocaml-playwright/driver-1.65.0");
       Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright"));
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Playwright.run ~env @@ fun pw ->
  let browser = Playwright.BrowserType.launch ~timeout:30000. ~channel:"chromium" ~headless:false (Playwright.chromium pw) in
  Fun.protect ~finally:(fun () -> Playwright.Browser.close browser) @@ fun () ->
  let context = Playwright.Browser.new_context browser in
  Fun.protect ~finally:(fun () -> Playwright.BrowserContext.close context) @@ fun () ->
  let page = Playwright.BrowserContext.new_page context in
  Playwright.Page.set_content page "<title>Ready</title><h1>Browser ready</h1>";
  Playwright.Expect.to_have_title page "Ready";
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_role page `Heading ~name:"Browser ready");
  Printf.printf "Real headed Chromium %s verified\n%!" (Playwright.Browser.version browser)

let () = Alcotest.run "Prerequisites" ["runtime", [
  Alcotest.test_case "OCaml" `Quick runtime;
  Alcotest.test_case "real headed Chromium" `Quick headed_browser]]
