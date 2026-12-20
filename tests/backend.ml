let with_submission ?raw fields test =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw ~net:env#net ~port:0 in
  let port = match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port | `Unix _ -> assert false in
  Eio.Fiber.first
    (fun () -> Registration_app.Server.serve socket)
    (fun () ->
      let client = Cohttp_eio.Client.make ~https:None env#net in
      let body = Option.value raw ~default:(Uri.encoded_of_query (List.map (fun (key, value) -> key, [value]) fields)) in
      let response, body = Cohttp_eio.Client.post client ~sw
          ~headers:(Http.Header.of_list ["content-type", "application/x-www-form-urlencoded"])
          ~body:(Cohttp_eio.Body.of_string body)
          (Uri.of_string (Printf.sprintf "http://127.0.0.1:%d/register" port)) in
      test (Http.Status.to_int (Http.Response.status response)) (Eio.Flow.read_all body))

let contains text needle =
  try ignore (Str.search_forward (Str.regexp_string needle) text 0); true
  with Not_found -> false

let username_tests =
  ["missing", None; "empty", Some ""; "space", Some "two words";
   "punctuation", Some "user_1"; "accent", Some "José";
   "non-ASCII digits", Some "١٢"; "tab", Some "user\t1"]
  |> List.map (fun (name, username) -> Alcotest.test_case name `Quick (fun () ->
    let fields = ["password", "Abcd1!"] @
      (match username with None -> [] | Some value -> ["username", value]) in
    with_submission fields @@ fun status text ->
    Alcotest.(check int) "rejected" 400 status;
    Alcotest.(check bool) "useful username error" true (contains text "Username")))

let raw_comma () =
  with_submission ~raw:"username=User,Name&password=Abcd1%21" [] @@ fun status text ->
  Alcotest.(check int) "literal comma rejected" 400 status;
  Alcotest.(check bool) "useful username error" true (contains text "Username")
let password_tests =
  ["missing", None; "empty", Some ""; "short", Some "Ab1!x";
   "Unicode five characters", Some "Ab1!😀";
   "missing uppercase", Some "abcd1!"; "missing lowercase", Some "ABCD1!";
   "missing digit", Some "Abcde!"; "missing punctuation", Some "Abcde1";
   "space", Some "Abcd1 "; "tab", Some "Abcd1\t";
   "non-ASCII punctuation", Some "Abcd1—"; "malformed UTF-8", Some "Abcd1!\255"]
  |> List.map (fun (name, password) -> Alcotest.test_case name `Quick (fun () ->
    let fields = ["username", "User42"] @
      (match password with None -> [] | Some value -> ["password", value]) in
    with_submission fields @@ fun status text ->
    Alcotest.(check int) "rejected" 400 status;
    Alcotest.(check bool) "useful password error" true (contains text "Password")))
let raw_plus () =
  with_submission ~raw:"username=User42&password=Abcd1+" [] @@ fun status text ->
  Alcotest.(check int) "plus decoded as space" 400 status;
  Alcotest.(check bool) "useful password error" true (contains text "Password")
let valid_tests =
  ["six character boundary", "User42", "Abcd1+";
   "Unicode and space", "123", "Ab1!é ";
   "Unicode six characters", "AZaz", "Ab1!éé"]
  |> List.map (fun (name, username, password) -> Alcotest.test_case name `Quick (fun () ->
    with_submission ["username", username; "password", password] @@ fun status text ->
    Alcotest.(check int) "accepted" 200 status;
    Alcotest.(check bool) "confirmation" true (contains text "Registration successful");
    Alcotest.(check bool) "password not echoed" false (contains text password)))
let () = Alcotest.run "Backend" ["invalid username HTTP", username_tests;
  "invalid password HTTP", password_tests; "valid registration", valid_tests;
  "raw form", [Alcotest.test_case "literal comma username" `Quick raw_comma;
    Alcotest.test_case "plus means space" `Quick raw_plus]]
