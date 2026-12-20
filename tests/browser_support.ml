let with_page test =
  let rec find_cache directory =
    let cache = Filename.concat directory ".runtime/cache" in
    if Sys.file_exists cache then Some cache
    else let parent = Filename.dirname directory in
      if parent = directory then None else find_cache parent
  in
  (match find_cache (Sys.getcwd ()) with
   | None -> ()
   | Some cache ->
       Unix.putenv "PLAYWRIGHT_OCAML_DRIVER" (Filename.concat cache "ocaml-playwright/driver-1.65.0");
       Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright"));
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Eio.Net.listen env#net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, 0)) in
  let port = match Eio.Net.listening_addr socket with `Tcp (_, port) -> port | _ -> assert false in
  Eio.Fiber.first (fun () -> Registration_app.Server.run socket) @@ fun () ->
  Eio.Time.with_timeout_exn env#clock 30. @@ fun () ->
  Playwright.run ~env @@ fun pw ->
  let headless = Sys.getenv_opt "REGISTRATION_HEADED" <> Some "1" in
  let browser = Playwright.BrowserType.launch ~timeout:15000. ~channel:"chromium" ~headless (Playwright.chromium pw) in
  Fun.protect ~finally:(fun () -> Playwright.Browser.close browser) @@ fun () ->
  let context = Playwright.Browser.new_context browser in
  let page = Playwright.BrowserContext.new_page context in
  ignore (Playwright.Page.goto ~timeout:10000. page (Printf.sprintf "http://127.0.0.1:%d" port));
  test page
