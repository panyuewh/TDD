let username_rules () =
  List.iter (fun value -> Alcotest.(check bool) value true
    (Registration_app.Validation.username value)) ["a"; "Z"; "7"; "Alice123"; "aZ09"];
  List.iter (fun value -> Alcotest.(check bool) value false
    (Registration_app.Validation.username value)) [""; "Alice Smith"; "Alice!"; "a_b"; "a\t"; "éclair"; "用户"]

let password_rules () =
  List.iter (fun value -> Alcotest.(check bool) value true
    (Registration_app.Validation.password value))
    ["Aa1!xy"; "Aa1!éé"; "Aa1! x"; "Aa1,xy"];
  List.iter (fun value -> Alcotest.(check bool) value false
    (Registration_app.Validation.password value))
    [""; "Aa1!x"; "Aa1!é"; "aa1!xx"; "AA1!XX"; "Aab!xx";
     "Aa1 xx"; "Aa1\txx"; "Aa1\nxx"; "Aa1。xx"; "Aa1😀xx"];
  for code = 33 to 126 do
    let punctuation = (code <= 47) || (code >= 58 && code <= 64)
      || (code >= 91 && code <= 96) || code >= 123 in
    let value = "Aa1" ^ String.make 1 (Char.chr code) ^ "xx" in
    Alcotest.(check bool) value punctuation (Registration_app.Validation.password value)
  done

let request_body encoded test =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Eio.Net.listen env#net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, 0)) in
  let port = match Eio.Net.listening_addr socket with `Tcp (_, port) -> port | _ -> assert false in
  Eio.Fiber.first (fun () -> Registration_app.Server.run socket) @@ fun () ->
  Eio.Time.with_timeout_exn env#clock 10. @@ fun () ->
  let client = Cohttp_eio.Client.make ~https:None env#net in
  let response, body = Cohttp_eio.Client.post client ~sw
    ~headers:(Http.Header.of_list ["content-type", "application/x-www-form-urlencoded"])
    ~body:(Cohttp_eio.Body.of_string encoded)
    (Uri.of_string (Printf.sprintf "http://127.0.0.1:%d/" port)) in
  let body = Eio.Buf_read.(parse_exn take_all) body ~max_size:65536 in
  test response body

let contains text value =
  try ignore (Str.search_forward (Str.regexp_string text) value 0); true with Not_found -> false

let rejected_submissions () =
  List.iter (fun fields -> request_body (Uri.encoded_of_query fields) @@ fun response body ->
    Alcotest.(check int) "invalid POST rejected" 400 (Http.Status.to_int (Http.Response.status response));
    Alcotest.(check bool) "HTML feedback" true (contains "<!doctype html>" body);
    Alcotest.(check bool) "clear feedback" true (contains "Check your details" body);
    Alcotest.(check bool) "retry link" true (contains "Try again" body);
    Alcotest.(check bool) "password never echoed" false (contains "Aa1!xy" body))
    [[]; ["password", ["Aa1!xy"]]; ["username", ["Alice123"]];
     ["username", ["Alice Smith"]; "password", ["Aa1!xy"]];
     ["username", ["Alice123"]; "password", ["Aa1 xx"]];
     ["username", ["Alice123"]; "password", ["Aa1!x"]]]

let successful_submissions () =
  List.iter (fun password ->
    request_body (Uri.encoded_of_query ["username", ["Alice123"]; "password", [password]]) @@ fun response body ->
    Alcotest.(check int) "successful POST" 200 (Http.Status.to_int (Http.Response.status response));
    Alcotest.(check bool) "confirmation" true (contains "Registration successful" body);
    Alcotest.(check bool) "password never echoed" false (contains password body))
    ["Aa1+xy"; "Aa1,xy"; "Aa1&xy"]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username_rules;
  Alcotest.test_case "password requirements and scalar length" `Quick password_rules;
  Alcotest.test_case "malformed UTF-8 rejected" `Quick (fun () ->
    List.iter (fun value -> Alcotest.(check bool) "invalid UTF-8" false
      (Registration_app.Validation.password value)) ["Aa1!x\255"; "Aa1!x\192\175"])];
  "http", [Alcotest.test_case "reject bypassed invalid submissions" `Quick rejected_submissions;
    Alcotest.test_case "oversized forms return response" `Quick (fun () ->
      request_body ("username=" ^ String.make 70000 'a') @@ fun response _ ->
      Alcotest.(check int) "oversized POST rejected" 413 (Http.Status.to_int (Http.Response.status response)));
    Alcotest.test_case "valid encoded submissions" `Quick successful_submissions]]
