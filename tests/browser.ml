let initial_form () = Browser_support.with_page @@ fun page ->
  Playwright.Expect.to_be_visible ~timeout:2000.
    (Playwright.Page.get_by_role page `Heading ~level:1 ~name:"Create account" ~exact:true);
  let username = Playwright.Page.get_by_label page "Username" ~exact:true in
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  List.iter (fun field ->
    Playwright.Expect.to_be_visible field;
    Playwright.Expect.to_be_editable field;
    Playwright.Expect.to_have_attribute "required" ~value:"" field) [username; password];
  Playwright.Expect.to_have_attribute "type" ~value:"password" password;
  Playwright.Expect.to_be_disabled (Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true);
  List.iter (fun text -> Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page text ~exact:true))
    ["Letters (A–Z, a–z) and numbers (0–9) only."; "At least 6 characters";
     "One uppercase letter (A–Z)"; "One lowercase letter (a–z)";
     "One number (0–9)"; "One ASCII symbol (e.g. ! @ #), not a space."]

let password_visibility () = Browser_support.with_page @@ fun page ->
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  Playwright.Locator.fill "Aa1!xy" password;
  let show = Playwright.Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Playwright.Expect.to_be_visible ~timeout:2000. show;
  Playwright.Locator.click show;
  Playwright.Expect.to_have_attribute "type" ~value:"text" password;
  Playwright.Expect.to_have_value "Aa1!xy" password;
  Playwright.Locator.click (Playwright.Page.get_by_role page `Button ~name:"Hide password" ~exact:true);
  Playwright.Expect.to_have_attribute "type" ~value:"password" password;
  Playwright.Expect.to_have_value "Aa1!xy" password

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "accessible initial registration form" `Quick initial_form;
  Alcotest.test_case "password visibility preserves value" `Quick password_visibility]]
