let username_tests =
  [ "mixed ASCII letters and digits", "Alice123", true;
    "ASCII letters alone", "AZaz", true;
    "ASCII digits alone", "0123456789", true;
    "empty username", "", false;
    "space", "Alice Smith", false;
    "tab", "Alice\t123", false;
    "newline", "Alice\n123", false;
    "punctuation", "Alice_123", false;
    "accented letter", "Al\195\175ce", false;
    "non-ASCII digits", "\217\161\217\162", false ]
  |> List.map (fun (name, username, expected) ->
         Alcotest.test_case name `Quick (fun () ->
             Alcotest.(check bool) name expected
               (Registration_app.Validation.valid_username username)))

let password_tests =
  [ "six characters", "Aa1!bc", true;
    "longer password", "Password1!", true;
    "underscore punctuation", "Aa1_bc", true;
    "tilde punctuation", "Aa1~bc", true;
    "empty password", "", false;
    "five characters", "Aa1!b", false;
    "missing uppercase", "aa1!bc", false;
    "missing lowercase", "AA1!BC", false;
    "missing digit", "AaB!bc", false;
    "missing punctuation", "Aa12bc", false;
    "space is not punctuation", "Aa1 bc", false;
    "tab is not punctuation", "Aa1\tbc", false;
    "newline is not punctuation", "Aa1\nbc", false;
    "non-ASCII punctuation", "Aa1\226\128\148bc", false;
    "five Unicode characters", "Aa1!\195\169", false;
    "six Unicode characters", "Aa1!\195\169\195\169", true;
    "whitespace with punctuation", "Aa1! b", true ]
  |> List.map (fun (name, password, expected) ->
         Alcotest.test_case name `Quick (fun () ->
             Alcotest.(check bool) name expected
               (Registration_app.Validation.valid_password password)))

let registration_http_tests =
  [ "missing username", [ "password", "Aa1!bc" ], 400;
    "empty username", [ "username", ""; "password", "Aa1!bc" ], 400;
    "invalid username", [ "username", "Alice_123"; "password", "Aa1!bc" ], 400;
    "missing password", [ "username", "Alice123" ], 400;
    "empty password", [ "username", "Alice123"; "password", "" ], 400;
    "short password", [ "username", "Alice123"; "password", "Aa1!b" ], 400;
    "invalid password", [ "username", "Alice123"; "password", "aa1!bc" ], 400;
    "missing lowercase", [ "username", "Alice123"; "password", "AA1!BC" ], 400;
    "missing digit", [ "username", "Alice123"; "password", "AaB!bc" ], 400;
    "whitespace is not punctuation", [ "username", "Alice123"; "password", "Aa1 bc" ], 400;
    "valid percent-encoded punctuation", [ "username", "Alice123"; "password", "Aa1@bc" ], 200 ]
  |> List.map (fun (name, fields, expected_status) ->
         Alcotest.test_case name `Quick (fun () ->
             Eio_main.run @@ fun env ->
             Eio.Switch.run @@ fun sw ->
             let socket = Registration_app.Server.listen ~sw ~net:env#net ~port:0 in
             let port = match Eio.Net.listening_addr socket with
               | `Tcp (_, port) -> port | `Unix _ -> assert false in
             Eio.Fiber.first
               (fun () -> Registration_app.Server.serve socket)
               (fun () ->
                 let client = Cohttp_eio.Client.make ~https:None env#net in
                 let body = Uri.encoded_of_query
                     (List.map (fun (key, value) -> key, [ value ]) fields) in
                 let response, body = Cohttp_eio.Client.post client ~sw
                     ~headers:(Http.Header.of_list [ "content-type", "application/x-www-form-urlencoded" ])
                     ~body:(Cohttp_eio.Body.of_string body)
                     (Uri.of_string (Printf.sprintf "http://127.0.0.1:%d/register" port)) in
                 let text = Eio.Flow.read_all body in
                 Alcotest.(check int) "HTTP status" expected_status
                   (Http.Status.to_int (Http.Response.status response));
                 let contains needle =
                   let re = Str.regexp_string needle in
                   try ignore (Str.search_forward re text 0); true with Not_found -> false in
                 Alcotest.(check bool) "helpful result" true
                   (contains (if expected_status = 200 then "Registration successful" else "Please check your username and password"));
                 List.iter (fun (key, value) ->
                     if key = "password" && value <> "" then
                       Alcotest.(check bool) "password is not echoed" false (contains value)) fields)))

let () =
  Alcotest.run "Backend"
    [ "username", username_tests; "password", password_tests;
      "registration HTTP", registration_http_tests ]
