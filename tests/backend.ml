let check_cases predicate cases =
  List.iter (fun (value, expected) ->
    Alcotest.(check bool) (Printf.sprintf "%S" value) expected (predicate value)) cases

let username () = check_cases Registration.Validation.username_valid [
  "A", true; "z", true; "0", true; "Az09", true;
  "", false; " ", false; " A", false; "A ", false; "A B", false;
  "A\tB", false; "A\nB", false; "a_b", false; "a,b", false;
  "é", false; "用户", false; "a!", false]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username]]
