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

let live_validation () = Browser_support.with_page @@ fun page ->
  let username = Playwright.Page.get_by_label page "Username" ~exact:true in
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  let register = Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Playwright.Locator.fill "Alice123" username;
  Playwright.Locator.fill "Aa1!xy" password;
  Playwright.Expect.to_be_enabled ~timeout:2000. register;
  for index = 0 to 4 do
    Playwright.Expect.to_have_attribute "data-valid" ~value:"true"
      (Playwright.Page.locator page (Printf.sprintf "#password-requirements li:nth-child(%d)" (index + 1)))
  done;
  List.iter (fun value ->
    Playwright.Locator.fill value username;
    Playwright.Expect.to_be_disabled register;
    Playwright.Expect.to_have_attribute "aria-invalid" ~value:"true" username;
    Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "Use only A–Z, a–z and 0–9. No spaces." ~exact:true);
    Playwright.Locator.fill "Alice123" username;
    Playwright.Expect.to_be_enabled register) [""; "Alice Smith"; "a_b"; "éclair"];
  List.iter (fun value ->
    Playwright.Locator.fill value password;
    Playwright.Expect.to_be_disabled register;
    Playwright.Locator.fill "Aa1!xy" password;
    Playwright.Expect.to_be_enabled register)
    [""; "Aa1!x"; "Aa1!é"; "aa1!xx"; "AA1!XX"; "Aab!xx"; "Aa1 xx"; "Aa1\txx"; "Aa1。xx"];
  Playwright.Locator.fill "Aa1!éé" password;
  Playwright.Expect.to_be_enabled register;
  Playwright.Locator.fill "Aa1 xx" password;
  Playwright.Expect.to_have_attribute "data-valid" ~value:"false" (Playwright.Page.locator page "#password-requirements li:last-child");
  Playwright.Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Playwright.Page.set_viewport_size page (390, 844);
  let bytes = Playwright.Page.screenshot page ~full_page:true in
  let out = open_out_bin "feedback-mobile.png" in
  Fun.protect ~finally:(fun () -> close_out out) (fun () -> output_string out bytes)

let successful_registration () = Browser_support.with_page @@ fun page ->
  Playwright.Locator.fill "Alice123" (Playwright.Page.get_by_label page "Username" ~exact:true);
  Playwright.Locator.fill "Aa1!xy" (Playwright.Page.get_by_label page "Password" ~exact:true);
  let register = Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Playwright.Expect.to_be_enabled register;
  Playwright.Locator.click register;
  Playwright.Expect.to_be_visible ~timeout:2000.
    (Playwright.Page.get_by_role page `Heading ~level:1 ~name:"Registration successful" ~exact:true)

let responsive_usability () =
  List.iter (fun (width, height, name) -> Browser_support.with_page @@ fun page ->
    Playwright.Page.set_viewport_size page (width, height);
    let usable = Playwright.Page.evaluate page {|() =>
      document.documentElement.scrollWidth <= innerWidth &&
      parseFloat(getComputedStyle(document.querySelector('input')).fontSize) >= 16 &&
      document.querySelector('#toggle-password').getBoundingClientRect().height >= 44 &&
      document.querySelector('#register').getBoundingClientRect().height >= 44
    |} in
    Alcotest.(check bool) "responsive controls without overflow" true (Playwright.Js.to_bool usable);
    let bytes = Playwright.Page.screenshot page ~full_page:true in
    let out = open_out_bin name in
    Fun.protect ~finally:(fun () -> close_out out) (fun () -> output_string out bytes);
    Playwright.Locator.fill "Alice123" (Playwright.Page.get_by_label page "Username" ~exact:true);
    Playwright.Locator.fill "Aa1!xy" (Playwright.Page.get_by_label page "Password" ~exact:true);
    Playwright.Locator.click (Playwright.Page.get_by_role page `Button ~name:"Show password" ~exact:true);
    Playwright.Locator.click (Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true);
    Playwright.Expect.to_be_visible (Playwright.Page.get_by_role page `Heading ~name:"Registration successful" ~exact:true);
    Alcotest.(check bool) "confirmation without horizontal overflow" true
      (Playwright.Js.to_bool (Playwright.Page.evaluate page "() => document.documentElement.scrollWidth <= innerWidth"));
    let bytes = Playwright.Page.screenshot page ~full_page:true in
    let out = open_out_bin ("confirmation-" ^ name) in
    Fun.protect ~finally:(fun () -> close_out out) (fun () -> output_string out bytes)
  ) [1280, 900, "desktop.png"; 390, 844, "mobile.png"; 320, 640, "narrow.png"; 701, 948, "wireframe-viewport.png"]

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "accessible initial registration form" `Quick initial_form;
  Alcotest.test_case "password visibility preserves value" `Quick password_visibility;
  Alcotest.test_case "live validation and feedback" `Quick live_validation;
  Alcotest.test_case "successful registration" `Quick successful_registration;
  Alcotest.test_case "responsive usability" `Quick responsive_usability]]
