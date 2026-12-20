let username_rules () =
  List.iter (fun value -> Alcotest.(check bool) value true
    (Registration_app.Validation.username value)) ["a"; "Z"; "7"; "Alice123"; "aZ09"];
  List.iter (fun value -> Alcotest.(check bool) value false
    (Registration_app.Validation.username value)) [""; "Alice Smith"; "Alice!"; "a_b"; "a\t"; "éclair"; "用户"]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username_rules]]
