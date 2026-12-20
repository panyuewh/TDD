let request fields test =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Eio.Net.listen env#net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, 0)) in
  let port = match Eio.Net.listening_addr socket with `Tcp (_, port) -> port | _ -> assert false in
  Eio.Fiber.first (fun () -> Registration_app.Server.run socket) @@ fun () ->
  Eio.Time.with_timeout_exn env#clock 10. @@ fun () ->
  let client = Cohttp_eio.Client.make ~https:None env#net in
  let uri = Uri.of_string (Printf.sprintf "http://127.0.0.1:%d/" port) in
  let response, body = Cohttp_eio.Client.post client ~sw
    ~headers:(Http.Header.of_list ["content-type", "application/x-www-form-urlencoded"])
    ~body:(Cohttp_eio.Body.of_string (Uri.encoded_of_query fields)) uri in
  let body = Eio.Buf_read.(parse_exn take_all) body ~max_size:65536 in
  test response body

let valid_registration () =
  request ["username", ["Alice123"]; "password", ["Ab1!xy"]] @@ fun response body ->
  Alcotest.(check int) "successful POST" 200 (Http.Status.to_int (Http.Response.status response));
  Alcotest.(check bool) "HTML confirmation" true (String.starts_with ~prefix:"<!doctype html>" body);
  Alcotest.(check bool) "confirmation text" true (try ignore (Str.search_forward (Str.regexp_string "Registration successful") body 0); true with Not_found -> false);
  Alcotest.(check bool) "no submitted password" false (try ignore (Str.search_forward (Str.regexp_string "Ab1!xy") body 0); true with Not_found -> false)

let () = Alcotest.run "Registration backend" ["registration", [
  Alcotest.test_case "valid POST confirmation" `Quick valid_registration]]
