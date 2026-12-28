let check_cases predicate cases =
  List.iter (fun (value, expected) ->
    Alcotest.(check bool) (Printf.sprintf "%S" value) expected (predicate value)) cases

let username () = check_cases Registration.Validation.username_valid [
  "A", true; "z", true; "0", true; "Az09", true;
  "", false; " ", false; " A", false; "A ", false; "A B", false;
  "A\tB", false; "A\nB", false; "a_b", false; "a,b", false;
  "é", false; "用户", false; "a!", false]

let password () = check_cases Registration.Validation.password_valid [
  "Aa1!bc", true; "Aa1_bc", true; "Aa1+bc", true; "Aa1,bc", true;
  "Aa1~bc", true; "Aa1!😀x", true; "Aa1! x", true;
  "", false; "Aa1!b", false; "aa1!bc", false; "AA1!BC", false;
  "Aaa!bc", false; "Aa123b", false; "Aa1 bc", false;
  "Aa1\tbc", false; "Aa1😀bc", false; "Aa1—bc", false;
  "Aa1!😀", false; "Aa1!\255x", false; "Aa1!\192\175", false]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username;
  Alcotest.test_case "password complexity and character length" `Quick password]]
