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

let guidance () = Fixture.with_page @@ fun page _ ->
  Expect.to_have_attribute "aria-describedby" ~value:"username-hint" (Page.get_by_label page "Username");
  Expect.to_contain_text "ASCII letters and numbers" (Page.locator page "#username-hint");
  Expect.to_contain_text "No spaces" (Page.locator page "#username-hint");
  Expect.to_have_attribute "aria-describedby" ~value:"password-hint password-rules" (Page.get_by_label page "Password");
  List.iter (fun text -> Expect.to_be_visible (Page.get_by_text page text))
    ["At least 6 characters"; "One uppercase letter (A–Z)"; "One lowercase letter (a–z)";
     "One number (0–9)"; "One ASCII punctuation character"];
  Expect.to_contain_text "!, @, #" (Page.locator page "#password-hint");
  Expect.to_contain_text "Whitespace does not count" (Page.locator page "#password-hint");
  Locator.fill "Aa1!xx" (Page.get_by_label page "Password");
  Expect.to_be_visible (Page.locator page "#password-rules")

let () = Alcotest.run "Registration Chromium" ["form", [
  Alcotest.test_case "initial accessible form" `Quick initial;
  Alcotest.test_case "associated readable requirements" `Quick guidance]]
