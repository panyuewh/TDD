open Playwright

let initial () = Fixture.with_page @@ fun page _ ->
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page "Password" in
  Expect.to_have_attribute "name" ~value:"username" username;
  Expect.to_have_attribute "name" ~value:"password" password;
  Expect.to_have_attribute_present "required" username;
  Expect.to_have_attribute_present "required" password;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register");
  let form = Page.locator page "form" in
  Expect.to_have_attribute "method" ~value:"post" form;
  Expect.to_have_attribute "action" ~value:"/register" form

let () = Alcotest.run "Registration Chromium" ["form", [
  Alcotest.test_case "initial accessible form" `Quick initial]]
