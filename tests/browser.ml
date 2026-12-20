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

let () =
  let _, argv = Browser_test_support.Browser_config.current () in
  Alcotest.run ~argv "Browser"
    [ "registration", [ Alcotest.test_case "initial form" `Quick initial_form ] ]
