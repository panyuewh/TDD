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

let field_guidance () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  let guidance field name expected =
    let id = Locator.get_attribute "aria-describedby" field in
    Alcotest.(check bool) (name ^ " has associated guidance") true
      (Option.fold ~none:false ~some:(fun value -> value <> "") id);
    let id = Option.get id in
    let description = Page.locator page ("[id=\"" ^ id ^ "\"]") in
    Expect.to_be_visible description;
    List.iter
      (fun text -> Expect.to_contain_text text description)
      expected;
    Alcotest.(check bool) (name ^ " is required") true
      (Option.is_some (Locator.get_attribute "required" field));
    id
  in
  let username_id = guidance username "Username"
      [ "Required"; "ASCII letters and digits only" ] in
  let password_id = guidance password "Password"
      [ "At least 6 characters"; "uppercase ASCII letter";
        "lowercase ASCII letter"; "digit"; "special ASCII punctuation" ] in
  Alcotest.(check bool) "fields have their own guidance" true
    (username_id <> password_id)

let password_visibility () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let password = Page.get_by_label ~exact:true page "Password" in
  Locator.fill "Secret1!" password;
  Alcotest.(check (option string)) "initially masked" (Some "password")
    (Locator.get_attribute "type" password);
  let show = Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Expect.to_be_visible show;
  Alcotest.(check (option string)) "toggle is not submit" (Some "button")
    (Locator.get_attribute "type" show);
  Locator.click show;
  Alcotest.(check (option string)) "password revealed" (Some "text")
    (Locator.get_attribute "type" password);
  Expect.to_have_value "Secret1!" password;
  let hide = Page.get_by_role page `Button ~name:"Hide password" ~exact:true in
  Expect.to_be_visible hide;
  Locator.press "Enter" hide;
  Alcotest.(check (option string)) "password masked again" (Some "password")
    (Locator.get_attribute "type" password);
  Expect.to_have_value "Secret1!" password;
  Expect.to_be_visible (Page.get_by_role page `Button ~name:"Show password" ~exact:true)

let register_validation () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Alice123" username;
  Expect.to_be_disabled register;
  Locator.fill "" username;
  Locator.fill "Aa1!bc" password;
  Expect.to_be_disabled register;
  Locator.fill "Alice123" username;
  Expect.to_be_enabled register;
  let form = Page.locator page "form" in
  Alcotest.(check (option string)) "POST form" (Some "post")
    (Locator.get_attribute "method" form);
  Alcotest.(check (option string)) "registration endpoint" (Some "/register")
    (Locator.get_attribute "action" form);
  List.iter
    (fun invalid ->
      Locator.fill invalid username;
      Expect.to_be_disabled register;
      Locator.fill "Alice123" username;
      Expect.to_be_enabled register)
    [ ""; "Alice Smith"; "Alice_123"; "Al\195\175ce" ];
  List.iter
    (fun invalid ->
      Locator.fill invalid password;
      Expect.to_be_disabled register;
      Locator.fill "Aa1!bc" password;
      Expect.to_be_enabled register)
    [ ""; "Aa1!b"; "aa1!bc"; "AA1!BC"; "AaB!bc"; "Aa12bc";
      "Aa1 bc"; "Aa1\226\128\148bc"; "Aa1!\195\169" ];
  List.iter
    (fun valid ->
      Locator.fill valid password;
      Expect.to_be_enabled register)
    [ "Aa1_bc"; "Aa1~bc"; "Aa1! b"; "Aa1!\195\169\195\169" ];
  List.iter
    (fun valid -> Locator.fill valid username; Expect.to_be_enabled register)
    [ "AZaz"; "012345" ]

let successful_registration () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  Locator.fill "Alice123" (Page.get_by_label ~exact:true page "Username");
  Locator.fill "Aa1@bc" (Page.get_by_label ~exact:true page "Password");
  Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful")

