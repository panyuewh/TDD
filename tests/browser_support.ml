let with_page test =
  let headed, _ = Browser_test_support.Browser_config.current () in
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw ~net:env#net ~port:0 in
  let port = match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port
    | `Unix _ -> failwith "Expected loopback TCP socket"
  in
  Eio.Fiber.first
    (fun () -> Registration_app.Server.serve socket)
    (fun () ->
      Playwright.run ~env @@ fun pw ->
      let browser = Playwright.BrowserType.launch ~channel:"chromium"
          ~headless:(not headed) (Playwright.chromium pw) in
      Fun.protect ~finally:(fun () -> Playwright.Browser.close browser) @@ fun () ->
      let context = Playwright.Browser.new_context browser in
      Fun.protect ~finally:(fun () -> Playwright.BrowserContext.close context) @@ fun () ->
      let page = Playwright.BrowserContext.new_page context in
      test page (Printf.sprintf "http://127.0.0.1:%d" port))
