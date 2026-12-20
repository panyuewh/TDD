let registration_page () =
  Browser_support.with_page @@ fun page ->
  Playwright.Expect.to_be_visible ~timeout:2000.
    (Playwright.Page.get_by_role page `Heading ~level:1 ~name:"Create Account" ~exact:true)

let initial_form () =
  Browser_support.with_page @@ fun page ->
  let username = Playwright.Page.get_by_label page "Username" ~exact:true in
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  Playwright.Expect.to_be_visible ~timeout:2000. username;
  Playwright.Expect.to_be_editable username;
  Playwright.Expect.to_be_visible password;
  Playwright.Expect.to_be_editable password;
  Playwright.Expect.to_have_attribute "type" ~value:"password" password;
  Playwright.Expect.to_be_disabled (Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true)

let field_guidance () =
  Browser_support.with_page @@ fun page ->
  let hint = "Only ASCII letters (A–Z, a–z) and digits (0–9). No spaces." in
  Playwright.Expect.to_be_visible ~timeout:2000. (Playwright.Page.get_by_text page hint ~exact:true);
  Playwright.Expect.to_have_accessible_description hint (Playwright.Page.get_by_label page "Username" ~exact:true);
  let requirements = ["At least 6 characters"; "One uppercase ASCII letter (A–Z)";
    "One lowercase ASCII letter (a–z)"; "One digit (0–9)";
    "One ASCII punctuation character, such as !, @ or # (whitespace does not count)"] in
  List.iter (fun requirement -> Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page requirement ~exact:true)) requirements;
  Playwright.Expect.to_have_accessible_description (String.concat " " requirements)
    (Playwright.Page.get_by_label page "Password" ~exact:true)

let password_visibility () =
  Browser_support.with_page @@ fun page ->
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  Playwright.Locator.fill "Ab1!xy" password;
  let show = Playwright.Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Playwright.Expect.to_be_visible ~timeout:2000. show;
  Playwright.Locator.click show;
  Playwright.Expect.to_have_attribute "type" ~value:"text" password;
  Playwright.Expect.to_have_value "Ab1!xy" password;
  Playwright.Locator.click (Playwright.Page.get_by_role page `Button ~name:"Hide password" ~exact:true);
  Playwright.Expect.to_have_attribute "type" ~value:"password" password;
  Playwright.Expect.to_have_value "Ab1!xy" password;
  Playwright.Expect.to_be_visible show

let live_register_state () =
  Browser_support.with_page @@ fun page ->
  let username = Playwright.Page.get_by_label page "Username" ~exact:true in
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  let register = Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Playwright.Locator.fill "Alice123" username;
  Playwright.Locator.fill "Aa1!xy" password;
  Playwright.Expect.to_be_enabled ~timeout:2000. register;
  List.iter (fun value ->
    Playwright.Locator.fill value username;
    Playwright.Expect.to_be_disabled register;
    Playwright.Locator.fill "Alice123" username;
    Playwright.Expect.to_be_enabled register) [""; "Alice Smith"; "Alice!"; "éclair"];
  List.iter (fun value ->
    Playwright.Locator.fill value password;
    Playwright.Expect.to_be_disabled register;
    Playwright.Locator.fill "Aa1!xy" password;
    Playwright.Expect.to_be_enabled register)
    [""; "Aa1!x"; "Aa1!😀"; "aa1!xx"; "AA1!XX"; "Aab!xx"; "Aa1 xx"; "Aa1。xx"];
  List.iter (fun value -> Playwright.Locator.fill value password; Playwright.Expect.to_be_enabled register)
    ["Aa1!😀x"; "Aa1! x"; "Aa1,xy"]

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "registration heading" `Quick registration_page;
  Alcotest.test_case "accessible initial form" `Quick initial_form;
  Alcotest.test_case "accessible field guidance" `Quick field_guidance;
  Alcotest.test_case "password visibility preserves value" `Quick password_visibility;
  Alcotest.test_case "live register state" `Quick live_register_state]]
