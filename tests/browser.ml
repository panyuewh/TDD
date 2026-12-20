open Playwright
let registration_page () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account")
let initial_form () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page "Password" in
  List.iter (fun field -> Expect.to_be_visible field;
    Expect.to_have_attribute "required" ~value:"" field;
    Expect.to_have_value "" field) [username; password];
  Expect.to_have_attribute "type" ~value:"password" password;
  let register = Page.get_by_role page `Button ~name:"Register" in
  Expect.to_be_visible register;
  Expect.to_have_attribute "type" ~value:"submit" register;
  Expect.to_be_disabled register;
  Expect.to_have_attribute "method" ~value:"post" (Page.locator page "form")
let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "Create Account heading" `Quick registration_page;
  Alcotest.test_case "initial accessible registration form" `Quick initial_form]]
