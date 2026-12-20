let request_body encoded test =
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
    ~body:(Cohttp_eio.Body.of_string encoded) uri in
  let body = Eio.Buf_read.(parse_exn take_all) body ~max_size:65536 in
  test response body

let request fields = request_body (Uri.encoded_of_query fields)

let valid_registration () =
  request ["username", ["Alice123"]; "password", ["Ab1!xy"]] @@ fun response body ->
  Alcotest.(check int) "successful POST" 200 (Http.Status.to_int (Http.Response.status response));
  Alcotest.(check bool) "HTML confirmation" true (String.starts_with ~prefix:"<!doctype html>" body);
  Alcotest.(check bool) "confirmation text" true (try ignore (Str.search_forward (Str.regexp_string "Registration successful") body 0); true with Not_found -> false);
  Alcotest.(check bool) "no submitted password" false (try ignore (Str.search_forward (Str.regexp_string "Ab1!xy") body 0); true with Not_found -> false)

let username_rules () =
  List.iter (fun username ->
    let fields = ["password", ["Ab1!xy"]] @ (match username with None -> [] | Some value -> ["username", [value]]) in
    request fields @@ fun response body ->
    Alcotest.(check int) "invalid username rejected" 400 (Http.Status.to_int (Http.Response.status response));
    Alcotest.(check bool) "no success on rejection" false (try ignore (Str.search_forward (Str.regexp_string "Registration successful") body 0); true with Not_found -> false)
  ) [Some "Alice Smith"; Some "Alice!"; Some "éclair"; Some ""; None];
  List.iter (fun username -> request ["username", [username]; "password", ["Ab1!xy"]] @@ fun response _ ->
    Alcotest.(check int) "ASCII username accepted" 200 (Http.Status.to_int (Http.Response.status response))
  ) ["7"; "aZ09"]

let password_rules () =
  List.iter (fun password ->
    let fields = ["username", ["Alice123"]] @ (match password with None -> [] | Some value -> ["password", [value]]) in
    request fields @@ fun response _ ->
    Alcotest.(check int) "invalid password rejected" 400 (Http.Status.to_int (Http.Response.status response))
  ) [None; Some ""; Some "Aa1!x"; Some "Aa1!😀"; Some "aa1!xx";
    Some "AA1!XX"; Some "Aab!xx"; Some "Aa1 xx"; Some "Aa1\txx"; Some "Aa1。xx"];
  List.iter (fun password -> request ["username", ["Alice123"]; "password", [password]] @@ fun response _ ->
    Alcotest.(check int) "valid password accepted" 200 (Http.Status.to_int (Http.Response.status response))
  ) ["Aa1!xy"; "Aa1!😀x"; "Aa1! x"; "Aa1,xy"];
  request_body "username=Alice123&password=Aa1,xy" @@ fun response _ ->
  Alcotest.(check int) "raw comma preserved" 200 (Http.Status.to_int (Http.Response.status response))

let () = Alcotest.run "Registration backend" ["registration", [
  Alcotest.test_case "valid POST confirmation" `Quick valid_registration;
  Alcotest.test_case "server username rules" `Quick username_rules;
  Alcotest.test_case "server password rules" `Quick password_rules]]
