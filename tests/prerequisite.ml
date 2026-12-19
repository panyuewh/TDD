open Playwright
let headed, argv = Browser_test_support.Browser_config.current ()
let chromium () =
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Playwright.run ~env @@ fun pw ->
  let browser = BrowserType.launch ~channel:"chromium" ~headless:(not headed) (chromium pw) in
  Fun.protect ~finally:(fun () -> Browser.close browser) @@ fun () ->
  let page = BrowserContext.new_page (Browser.new_context browser) in
  Page.set_content page "<title>Prerequisites ready</title><h1>Chromium is running</h1>";
  Expect.to_have_title page "Prerequisites ready";
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Chromium is running");
  Printf.printf "Real %s Chromium %s verified\n%!"
    (if headed then "headed" else "headless") (Browser.version browser)
let () = Alcotest.run ~argv "Prerequisites" ["runtime", [Alcotest.test_case "OCaml and real Chromium" `Quick chromium]]
