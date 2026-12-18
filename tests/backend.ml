open Registration_app
let check = Alcotest.(check bool)
let usernames () =
  List.iter (fun value -> check ("accept " ^ value) true (Validation.username value))
    ["Alice"; "A1"; "0123"; "zZ09"];
  List.iter (fun value -> check ("reject " ^ value) false (Validation.username value))
    [""; "Alice Bob"; " alice"; "alice "; "a_b"; "a-b"; "a!"; "é"; "用户"; "a\n"; "a\t"; "a\000"]
let passwords () =
  List.iter (fun value -> check ("accept " ^ value) true (Validation.password value))
    ["Aa1!aa"; "Abc12@"; "Aa1! a"; "Aa1!éa"];
  List.iter (fun value -> check ("reject " ^ value) false (Validation.password value))
    [""; "Aa1!a"; "aaaa1!"; "AAAA1!"; "Aaaaa!"; "Aaaaa1";
     "Aa1   "; "Aa1\t\r\n"; "Aa1ééé"; "Aa1💡ab"; "Aa1!é"; "Aa1\127ab"];
  for code = 0 to 127 do
    let c = Char.chr code in
    let punctuation = (code >= 33 && code <= 47) || (code >= 58 && code <= 64)
      || (code >= 91 && code <= 96) || (code >= 123 && code <= 126) in
    check (Printf.sprintf "ASCII %d special character" code) punctuation
      (Validation.password ("Aabc1" ^ String.make 1 c))
  done
let submissions () =
  let post body expected message =
    let status, content_type, response = Http_app.handle ~meth:`POST ~path:"/register" ~body in
    Alcotest.(check int) "HTTP status" expected (Cohttp.Code.code_of_status status);
    Alcotest.(check string) "JSON content type" "application/json; charset=utf-8" content_type;
    check "helpful response" true (String.length response > 0 &&
      try ignore (Str.search_forward (Str.regexp_string message) response 0); true with Not_found -> false);
    check "never returns submitted password" false
      (try ignore (Str.search_forward (Str.regexp_string "Aa1!aa") response 0); true with Not_found -> false)
  in
  post "username=Alice1&password=Aa1%21aa" 200 "Registration successful";
  List.iter (fun body -> post body 400 "Username")
    ["password=Aa1%21aa"; "username=&password=Aa1%21aa";
     "username=Alice+Bob&password=Aa1%21aa"; "username=%C3%A9&password=Aa1%21aa";
     "username=Alice&username=Bob&password=Aa1%21aa"];
  List.iter (fun body -> post body 400 "Password")
    ["username=Alice"; "username=Alice&password="; "username=Alice&password=Aa1+++";
     "username=Alice&password=Aa1%21a"; "username=Alice&password=aaaa1%21";
     "username=Alice&password=AAAA1%21"; "username=Alice&password=Aaaaa%21";
     "username=Alice&password=Aaaaa1"]
let () = Alcotest.run "Backend" ["validation", [
  Alcotest.test_case "required ASCII alphanumeric username" `Quick usernames;
  Alcotest.test_case "password length and all ASCII character requirements" `Quick passwords
]; "HTTP", [Alcotest.test_case "server rejects bypassed validation and confirms valid registration" `Quick submissions]]
