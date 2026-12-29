let username () =
  List.iter (fun value -> Alcotest.(check bool) ("accept " ^ value) true
    (Registration.Validation.username_valid value)) ["A"; "9"; "Alice123"];
  List.iter (fun value -> Alcotest.(check bool) ("reject " ^ value) false
    (Registration.Validation.username_valid value))
    [""; " Alice"; "Alice "; "Ali ce"; "Ali\tce"; "Alice\n"; "alice_1"; "a!"; "é"; "用户"]

let password () =
  List.iter (fun value -> Alcotest.(check bool) ("accept " ^ value) true
    (Registration.Validation.password_valid value))
    ["Aa1!xx"; "Aa1+xx"; "Aa1,xx"; "Aa1_xx"; "Aa1~xx"; "Aa1! x"; "Aa1!😀x"];
  List.iter (fun value -> Alcotest.(check bool) ("reject " ^ value) false
    (Registration.Validation.password_valid value))
    [""; "Aa1!x"; "aa1!xx"; "AA1!XX"; "Aaa!xx"; "Aa1234";
     "Aa1 xx"; "Aa1\txx"; "Aa1\nxx"; "Aa1€xx"; "Aa1😀xx"; "Aa1!😀";
     "Aa1!\255xx"; "Aa1!\192\175"; "Aa1!\237\160\128"]

let page () = Fixture.with_server @@ fun env sw url ->
  let status, body = Fixture.request env sw url () in
  Alcotest.(check bool) "HTTP 200" true (status = `OK);
  Alcotest.(check bool) "form served" true
    (try ignore (Str.search_forward (Str.regexp_string "Create Account") body 0); true with Not_found -> false)

let contains text body =
  try ignore (Str.search_forward (Str.regexp_string text) body 0); true with Not_found -> false

let rejection () = Fixture.with_server @@ fun env sw url ->
  let cases = [
    "", "Username";
    "password=Aa1!xx", "Username";
    "username=Alice", "Password";
    "username=&password=", "Username";
    "username=bad+name&password=Aa1!xx", "Username";
    "username=Alice_1&password=Aa1!xx", "Username";
    "username=%C3%A9&password=Aa1!xx", "Username";
    "username=Alice%0A&password=Aa1!xx", "Username";
    "username=Alice&password=", "Password";
    "username=Alice&password=Aa1!x", "Password";
    "username=Alice&password=aa1!xx", "Password";
    "username=Alice&password=AA1!XX", "Password";
    "username=Alice&password=Aaa!xx", "Password";
    "username=Alice&password=Aa1234", "Password";
    "username=Alice&password=Aa1+xx", "Password";
    "username=Alice&password=Aa1%E2%82%ACxx", "Password";
    "username=Alice&password=Aa1!%F0%9F%98%80", "Password";
    "username=Alice&password=Aa1!%FFxx", "Password";
    "username=Alice&username=Bob&password=Aa1!xx", "once";
    "username=Alice&password=Aa1!xx&password=Aa1!yy", "once";
    "username=Alice%26password%3DAa1!xx", "Username";
  ] in
  List.iteri (fun index (body, problem) ->
    let status, response = Fixture.request env sw (url ^ "/register") ~meth:`POST ~body () in
    Alcotest.(check bool) (Printf.sprintf "case %d HTTP 400" index) true (status = `Bad_request);
    Alcotest.(check bool) "helpful problem" true (contains problem response);
    Alcotest.(check bool) "no confirmation" false (contains "Registration successful" response);
    Alcotest.(check bool) "no password reflection" false (contains "Aa1!" response);
    Alcotest.(check bool) "no username reflection" false (contains "Alice" response);
    Alcotest.(check bool) "retry link" true (contains "href=\"/\"" response)) cases;
  let status, _ = Fixture.request env sw url () in
  Alcotest.(check bool) "server still available" true (status = `OK)

let confirmation () = Fixture.with_server @@ fun env sw url ->
  List.iter (fun (password, encoded) ->
    let body = "username=Alice123&password=" ^ encoded in
    let status, response = Fixture.request env sw (url ^ "/register") ~meth:`POST ~body () in
    Alcotest.(check bool) "valid HTTP 200" true (status = `OK);
    Alcotest.(check bool) "clear confirmation" true (contains "Registration successful" response);
    Alcotest.(check bool) "no username reflection" false (contains "Alice123" response);
    Alcotest.(check bool) "no password reflection" false (contains password response))
    ["Aa1!xx", "Aa1%21xx"; "Aa1+xx", "Aa1%2Bxx";
     "Aa1&xx", "Aa1%26xx"; "Aa1=xx", "Aa1%3Dxx";
     "Aa1,xx", "Aa1%2Cxx"; "Aa1! x", "Aa1%21+x";
     "Aa1!😀x", "Aa1%21%F0%9F%98%80x"]

let () = Alcotest.run "Registration backend" ["http", [
  Alcotest.test_case "registration page" `Quick page;
  Alcotest.test_case "independent submission rejection" `Quick rejection;
  Alcotest.test_case "valid submission confirmation" `Quick confirmation]; "validation", [
  Alcotest.test_case "required ASCII username" `Quick username;
  Alcotest.test_case "password classes and character length" `Quick password]]
