open Playwright
let headed, argv = Browser_test_support.Browser_config.current ()

let with_page f () =
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw env#net 0 in
  let port = match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port | _ -> failwith "Expected TCP listener" in
  let stop, resolver = Eio.Promise.create () in
  Eio.Fiber.fork ~sw (fun () -> Registration_app.Server.run ~stop socket);
  Fun.protect ~finally:(fun () -> Eio.Promise.resolve resolver ()) @@ fun () ->
  Playwright.run ~env @@ fun pw ->
  Expect.set_default_timeout pw 1500.;
  let browser = BrowserType.launch ~channel:"chromium" ~headless:(not headed) (chromium pw) in
  Fun.protect ~finally:(fun () -> Browser.close browser) @@ fun () ->
  let context = Browser.new_context browser in
  let page = BrowserContext.new_page context in
  ignore (Page.goto page (Printf.sprintf "http://127.0.0.1:%d/" port));
  f page

let registration_page page =
  Expect.to_have_title page "Create account";
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create account");
  Expect.to_be_visible (Page.get_by_label page "Username" ~exact:true);
  Expect.to_be_visible (Page.get_by_label page "Password" ~exact:true);
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register" ~exact:true)

let () = Alcotest.run ~argv "Browser (real Chromium)" ["registration", [
  Alcotest.test_case "labels and disabled default" `Quick (with_page registration_page)
]]
