open Playwright
let registration_page () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account")
let initial_form () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
  List.iter (fun field -> Expect.to_be_visible field;
    Expect.to_have_attribute "required" ~value:"" field;
    Expect.to_have_value "" field) [username; password];
  Expect.to_have_attribute "type" ~value:"password" password;
  let register = Page.get_by_role page `Button ~name:"Register" in
  Expect.to_be_visible register;
  Expect.to_have_attribute "type" ~value:"submit" register;
  Expect.to_be_disabled register;
  Expect.to_have_attribute "method" ~value:"post" (Page.locator page "form")
let field_guidance () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  Expect.to_have_attribute "aria-describedby" ~value:"username-help" (Page.get_by_label page "Username");
  Expect.to_have_text "Only ASCII letters (A–Z, a–z) and digits (0–9)." (Page.locator page "#username-help");
  Expect.to_have_attribute "aria-describedby" ~value:"password-help" (Page.get_by_label page ~exact:true "Password");
  List.iter (fun text -> Expect.to_be_visible (Page.get_by_text page text))
    ["At least 6 characters"; "One uppercase letter (A–Z)";
     "One lowercase letter (a–z)"; "One digit (0–9)";
     "One symbol (e.g. !, @, #)"]
let password_visibility () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  let password = Page.get_by_label page ~exact:true "Password" in
  Locator.fill "Abcd1!" password;
  Locator.click (Page.get_by_role page `Button ~name:"Show password");
  Expect.to_have_attribute "type" ~value:"text" password;
  Expect.to_have_value "Abcd1!" password;
  Locator.click (Page.get_by_role page `Button ~name:"Hide password");
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_have_value "Abcd1!" password
let register_availability () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "User42" username;
  Expect.to_be_disabled register;
  Locator.fill "Abcd1!" password;
  Expect.to_be_enabled register;
  List.iter (fun invalid ->
    Locator.fill invalid username;
    Expect.to_be_disabled register;
    Locator.fill "User42" username;
    Expect.to_be_enabled register) [""; "two words"; "user!"; "José"; "用户"];
  List.iter (fun invalid ->
    Locator.fill invalid password;
    Expect.to_be_disabled register;
    Locator.fill "Abcd1!" password;
    Expect.to_be_enabled register)
    [""; "Ab1!x"; "abcd1!"; "ABCD1!"; "Abcde!"; "Abcde1";
     "Abcd1 "; "Abcd1\t"; "Abcd1é"; "Abcd1😀"; "Ab1!😀"]
let register_success () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  Locator.fill "User42" (Page.get_by_label page "Username");
  Locator.fill "Abcd1+" (Page.get_by_label page ~exact:true "Password");
  Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful")
let live_feedback () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
  Locator.fill "bad name" username;
  Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Expect.to_have_text "Use only letters and digits." (Page.locator page "#username-feedback");
  Locator.fill "User42" username;
  Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Expect.to_have_text "" (Page.locator page "#username-feedback");
  Locator.fill "A" password;
  Expect.to_have_attribute "data-met" ~value:"true" (Page.locator page "#rule-upper");
  Expect.to_have_attribute "data-met" ~value:"false" (Page.locator page "#rule-length");
  Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Locator.fill "Abcd1!" password;
  List.iter (fun id -> Expect.to_have_attribute "data-met" ~value:"true" (Page.locator page id))
    ["#rule-length"; "#rule-upper"; "#rule-lower"; "#rule-digit"; "#rule-symbol"];
  Expect.to_have_attribute "aria-invalid" ~value:"false" password;
  Locator.fill "Abcd1" password;
  Expect.to_have_attribute "data-met" ~value:"false" (Page.locator page "#rule-symbol");
  Expect.to_have_attribute "aria-invalid" ~value:"true" password
let save_screenshot page filename =
  let bytes = Page.screenshot ~full_page:true page in
  let output = open_out_bin filename in
  Fun.protect ~finally:(fun () -> close_out output) (fun () -> output_string output bytes)
let responsive_layout () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  List.iter (fun (width, height) ->
    Page.set_viewport_size page (width, height);
    ignore (Page.goto page url);
    let box selector = Option.get (Locator.bounding_box (Page.locator page selector)) in
    let card = box "main" and username = box "#username" and password = box "#password"
    and toggle = box "#password-toggle" and submit = box "button[type=submit]" in
    Alcotest.(check bool) "bounded centered card" true
      (card.width <= 560. && abs_float (card.x +. card.width /. 2. -. float width /. 2.) < 2.);
    List.iter (fun rect -> Alcotest.(check bool) "comfortable control" true (rect.height >= 44.)) [username; password; toggle; submit];
    Alcotest.(check bool) "stacked fields" true (password.y > username.y +. username.height);
    Alcotest.(check bool) "toggle inside password row" true (toggle.x > password.x && abs_float(toggle.y -. password.y) < 3.);
    Alcotest.(check bool) "full width fields" true (username.width >= card.width -. 80.);
    Alcotest.(check bool) "no horizontal overflow" true
      (Page.evaluate page "() => document.documentElement.scrollWidth <= innerWidth" |> Js.to_bool);
    save_screenshot page (if width = 320 then "mobile.png" else "desktop.png");
    Locator.fill "User42" (Page.get_by_label page "Username");
    Locator.fill "Abcd1!" (Page.get_by_label page ~exact:true "Password");
    Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
    Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful");
    save_screenshot page (if width = 320 then "confirmation-mobile.png" else "confirmation-desktop.png");
    Alcotest.(check bool) "confirmation no overflow" true
      (Page.evaluate page "() => document.documentElement.scrollWidth <= innerWidth" |> Js.to_bool))
    [1280, 900; 320, 800]
let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "Create Account heading" `Quick registration_page;
  Alcotest.test_case "initial accessible registration form" `Quick initial_form;
  Alcotest.test_case "accessible field guidance" `Quick field_guidance;
  Alcotest.test_case "password visibility preserves value" `Quick password_visibility;
  Alcotest.test_case "Register availability follows both fields" `Quick register_availability;
  Alcotest.test_case "valid registration confirmation" `Quick register_success;
  Alcotest.test_case "live field feedback" `Quick live_feedback;
  Alcotest.test_case "responsive form and confirmation" `Quick responsive_layout]]
