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

let responsive_layout () =
  List.iter (fun (width, height, screenshot) -> Browser_support.with_page @@ fun page ->
    Playwright.Page.set_viewport_size page (width, height);
    let result = Playwright.Page.evaluate page {|() => {
      const rect = selector => document.querySelector(selector).getBoundingClientRect();
      const panel = rect('main'), form = rect('form'), username = rect('#username'), password = rect('#password');
      const toggle = rect('#toggle-password'), register = rect('#register');
      const label = rect('label[for="username"]');
      return panel.width <= 600 && Math.abs(panel.x + panel.width / 2 - innerWidth / 2) < 2
        && label.bottom <= username.top && password.top > username.bottom
        && Math.abs(toggle.top - password.top) < 4 && toggle.right <= password.right
        && Math.abs(register.width - form.width) < 2 && register.height >= 44
        && username.height >= 44 && password.height >= 44 && toggle.height >= 44
        && document.documentElement.scrollWidth <= innerWidth;
    }|} in
    Alcotest.(check bool) "responsive stacked layout" true (Playwright.Js.to_bool result);
    let bytes = Playwright.Page.screenshot page ~full_page:true in
    let output = open_out_bin screenshot in
    Fun.protect ~finally:(fun () -> close_out output) (fun () -> output_string output bytes)
  ) [1280, 900, "desktop.png"; 390, 844, "mobile.png"; 701, 948, "wireframe-viewport.png"]

let registration_confirmation () =
  List.iter (fun (width, height, screenshot) -> Browser_support.with_page @@ fun page ->
    Playwright.Page.set_viewport_size page (width, height);
    Playwright.Locator.fill "Alice123" (Playwright.Page.get_by_label page "Username" ~exact:true);
    Playwright.Locator.fill "Aa1!xy" (Playwright.Page.get_by_label page "Password" ~exact:true);
    Playwright.Locator.click (Playwright.Page.get_by_role page `Button ~name:"Register" ~exact:true);
    Playwright.Expect.to_be_visible (Playwright.Page.get_by_role page `Heading ~name:"Registration successful" ~exact:true);
    let clean = Playwright.Page.evaluate page {|() => !location.href.includes('Aa1') && !document.body.textContent.includes('Aa1!xy')|} in
    Alcotest.(check bool) "password not reflected" true (Playwright.Js.to_bool clean);
    let layout = Playwright.Page.evaluate page {|() => {
      const panel = document.querySelector('main').getBoundingClientRect();
      return !!document.querySelector('meta[name="viewport"]') && panel.width <= 600
        && Math.abs(panel.x + panel.width / 2 - innerWidth / 2) < 2
        && document.documentElement.scrollWidth <= innerWidth;
    }|} in
    Alcotest.(check bool) "responsive confirmation" true (Playwright.Js.to_bool layout);
    let output = open_out_bin screenshot in
    Fun.protect ~finally:(fun () -> close_out output) (fun () -> output_string output (Playwright.Page.screenshot page ~full_page:true))
  ) [1280, 900, "confirmation-desktop.png"; 390, 844, "confirmation-mobile.png"]

let live_feedback () =
  Browser_support.with_page @@ fun page ->
  Playwright.Page.set_viewport_size page (390, 844);
  let username = Playwright.Page.get_by_label page "Username" ~exact:true in
  let password = Playwright.Page.get_by_label page "Password" ~exact:true in
  Playwright.Locator.fill "Alice!" username;
  Playwright.Expect.to_be_visible ~timeout:2000. (Playwright.Page.get_by_text page "Use only ASCII letters and digits." ~exact:true);
  Playwright.Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Playwright.Locator.fill "Alice123" username;
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "Username is valid." ~exact:true);
  Playwright.Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Playwright.Locator.fill "" username;
  Playwright.Expect.to_be_visible ~timeout:2000. (Playwright.Page.get_by_text page "Username is required." ~exact:true);
  Playwright.Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Playwright.Locator.fill "Alice123" username;
  Playwright.Locator.fill "Aa1" password;
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_role page `Status ~name:"Password requirements" ~exact:true);
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "3 of 5 requirements met." ~exact:true);
  let output = open_out_bin "feedback-mobile.png" in
  Fun.protect ~finally:(fun () -> close_out output) (fun () -> output_string output (Playwright.Page.screenshot page ~full_page:true));
  Playwright.Locator.fill "Aa1!xy" password;
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "5 of 5 requirements met." ~exact:true);
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "✓ At least 6 characters" ~exact:true);
  Playwright.Locator.fill "Aa1xy" password;
  Playwright.Expect.to_be_visible (Playwright.Page.get_by_text page "3 of 5 requirements met." ~exact:true)

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "registration heading" `Quick registration_page;
  Alcotest.test_case "accessible initial form" `Quick initial_form;
  Alcotest.test_case "accessible field guidance" `Quick field_guidance;
  Alcotest.test_case "password visibility preserves value" `Quick password_visibility;
  Alcotest.test_case "live register state" `Quick live_register_state;
  Alcotest.test_case "responsive registration layout" `Quick responsive_layout;
  Alcotest.test_case "responsive registration confirmation" `Quick registration_confirmation;
  Alcotest.test_case "live field feedback" `Quick live_feedback]]
