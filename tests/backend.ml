let username_rules () =
  List.iter (fun value -> Alcotest.(check bool) value true
    (Registration_app.Validation.username value)) ["a"; "Z"; "7"; "Alice123"; "aZ09"];
  List.iter (fun value -> Alcotest.(check bool) value false
    (Registration_app.Validation.username value)) [""; "Alice Smith"; "Alice!"; "a_b"; "a\t"; "éclair"; "用户"]

let password_rules () =
  List.iter (fun value -> Alcotest.(check bool) value true
    (Registration_app.Validation.password value))
    ["Aa1!xy"; "Aa1!éé"; "Aa1! x"; "Aa1,xy"];
  List.iter (fun value -> Alcotest.(check bool) value false
    (Registration_app.Validation.password value))
    [""; "Aa1!x"; "Aa1!é"; "aa1!xx"; "AA1!XX"; "Aab!xx";
     "Aa1 xx"; "Aa1\txx"; "Aa1\nxx"; "Aa1。xx"; "Aa1😀xx"];
  for code = 33 to 126 do
    let punctuation = (code <= 47) || (code >= 58 && code <= 64)
      || (code >= 91 && code <= 96) || code >= 123 in
    let value = "Aa1" ^ String.make 1 (Char.chr code) ^ "xx" in
    Alcotest.(check bool) value punctuation (Registration_app.Validation.password value)
  done

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username_rules;
  Alcotest.test_case "password requirements and scalar length" `Quick password_rules;
  Alcotest.test_case "malformed UTF-8 rejected" `Quick (fun () ->
    List.iter (fun value -> Alcotest.(check bool) "invalid UTF-8" false
      (Registration_app.Validation.password value)) ["Aa1!x\255"; "Aa1!x\192\175"])]]
