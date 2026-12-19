open Registration_app

let registration_page () =
  let status, content_type, body = Http_app.handle ~meth:`GET ~path:"/" ~body:"" in
  Alcotest.(check int) "registration page HTTP status" 200 (Cohttp.Code.code_of_status status);
  Alcotest.(check string) "HTML content type" "text/html; charset=utf-8" content_type;
  let has_title =
    try ignore (Str.search_forward (Str.regexp_string "<title>Create account</title>") body 0); true
    with Not_found -> false in
  Alcotest.(check bool) "registration page title" true has_title

let () = Alcotest.run "Backend" [
  "HTTP", [Alcotest.test_case "registration page" `Quick registration_page]
]
