open Registration_app

let usernames () =
  List.iter (fun value ->
    Alcotest.(check bool) ("accept ASCII username " ^ value) true (Validation.username value))
    ["Alice1"; "a"; "Z"; "0"; "0123456789"; "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"];
  List.iter (fun value ->
    Alcotest.(check bool) ("reject username " ^ String.escaped value) false (Validation.username value))
    [""; "Alice Bob"; " Alice"; "Alice "; "a\t"; "a\n"; "a\r";
     "a_b"; "a-b"; "a!"; "a@"; "é"; "用户"; "１２３"; "١٢٣"; "a\000"]

let registration_page () =
  let status, content_type, body = Http_app.handle ~meth:`GET ~path:"/" ~body:"" in
  Alcotest.(check int) "registration page HTTP status" 200 (Cohttp.Code.code_of_status status);
  Alcotest.(check string) "HTML content type" "text/html; charset=utf-8" content_type;
  let has_title =
    try ignore (Str.search_forward (Str.regexp_string "<title>Create account</title>") body 0); true
    with Not_found -> false in
  Alcotest.(check bool) "registration page title" true has_title

let passwords () =
  List.iter (fun value ->
    Alcotest.(check bool) ("accept password " ^ String.escaped value) true (Validation.password value))
    ["Aa1!aa"; "Aa1!😀x"; "Aa1!éa"; "Aa1! x"; "Aa1!\tx"];
  String.iter (fun c ->
    Alcotest.(check bool) (Printf.sprintf "accept ASCII punctuation %C" c) true
      (Validation.password ("Aabc1" ^ String.make 1 c)))
    "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~";
  List.iter (fun value ->
    Alcotest.(check bool) ("reject password " ^ String.escaped value) false (Validation.password value))
    [""; "Aa1!a"; "Aa1!😀"; "aaaa1!"; "AAAA1!"; "Aaaaa!"; "Aaaaa1";
     "Aa1   "; "Aa1\t\r\n"; "Aa1ééé"; "Aa1😀xx"; "Aa1\127ab";
     "Äaa1!a"; "AÄ1!ÄÄ"; "Aaa!١a"]

let submissions () =
  let post body expected message =
    let status, content_type, response = Http_app.handle ~meth:`POST ~path:"/register" ~body in
    Alcotest.(check int) "registration HTTP status" expected (Cohttp.Code.code_of_status status);
    Alcotest.(check string) "JSON content type" "application/json; charset=utf-8" content_type;
    let has_message =
      try ignore (Str.search_forward (Str.regexp_string message) response 0); true
      with Not_found -> false in
    Alcotest.(check bool) "helpful registration response" true has_message
  in
  List.iter (fun body -> post body 200 "Registration successful.")
    ["username=Alice1&password=Aa1%21aa";
     "username=Alice2&password=Aa1%21%F0%9F%98%80x";
     "username=0&password=Aa1%21+x"];
  List.iter (fun body -> post body 400 "Username")
    [""; "password=Aa1%21aa"; "username=&password=Aa1%21aa";
     "username=Alice+Bob&password=Aa1%21aa";
     "username=Alice_Bob&password=Aa1%21aa";
     "username=%C3%A9&password=Aa1%21aa"];
  List.iter (fun body -> post body 400 "Password")
    ["username=Alice1"; "username=Alice1&password=";
     "username=Alice1&password=Aa1%21a";
     "username=Alice1&password=Aa1%21%F0%9F%98%80";
     "username=Alice1&password=aaaa1%21";
     "username=Alice1&password=AAAA1%21";
     "username=Alice1&password=Aaaaa%21";
     "username=Alice1&password=Aaaaa1";
     "username=Alice1&password=Aa1+++";
     "username=Alice1&password=Aa1%C3%A9%C3%A9%C3%A9"]

let () = Alcotest.run "Backend" [
  "HTTP", [
    Alcotest.test_case "registration page" `Quick registration_page;
    Alcotest.test_case "server submission validation and confirmation" `Quick submissions
  ];
  "validation", [
    Alcotest.test_case "required ASCII username" `Quick usernames;
    Alcotest.test_case "password length and ASCII requirements" `Quick passwords
  ]
]
