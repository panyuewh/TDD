open Playwright

let await_http env port =
  Eio.Time.with_timeout_exn env#clock 5. @@ fun () ->
  Eio.Switch.run @@ fun sw ->
  let flow = Eio.Net.connect ~sw env#net
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, port)) in
  Eio.Flow.copy_string
    "GET / HTTP/1.1\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n" flow;
  let reader = Eio.Buf_read.of_flow flow ~max_size:65_536 in
  let status = Eio.Buf_read.line reader in
  if not (String.starts_with ~prefix:"HTTP/" status) then
    failwith ("Application readiness returned an invalid HTTP response: " ^ status);
  ignore (Eio.Buf_read.take_all reader)

let with_page ~headed f () =
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw env#net 0 in
  let port = match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port
    | _ -> failwith "Expected a TCP application listener" in
  let stop, resolver = Eio.Promise.create () in
  Eio.Fiber.fork ~sw (fun () -> Registration_app.Server.run ~stop socket);
  Fun.protect ~finally:(fun () -> Eio.Promise.resolve resolver ()) @@ fun () ->
  await_http env port;
  Playwright.run ~env @@ fun pw ->
  Expect.set_default_timeout pw 3_000.;
  let browser = BrowserType.launch ~channel:"chromium" ~headless:(not headed) (chromium pw) in
  Fun.protect ~finally:(fun () -> Browser.close browser) @@ fun () ->
  let context = Browser.new_context browser ~viewport:(1280, 900) in
  let page = BrowserContext.new_page context in
  ignore (Page.goto page (Printf.sprintf "http://127.0.0.1:%d/" port));
  f page
