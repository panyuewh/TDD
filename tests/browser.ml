open Playwright

let initial () = Fixture.with_page @@ fun page _ ->
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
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
  Expect.to_have_attribute "aria-describedby" ~value:"password-hint password-rules" (Page.get_by_label page ~exact:true "Password");
  List.iter (fun text -> Expect.to_be_visible (Page.get_by_text page text))
    ["At least 6 characters"; "One uppercase letter (A–Z)"; "One lowercase letter (a–z)";
     "One number (0–9)"; "One ASCII punctuation character"];
  Expect.to_contain_text "!, @, #" (Page.locator page "#password-hint");
  Expect.to_contain_text "Whitespace does not count" (Page.locator page "#password-hint");
  Locator.fill "Aa1!xx" (Page.get_by_label page ~exact:true "Password");
  Expect.to_be_visible (Page.locator page "#password-rules")

let visibility () = Fixture.with_page @@ fun page url ->
  let password = Page.get_by_label page ~exact:true "Password" in
  Locator.fill "Aa1!xx" password;
  let toggle = Page.get_by_role page `Button ~name:"Show password" in
  Expect.to_have_attribute "type" ~value:"button" toggle;
  Expect.to_have_attribute "aria-pressed" ~value:"false" toggle;
  Locator.click toggle;
  Expect.to_have_attribute "type" ~value:"text" password;
  let toggle = Page.get_by_role page `Button ~name:"Hide password" in
  Expect.to_have_attribute "aria-pressed" ~value:"true" toggle;
  Alcotest.(check string) "value retained when shown" "Aa1!xx" (Locator.input_value password);
  Locator.press "Space" toggle;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_have_attribute "aria-pressed" ~value:"false" (Page.get_by_role page `Button ~name:"Show password");
  Alcotest.(check string) "value retained when hidden" "Aa1!xx" (Locator.input_value password);
  Alcotest.(check string) "no submission" (url ^ "/") (Page.url page)

let eligibility () = Fixture.with_page @@ fun page _ ->
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
  let register = Page.get_by_role page `Button ~name:"Register" in
  Locator.fill "Aa1!xx" password;
  Expect.to_be_disabled register;
  Locator.fill "Alice123" username;
  Expect.to_be_enabled register;
  List.iter (fun value -> Locator.fill value username; Expect.to_be_disabled register)
    [""; "Alice "; "Ali ce"; "alice_1"; "é"; "用户"];
  Locator.fill "A1" username;
  Expect.to_be_enabled register;
  List.iter (fun value -> Locator.fill value password; Expect.to_be_disabled register)
    [""; "Aa1!x"; "aa1!xx"; "AA1!XX"; "Aaa!xx"; "Aa1234"; "Aa1 xx"; "Aa1€xx"; "Aa1!😀"];
  List.iter (fun value -> Locator.fill value password; Expect.to_be_enabled register)
    ["Aa1!xx"; "Aa1+xx"; "Aa1,xx"; "Aa1_xx"; "Aa1~xx"; "Aa1! x"; "Aa1!😀x"];
  Locator.fill "" password;
  Expect.to_be_disabled register;
  Locator.fill "Aa1!xx" password;
  Expect.to_be_enabled register;
  Locator.fill "" username;
  Expect.to_be_disabled register;
  Locator.fill "9" username;
  Expect.to_be_enabled register

let feedback () = Fixture.with_page @@ fun page _ ->
  let username = Page.get_by_label page "Username" in
  let password = Page.get_by_label page ~exact:true "Password" in
  let user_feedback = Page.locator page "#username-feedback" in
  Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Expect.to_have_attribute "aria-invalid" ~value:"false" password;
  Expect.to_have_text "" user_feedback;
  Expect.to_have_attribute "data-state" ~value:"neutral" (Page.locator page "[data-rule=length]");
  Locator.fill "bad name" username;
  Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Expect.to_contain_text "Only ASCII letters and numbers" user_feedback;
  Alcotest.(check bool) "feedback associated" true
    (match Locator.get_attribute "aria-describedby" username with
     | Some ids -> List.mem "username-feedback" (String.split_on_char ' ' ids) | None -> false);
  Locator.fill "Good1" username;
  Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Expect.to_contain_text "Username looks good" user_feedback;
  Locator.fill "Aa1!x" password;
  Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Expect.to_have_attribute "data-state" ~value:"missing" (Page.locator page "[data-rule=length]");
  Expect.to_contain_text "Needed" (Page.locator page "[data-rule=length]");
  List.iter (fun rule ->
    let item = Page.locator page ("[data-rule=" ^ rule ^ "]") in
    Expect.to_have_attribute "data-state" ~value:"met" item;
    Expect.to_contain_text "Met" item) ["upper"; "lower"; "digit"; "punctuation"];
  Locator.fill "Aa1!xx" password;
  Expect.to_have_attribute "aria-invalid" ~value:"false" password;
  Expect.to_contain_text "Password meets all requirements" (Page.locator page "#password-feedback");
  Locator.fill "Aa1234" password;
  Expect.to_have_attribute "data-state" ~value:"missing" (Page.locator page "[data-rule=punctuation]");
  Locator.fill "" password;
  Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Expect.to_contain_text "Password is required" (Page.locator page "#password-feedback");
  Locator.fill "" username;
  Expect.to_contain_text "Username is required" user_feedback

let bypass () = Fixture.with_page @@ fun page _ ->
  Locator.fill "bad name" (Page.get_by_label page "Username");
  Locator.fill "Aa1!xx" (Page.get_by_label page ~exact:true "Password");
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register");
  ignore (Page.evaluate page "document.querySelector('form').submit()");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration unsuccessful");
  Expect.to_contain_text "Username" (Page.locator page "main");
  Expect.to_be_visible (Page.get_by_role page `Link ~name:"Try again");
  Alcotest.(check bool) "credential absent from URL" false (String.contains (Page.url page) '?')

let confirmation () = Fixture.with_page @@ fun page _ ->
  Locator.fill "bad name" (Page.get_by_label page "Username");
  Locator.fill "Aa1!xx" (Page.get_by_label page ~exact:true "Password");
  ignore (Page.evaluate page "document.querySelector('form').submit()");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration unsuccessful");
  Locator.click (Page.get_by_role page `Link ~name:"Try again");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  Locator.fill "Alice123" (Page.get_by_label page "Username");
  Locator.fill "Aa1+xx" (Page.get_by_label page ~exact:true "Password");
  Locator.click (Page.get_by_role page `Button ~name:"Register");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful");
  Expect.to_contain_text "accepted" (Page.locator page "main");
  let text = Option.value ~default:"" (Locator.text_content (Page.locator page "body")) in
  Alcotest.(check bool) "no username reflected" false (String.contains text '3');
  Alcotest.(check bool) "no password reflected" false (String.contains text '+');
  Alcotest.(check bool) "credentials not in URL" false (String.contains (Page.url page) '?')

let check_js page label script =
  Alcotest.(check bool) label true (Page.evaluate page script |> Js.to_bool)

let screenshot page name =
  if not (Sys.file_exists "test-results") then Unix.mkdir "test-results" 0o755;
  let channel = open_out_bin ("test-results/" ^ name ^ ".png") in
  Fun.protect ~finally:(fun () -> close_out channel) @@ fun () ->
  output_string channel (Page.screenshot ~full_page:true page)

let responsive name viewport () = Fixture.with_page ~viewport @@ fun page _ ->
  check_js page "centered constrained card" {|(() => {
    const r = document.querySelector('main').getBoundingClientRect();
    return r.width <= 600 && Math.abs((r.left+r.right)/2-innerWidth/2) < 2;
  })()|};
  check_js page "aligned wide inputs and button" {|(() => {
    const u = document.querySelector('#username').getBoundingClientRect();
    const p = document.querySelector('#password').getBoundingClientRect();
    const b = document.querySelector('.register').getBoundingClientRect();
    return u.width >= 200 && Math.abs(u.width-p.width) < 2 && Math.abs(u.width-b.width) < 2 &&
      u.height >= 44 && p.height >= 44 && b.height >= 44 && b.top > p.bottom;
  })()|};
  check_js page "inline eye touch target" {|(() => {
    const p = document.querySelector('#password').getBoundingClientRect();
    const b = document.querySelector('#password-toggle').getBoundingClientRect();
    return b.width >= 44 && b.height >= 44 && b.right <= p.right && b.left > p.left+p.width/2 &&
      b.top >= p.top && b.bottom <= p.bottom;
  })()|};
  let no_overflow () = check_js page "no horizontal overflow" "document.documentElement.scrollWidth <= innerWidth" in
  no_overflow ();
  screenshot page (name ^ "-initial");
  Keyboard.press (Page.keyboard page) "Tab";
  Expect.to_be_focused (Page.get_by_label page "Username");
  check_js page "visible keyboard focus" {|(() => {
    const s = getComputedStyle(document.activeElement);
    return s.outlineStyle !== 'none' && parseFloat(s.outlineWidth) >= 2;
  })()|};
  Locator.fill "Good1" (Page.get_by_label page "Username");
  Keyboard.press (Page.keyboard page) "Tab";
  let password = Page.get_by_label page ~exact:true "Password" in
  Expect.to_be_focused password;
  Locator.fill "Aa1xx" password;
  no_overflow ();
  screenshot page (name ^ "-feedback");
  Locator.fill "Aa1!xx" password;
  Keyboard.press (Page.keyboard page) "Tab";
  Expect.to_be_focused (Page.get_by_role page `Button ~name:"Show password");
  Keyboard.press (Page.keyboard page) "Tab";
  let register = Page.get_by_role page `Button ~name:"Register" in
  Expect.to_be_focused register;
  Locator.press "Enter" register;
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful");
  no_overflow ();
  check_js page "readable constrained result" {|(() => {
    const r = document.querySelector('main').getBoundingClientRect();
    return r.left >= 0 && r.right <= innerWidth && r.width <= 600 &&
      document.querySelector('a').getBoundingClientRect().height >= 44;
  })()|};
  screenshot page (name ^ "-confirmation");
  Locator.click (Page.get_by_role page `Link ~name:"Try again");
  Locator.fill "bad name" (Page.get_by_label page "Username");
  ignore (Page.evaluate page "document.querySelector('form').submit()");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration unsuccessful");
  no_overflow ();
  screenshot page (name ^ "-rejection")

let () = Alcotest.run "Registration Chromium" ["layout", [
  Alcotest.test_case "desktop" `Quick (responsive "desktop" (1280,900));
  Alcotest.test_case "wireframe" `Quick (responsive "wireframe" (701,948));
  Alcotest.test_case "mobile" `Quick (responsive "mobile" (390,844));
  Alcotest.test_case "narrow mobile" `Quick (responsive "narrow" (320,740))]; "http", [
  Alcotest.test_case "browser validation bypass rejected" `Quick bypass;
  Alcotest.test_case "retry and successful registration" `Quick confirmation]; "form", [
  Alcotest.test_case "initial accessible form" `Quick initial;
  Alcotest.test_case "associated readable requirements" `Quick guidance;
  Alcotest.test_case "show and hide preserves password" `Quick visibility;
  Alcotest.test_case "live eligibility and recovery" `Quick eligibility;
  Alcotest.test_case "accessible live feedback" `Quick feedback]]
