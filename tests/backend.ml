let username () =
  List.iter (fun value -> Alcotest.(check bool) ("accept " ^ value) true
    (Registration.Validation.username_valid value)) ["A"; "9"; "Alice123"];
  List.iter (fun value -> Alcotest.(check bool) ("reject " ^ value) false
    (Registration.Validation.username_valid value))
    [""; " Alice"; "Alice "; "Ali ce"; "Ali\tce"; "Alice\n"; "alice_1"; "a!"; "é"; "用户"]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username]]
