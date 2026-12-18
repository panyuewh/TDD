open Registration_app
let check = Alcotest.(check bool)
let usernames () =
  List.iter (fun value -> check ("accept " ^ value) true (Validation.username value))
    ["Alice"; "A1"; "0123"; "zZ09"];
  List.iter (fun value -> check ("reject " ^ value) false (Validation.username value))
    [""; "Alice Bob"; " alice"; "alice "; "a_b"; "a-b"; "a!"; "é"; "用户"; "a\n"; "a\t"; "a\000"]
let () = Alcotest.run "Backend" ["validation", [
  Alcotest.test_case "required ASCII alphanumeric username" `Quick usernames
]]
