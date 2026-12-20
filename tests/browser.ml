open Playwright

let initial_form () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  Expect.to_be_visible username;
  Expect.to_be_visible password;
  Expect.to_have_value "" username;
  Expect.to_have_value "" password;
  Alcotest.(check (option string)) "password masked" (Some "password")
    (Locator.get_attribute "type" password);
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Expect.to_be_disabled register;
  Alcotest.(check (option string)) "submit button" (Some "submit")
    (Locator.get_attribute "type" register)

let field_guidance () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  let guidance field name expected =
    let id = Locator.get_attribute "aria-describedby" field in
    Alcotest.(check bool) (name ^ " has associated guidance") true
      (Option.fold ~none:false ~some:(fun value -> value <> "") id);
    let id = Option.get id in
    let description = Page.locator page ("[id=\"" ^ id ^ "\"]") in
    Expect.to_be_visible description;
    List.iter
      (fun text -> Expect.to_contain_text text description)
      expected;
    Alcotest.(check bool) (name ^ " is required") true
      (Option.is_some (Locator.get_attribute "required" field));
    id
  in
  let username_id = guidance username "Username"
      [ "Required"; "ASCII letters and digits only" ] in
  let password_id = guidance password "Password"
      [ "At least 6 characters"; "uppercase ASCII letter";
        "lowercase ASCII letter"; "digit"; "special ASCII punctuation" ] in
  Alcotest.(check bool) "fields have their own guidance" true
    (username_id <> password_id)

let password_visibility () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let password = Page.get_by_label ~exact:true page "Password" in
  Locator.fill "Secret1!" password;
  Alcotest.(check (option string)) "initially masked" (Some "password")
    (Locator.get_attribute "type" password);
  let show = Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Expect.to_be_visible show;
  Alcotest.(check (option string)) "toggle is not submit" (Some "button")
    (Locator.get_attribute "type" show);
  Locator.click show;
  Alcotest.(check (option string)) "password revealed" (Some "text")
    (Locator.get_attribute "type" password);
  Expect.to_have_value "Secret1!" password;
  let hide = Page.get_by_role page `Button ~name:"Hide password" ~exact:true in
  Expect.to_be_visible hide;
  Locator.press "Enter" hide;
  Alcotest.(check (option string)) "password masked again" (Some "password")
    (Locator.get_attribute "type" password);
  Expect.to_have_value "Secret1!" password;
  Expect.to_be_visible (Page.get_by_role page `Button ~name:"Show password" ~exact:true)

let register_validation () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Alice123" username;
  Expect.to_be_disabled register;
  Locator.fill "" username;
  Locator.fill "Aa1!bc" password;
  Expect.to_be_disabled register;
  Locator.fill "Alice123" username;
  Expect.to_be_enabled register;
  let form = Page.locator page "form" in
  Alcotest.(check (option string)) "POST form" (Some "post")
    (Locator.get_attribute "method" form);
  Alcotest.(check (option string)) "registration endpoint" (Some "/register")
    (Locator.get_attribute "action" form);
  List.iter
    (fun invalid ->
      Locator.fill invalid username;
      Expect.to_be_disabled register;
      Locator.fill "Alice123" username;
      Expect.to_be_enabled register)
    [ ""; "Alice Smith"; "Alice_123"; "Al\195\175ce" ];
  List.iter
    (fun invalid ->
      Locator.fill invalid password;
      Expect.to_be_disabled register;
      Locator.fill "Aa1!bc" password;
      Expect.to_be_enabled register)
    [ ""; "Aa1!b"; "aa1!bc"; "AA1!BC"; "AaB!bc"; "Aa12bc";
      "Aa1 bc"; "Aa1\226\128\148bc"; "Aa1!\195\169" ];
  List.iter
    (fun valid ->
      Locator.fill valid password;
      Expect.to_be_enabled register)
    [ "Aa1_bc"; "Aa1~bc"; "Aa1! b"; "Aa1!\195\169\195\169" ];
  List.iter
    (fun valid -> Locator.fill valid username; Expect.to_be_enabled register)
    [ "AZaz"; "012345" ]

let successful_registration () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  Locator.fill "Alice123" (Page.get_by_label ~exact:true page "Username");
  Locator.fill "Aa1@bc" (Page.get_by_label ~exact:true page "Password");
  Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful")

let () =
  let _, argv = Browser_test_support.Browser_config.current () in
  Alcotest.run ~argv "Browser"
    [ "registration",
      [ Alcotest.test_case "initial form" `Quick initial_form;
        Alcotest.test_case "associated field guidance" `Quick field_guidance;
        Alcotest.test_case "password visibility" `Quick password_visibility;
        Alcotest.test_case "registration validation" `Quick register_validation;
        Alcotest.test_case "successful registration" `Quick successful_registration ] ]
