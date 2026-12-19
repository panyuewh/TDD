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

let () = Alcotest.run "Backend" [
  "HTTP", [Alcotest.test_case "registration page" `Quick registration_page];
  "validation", [Alcotest.test_case "required ASCII username" `Quick usernames]
]
