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
let () = Alcotest.run "Backend" ["validation", [
  Alcotest.test_case "required ASCII alphanumeric username" `Quick usernames;
  Alcotest.test_case "password length and all ASCII character requirements" `Quick passwords
]]
