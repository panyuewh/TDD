let runtime_cache () =
  let rec search dir =
    let candidate = Filename.concat dir ".runtime/cache" in
    if Sys.file_exists candidate then candidate
    else let parent = Filename.dirname dir in
      if parent = dir then failwith "Browser runtime cache is missing" else search parent
  in
  search (Sys.getcwd ())

let runtime () =
  Alcotest.(check bool) "compatible OCaml" true
    (Scanf.sscanf Sys.ocaml_version "%d.%d" (fun major minor -> major > 5 || major = 5 && minor >= 2));
  Printf.printf "OCaml %s verified\n%!" Sys.ocaml_version

let headed_browser () =
  let cache = runtime_cache () in
  Unix.putenv "XDG_CACHE_HOME" cache;
  Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright");
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Playwright.run ~env @@ fun pw ->
  let browser = Playwright.BrowserType.launch ~timeout:30000. ~channel:"chromium" ~headless:false (Playwright.chromium pw) in
  Fun.protect ~finally:(fun () -> Playwright.Browser.close browser) @@ fun () ->
  let context = Playwright.Browser.new_context browser in
  let page = Playwright.BrowserContext.new_page context in
  Playwright.Page.set_content page "<title>Ready</title><h1>Browser ready</h1>";
  Playwright.Expect.to_have_title page "Ready";
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_role page `Heading ~name:"Browser ready");
  Printf.printf "Real headed Chromium %s verified\n%!" (Playwright.Browser.version browser)

let () =
  let argv = Sys.argv |> Array.to_list |> List.filter (( <> ) "--headed") |> Array.of_list in
  Alcotest.run ~argv "Prerequisites" ["runtime", [
  Alcotest.test_case "OCaml" `Quick runtime;
  Alcotest.test_case "real headed Chromium" `Quick headed_browser]]
