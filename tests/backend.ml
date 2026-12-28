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

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username;
  Alcotest.test_case "password classes and character length" `Quick password]]
