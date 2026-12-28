open Playwright
let with_page = Test_support.Fixture.with_page
let loc page selector = Page.locator page selector
let initial () = with_page @@ fun page _ ->
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  List.iter (fun label -> Expect.to_be_visible (Page.get_by_label ~exact:true page label)) ["Username"; "Password"];
  List.iter (fun id -> Expect.to_have_attribute_present "required" (loc page id)) ["#username"; "#password"];
  Expect.to_have_attribute "name" ~value:"username" (loc page "#username");
  Expect.to_have_attribute "name" ~value:"password" (loc page "#password");
  Expect.to_have_attribute "type" ~value:"password" (loc page "#password");
  Expect.to_have_attribute "method" ~value:"post" (loc page "form");
  Expect.to_have_attribute "action" ~value:"/register" (loc page "form");
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register")

let guidance () = with_page @@ fun page _ ->
  Expect.to_have_attribute "aria-describedby" ~value:"username-hint username-feedback" (loc page "#username");
  Expect.to_have_attribute "aria-describedby" ~value:"password-hint password-rules" (loc page "#password");
  Expect.to_have_text "Only ASCII letters (A–Z, a–z) and numbers (0–9). No spaces." (loc page "#username-hint");
  Expect.to_have_texts ["At least 6 characters"; "One uppercase letter (A–Z)";
    "One lowercase letter (a–z)"; "One number (0–9)"; "One ASCII punctuation character, such as !, @ or #"]
    (loc page "#password-rules li .rule-label");
  Expect.to_have_text "Spaces and other whitespace do not count as punctuation." (loc page "#password-hint")

let visibility () = with_page @@ fun page url ->
  let password = loc page "#password" in
  Locator.fill "Aa1!bc" password;
  let toggle = Page.get_by_role page `Button ~name:"Show password" in
  Expect.to_have_attribute "type" ~value:"button" toggle;
  Locator.click toggle;
  Expect.to_have_attribute "type" ~value:"text" password;
  Expect.to_have_value "Aa1!bc" password;
  let hide = Page.get_by_role page `Button ~name:"Hide password" in
  Expect.to_have_attribute "aria-pressed" ~value:"true" hide;
  Locator.press "Enter" hide;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_have_value "Aa1!bc" password;
  Alcotest.(check string) "no submission" (url ^ "/") (Page.url page)

let () = Alcotest.run "Registration Chromium" ["form", [
  Alcotest.test_case "initial accessible form" `Quick initial;
  Alcotest.test_case "associated field requirements" `Quick guidance;
  Alcotest.test_case "password visibility preserves value" `Quick visibility]]
