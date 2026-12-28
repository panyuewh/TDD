let with_server f = Eio_main.run @@ fun env -> Eio.Switch.run @@ fun sw ->
  let socket = Eio.Net.listen env#net ~sw ~backlog:16
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, 0)) in
  let port = match Eio.Net.listening_addr socket with `Tcp (_, port) -> port | _ -> assert false in
  Eio.Fiber.fork_daemon ~sw (fun () -> let () = Registration.Server.run socket in `Stop_daemon);
  (* The listener is bound before the test can connect. *)
  f env sw (Printf.sprintf "http://127.0.0.1:%d" port)

let request env sw url ?(meth=`GET) ?(body="") () =
  let client = Cohttp_eio.Client.make ~https:None env#net in
  let response, flow = Cohttp_eio.Client.call client ~sw ~body:(Cohttp_eio.Body.of_string body)
    ~headers:(Http.Header.of_list ["content-type", "application/x-www-form-urlencoded"])
    meth (Uri.of_string url) in
  Http.Response.status response, Eio.Buf_read.(of_flow ~max_size:1000000 flow |> take_all)

let runtime () =
  let rec find directory =
    let cache = Filename.concat directory ".runtime/cache" in
    if Sys.file_exists cache then cache else
    let parent = Filename.dirname directory in
    if parent = directory then failwith "Browser runtime missing: run tools/setup-browser.sh" else find parent in
  let cache = find (Sys.getcwd ()) in
  Unix.putenv "PLAYWRIGHT_OCAML_DRIVER" (Filename.concat cache "ocaml-playwright/driver-1.65.0");
  Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright");
  Unix.putenv "NODE_USE_ENV_PROXY" "0"

let with_page ?(viewport=(1280,900)) f =
  runtime ();
  with_server @@ fun env sw url ->
  let status, _ = request env sw url () in
  if status <> `OK then failwith "Application readiness check failed";
  Playwright.run ~env @@ fun pw ->
  let headed = Sys.getenv_opt "REGISTRATION_HEADED" = Some "1" in
  let browser = Playwright.BrowserType.launch ~channel:"chromium" ~headless:(not headed)
    ~timeout:30000. (Playwright.chromium pw) in
  Fun.protect ~finally:(fun () -> Playwright.Browser.close browser) @@ fun () ->
  let context = Playwright.Browser.new_context ~viewport browser in
  Fun.protect ~finally:(fun () -> Playwright.BrowserContext.close context) @@ fun () ->
  let page = Playwright.BrowserContext.new_page context in
  Playwright.Page.set_default_timeout page 3000.;
  ignore (Playwright.Page.goto page url);
  f page url