let responsive_layout width height filename () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  Page.set_viewport_size page (width, height);
  ignore (Page.goto page (url ^ "/"));
  let screenshot = Page.screenshot ~full_page:true page in
  let output = open_out_bin filename in
  Fun.protect ~finally:(fun () -> close_out output)
    (fun () -> output_string output screenshot);
  let check name javascript =
    Alcotest.(check bool) name true (Js.to_bool (Page.evaluate page javascript))
  in
  check "centered constrained card" {|() => {
    const r = document.querySelector('main').getBoundingClientRect();
    return r.width <= 600 && r.width >= 280 && r.left >= 12
      && Math.abs(r.left + r.width / 2 - innerWidth / 2) <= 2;
  }|};
  check "fields and guidance follow labels vertically" {|() => {
    const selectors = ['h1', 'label[for="username"]', '#username', '#username-guidance',
      'label[for="password"]', '#password', '#password-guidance', 'button[type="submit"]'];
    const rects = selectors.map(s => document.querySelector(s).getBoundingClientRect());
    return rects.every((r, i) => i === 0 || r.top >= rects[i - 1].bottom);
  }|};
  check "full-width aligned fields and submit" {|() => {
    const rects = ['#username', '#password', 'button[type="submit"]']
      .map(s => document.querySelector(s).getBoundingClientRect());
    return rects.every(r => Math.abs(r.left - rects[0].left) <= 2
      && Math.abs(r.width - rects[0].width) <= 2)
      && rects[0].width >= document.querySelector('main').getBoundingClientRect().width * 0.7;
  }|};
  check "comfortable touch controls and inset eye toggle" {|() => {
    const input = document.querySelector('#password').getBoundingClientRect();
    const eye = document.querySelector('#password-visibility').getBoundingClientRect();
    return ['#username', '#password', '#password-visibility', 'button[type="submit"]']
      .every(s => document.querySelector(s).getBoundingClientRect().height >= 44)
      && eye.width >= 44 && eye.right <= input.right - 2
      && eye.left >= input.left && Math.abs(eye.top + eye.height / 2 - input.top - input.height / 2) <= 2;
  }|};
  check "readable text and no horizontal scrolling" {|() => {
    return ['label', 'input', '#username-guidance', '#password-guidance', 'button[type="submit"]']
      .every(s => parseFloat(getComputedStyle(document.querySelector(s)).fontSize) >= 14)
      && document.documentElement.scrollWidth <= innerWidth;
  }|}

let validation_feedback () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page (url ^ "/"));
  let username = Page.get_by_label ~exact:true page "Username" in
  let password = Page.get_by_label ~exact:true page "Password" in
  let rules = Page.locator page "#password-guidance li" in
  for index = 0 to 4 do
    let rule = Locator.nth index rules in
    Alcotest.(check (option string)) "initial rule is neutral" None
      (Locator.get_attribute "aria-label" rule)
  done;
  Locator.fill "Alice_123" username;
  let error = Page.get_by_text ~exact:true page
      "Username is invalid. Use ASCII letters and digits only." in
  Expect.to_be_visible error;
  Alcotest.(check (option string)) "accessible invalid username" (Some "true")
    (Locator.get_attribute "aria-invalid" username);
  Locator.fill "Alice123" username;
  Expect.to_be_hidden error;
  Alcotest.(check (option string)) "username becomes valid" (Some "false")
    (Locator.get_attribute "aria-invalid" username);
  let check_rules states =
    List.iteri (fun index met ->
        let rule = Locator.nth index rules in
        let label = Locator.get_attribute "aria-label" rule |> Option.value ~default:"" in
        let prefix = if met then "Met: " else "Not met: " in
        Alcotest.(check bool) "accessible rule state" true (String.starts_with ~prefix label);
        Expect.to_contain_text (if met then "✓" else "○") rule) states
  in
  Locator.fill "a" password;
  check_rules [ false; false; true; false; false ];
  Locator.fill "Aa1!bc" password;
  check_rules [ true; true; true; true; true ];
  Locator.fill "aa1 bc" password;
  check_rules [ true; false; true; true; false ];
  Locator.fill "" password;
  for index = 0 to 4 do
    Alcotest.(check (option string)) "cleared rule is neutral" None
      (Locator.get_attribute "aria-label" (Locator.nth index rules))
  done

let () =
  let _, argv = Browser_test_support.Browser_config.current () in
  Alcotest.run ~argv "Browser"
    [ "registration",
      [ Alcotest.test_case "initial form" `Quick initial_form;
        Alcotest.test_case "associated field guidance" `Quick field_guidance;
        Alcotest.test_case "password visibility" `Quick password_visibility;
        Alcotest.test_case "registration validation" `Quick register_validation;
        Alcotest.test_case "successful registration" `Quick successful_registration;
        Alcotest.test_case "desktop layout" `Quick (responsive_layout 1280 900 "desktop.png");
        Alcotest.test_case "mobile layout" `Quick (responsive_layout 360 800 "mobile.png");
        Alcotest.test_case "live validation feedback" `Quick validation_feedback ] ]
