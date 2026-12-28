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

let page () = Fixture.with_server @@ fun env sw url ->
  let status, body = Fixture.request env sw url () in
  Alcotest.(check bool) "HTTP 200" true (status = `OK);
  Alcotest.(check bool) "form served" true
    (try ignore (Str.search_forward (Str.regexp_string "Create Account") body 0); true with Not_found -> false)

let () = Alcotest.run "Registration backend" ["http", [
  Alcotest.test_case "registration page" `Quick page]; "validation", [
  Alcotest.test_case "required ASCII username" `Quick username;
  Alcotest.test_case "password classes and character length" `Quick password]]
