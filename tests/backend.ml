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

let contains text fragment =
  let rec search offset = offset + String.length fragment <= String.length text
    && (String.sub text offset (String.length fragment) = fragment || search (offset + 1)) in
  search 0

let rejection () = Test_support.Fixture.with_server @@ fun env sw url ->
  List.iter (fun (body, field) ->
    let status, response = Test_support.Fixture.request env sw (url ^ "/register") ~meth:`POST ~body () in
    Alcotest.(check bool) "client error" true (status = `Bad_request);
    Alcotest.(check bool) "useful rejection" true (contains response field);
    Alcotest.(check bool) "no confirmation" false (contains response "Registration successful");
    Alcotest.(check bool) "no password reflected" false (contains response "Aa1!bc")) [
    "password=Aa1%21bc", "Username"; "username=&password=Aa1%21bc", "Username";
    "username=a_b&password=Aa1%21bc", "Username";
    "username=a%2Cb&password=Aa1%21bc", "Username";
    "username=a+b&password=Aa1%21bc", "Username";
    "username=a%2Bb&password=Aa1%21bc", "Username";
    "username=%C3%A9&password=Aa1%21bc", "Username";
    "username=A", "Password"; "username=A&password=", "Password";
    "username=A&password=Aa1%21b", "Password";
    "username=A&password=aa1%21bc", "Password";
    "username=A&password=AA1%21BC", "Password";
    "username=A&password=Aaa%21bc", "Password";
    "username=A&password=Aa1+bc", "Password";
    "username=A&password=Aa1%21%F0%9F%98%80", "Password";
    "username=A&password=Aa1%21%FFx", "Password";
    "username=A&username=B&password=Aa1%21bc", "fields";
    "username=A&password=Aa1%21bc&password=Aa1%21bc", "fields"]

let success () = Test_support.Fixture.with_server @@ fun env sw url ->
  List.iter (fun password ->
    let body = "username=Az09&password=" ^ password in
    let status, response = Test_support.Fixture.request env sw (url ^ "/register") ~meth:`POST ~body () in
    Alcotest.(check bool) "success status" true (status = `OK);
    Alcotest.(check bool) "confirmation" true (contains response "Registration successful");
    Alcotest.(check bool) "username not reflected" false (contains response "Az09");
    Alcotest.(check bool) "password not reflected" false (contains response "Aa1"))
    ["Aa1%21bc"; "Aa1%2Cbc"; "Aa1%2Bbc"; "Aa1%26bc"; "Aa1%3Dbc"; "Aa1%21%F0%9F%98%80x"]

let () = Alcotest.run "Registration backend" ["validation", [
  Alcotest.test_case "required ASCII username" `Quick username;
  Alcotest.test_case "password complexity and character length" `Quick password];
  "HTTP", [Alcotest.test_case "reject bypassed invalid submissions" `Quick rejection;
  Alcotest.test_case "valid registration confirmation and form decoding" `Quick success]]
