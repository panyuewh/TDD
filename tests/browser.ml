open Playwright

let headed, argv = Browser_test_support.Browser_config.current ()
let with_page = Registration_test_support.Browser_support.with_page ~headed

let registration_page page =
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create account" ~exact:true);
  Expect.to_be_visible (Page.get_by_label page "Username" ~exact:true);
  Expect.to_be_visible (Page.get_by_label page "Password" ~exact:true);
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register" ~exact:true)

let live_validation page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Alice1" username;
  Expect.to_be_disabled register;
  Locator.fill "Aa1!aa" password;
  Expect.to_be_enabled register;
  List.iter (fun value ->
    Locator.fill value username;
    Expect.to_be_disabled register;
    Locator.fill "Alice2" username;
    Expect.to_be_enabled register)
    [""; "Alice Bob"; " Alice"; "Alice "; "a_b"; "a-b"; "a!"; "é"; "用户"; "１２３"];
  List.iter (fun value ->
    Locator.fill value password;
    Expect.to_be_disabled register;
    Locator.fill "Aa1!aa" password;
    Expect.to_be_enabled register)
    [""; "Aa1!a"; "Aa1!😀"; "aaaa1!"; "AAAA1!"; "Aaaaa!"; "Aaaaa1";
     "Aa1   "; "Aa1ééé"; "Aa1😀xx"; "Äaa1!a"; "AÄ1!ÄÄ"; "Aaa!١a"];
  String.iter (fun c ->
    Locator.fill ("Aabc1" ^ String.make 1 c) password;
    Expect.to_be_enabled register)
    "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~";
  List.iter (fun value -> Locator.fill value password; Expect.to_be_enabled register)
    ["Aa1!😀x"; "Aa1!éa"; "Aa1! x"];
  Locator.fill "" username;
  Expect.to_be_disabled register

let submission_feedback page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  let status = Page.get_by_role page `Status in
  Locator.fill "Alice1" username;
  Locator.fill "Aa1!aa" password;
  Locator.click register;
  Expect.to_contain_text "Registration successful." status;
  Expect.to_have_value "Aa1!aa" password;
  Page.evaluate page {js|() => {
    document.querySelector('#username').value = 'Alice Bob';
    document.querySelector('form').dispatchEvent(new Event('submit', {cancelable: true}));
  }|js} |> ignore;
  Expect.to_contain_text "Username is required and must contain only ASCII letters and digits." status;
  Locator.fill "Alice2" username;
  Expect.to_be_empty status;
  Expect.to_be_enabled register;
  Locator.click register;
  Expect.to_contain_text "Registration successful." status;
  Page.evaluate page {js|() => {
    document.querySelector('#password').value = 'Aaaaa1';
    document.querySelector('form').dispatchEvent(new Event('submit', {cancelable: true}));
  }|js} |> ignore;
  Expect.to_contain_text "Password needs at least 6 characters" status

let accessible_guidance page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  Expect.to_have_accessible_description_regex "/ASCII letters.*digits/" username;
  Expect.to_have_accessible_description_regex
    "/6 characters.*uppercase.*lowercase.*digit.*punctuation/" password;
  Expect.to_have_attribute "required" ~value:"" username;
  Expect.to_have_attribute "required" ~value:"" password;
  Expect.to_have_count 5 (Page.locator page "#password-requirements li");
  Expect.to_have_count 0 (Page.locator page "#password-requirements li[data-met=true]");
  Locator.fill "Aa1!aa" password;
  Expect.to_have_count 5 (Page.locator page "#password-requirements li[data-met=true]");
  Expect.to_contain_text "Met:" (Page.locator page "#password-requirements");
  Expect.to_have_attribute "aria-invalid" ~value:"false" password;
  Locator.fill "aaaa1!" password;
  Expect.to_have_count 4 (Page.locator page "#password-requirements li[data-met=true]");
  Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Locator.fill "Alice Bob" username;
  Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Expect.to_contain_text "ASCII letters" (Page.locator page "#username-error");
  Expect.to_contain_text "digits" (Page.locator page "#username-error");
  Locator.fill "Alice1" username;
  Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Expect.to_be_empty (Page.locator page "#username-error")

let password_toggle page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Aa1!aa" password;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_be_disabled register;
  let show = Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Expect.to_have_attribute "type" ~value:"button" show;
  Expect.to_have_attribute "aria-pressed" ~value:"false" show;
  Locator.click show;
  Expect.to_have_attribute "type" ~value:"text" password;
  Expect.to_have_value "Aa1!aa" password;
  Expect.to_be_disabled register;
  let hide = Page.get_by_role page `Button ~name:"Hide password" ~exact:true in
  Expect.to_have_attribute "aria-pressed" ~value:"true" hide;
  Locator.fill "Alice1" username;
  Expect.to_be_enabled register;
  Locator.press "Enter" hide;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_have_value "Aa1!aa" password;
  Expect.to_have_attribute "aria-pressed" ~value:"false" show;
  Expect.to_be_enabled register;
  Expect.to_be_empty (Page.get_by_role page `Status)

let responsive_layout page =
  List.iter (fun width ->
    Page.set_viewport_size page (width, 900);
    let fits = Page.evaluate page {js|() => {
      const element = document.querySelector('main.card');
      if (!element) return false;
      const card = element.getBoundingClientRect();
      const u = document.querySelector('#username').getBoundingClientRect();
      const p = document.querySelector('#password').getBoundingClientRect();
      const t = document.querySelector('#toggle-password').getBoundingClientRect();
      const b = document.querySelector('#register').getBoundingClientRect();
      return document.documentElement.scrollWidth <= innerWidth
        && card.left >= 12 && card.right <= innerWidth - 12 && card.width <= 520
        && Math.abs(card.left + card.width / 2 - innerWidth / 2) <= 2
        && u.height >= 44 && p.height >= 44 && b.height >= 44
        && t.width >= 44 && t.height >= 44
        && u.bottom < p.top && p.bottom < b.top
        && Math.abs(u.width - b.width) < 2 && Math.abs(p.width - b.width) < 2;
    }|js} |> Js.to_bool in
    Alcotest.(check bool)
      (Printf.sprintf "centered contained card and usable vertical controls at %d px" width) true fits
  ) [320; 375; 768; 1280];
  Keyboard.press (Page.keyboard page) "Tab";
  Expect.to_be_focused (Page.get_by_label page "Username" ~exact:true);
  let focus_visible = Page.evaluate page {js|() => {
    const style = getComputedStyle(document.activeElement);
    return (style.outlineStyle !== 'none' && parseFloat(style.outlineWidth) >= 2)
      || style.boxShadow !== 'none';
  }|js} |> Js.to_bool in
  Alcotest.(check bool) "visible keyboard focus" true focus_visible;
  let save name =
    let channel = open_out_bin name in
    Fun.protect ~finally:(fun () -> close_out channel) (fun () ->
      output_string channel (Page.screenshot ~full_page:true page)) in
  save "desktop.png";
  Page.set_viewport_size page (375, 812);
  save "mobile.png";
  Locator.fill "Alice1" (Page.get_by_label page "Username" ~exact:true);
  Locator.fill "Aa1!aa" (Page.get_by_label page "Password" ~exact:true);
  Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
  Expect.to_contain_text "Registration successful." (Page.get_by_role page `Status)

let () = Alcotest.run ~argv "Real Chromium browser" [
  "registration", [
    Alcotest.test_case "page labels and disabled default" `Quick (with_page registration_page);
    Alcotest.test_case "live validation of both fields" `Quick (with_page live_validation);
    Alcotest.test_case "in-page server submission feedback" `Quick (with_page submission_feedback);
    Alcotest.test_case "accessible guidance and live requirements" `Quick (with_page accessible_guidance);
    Alcotest.test_case "accessible password visibility toggle" `Quick (with_page password_toggle);
    Alcotest.test_case "responsive layout and touch targets" `Quick (with_page responsive_layout)
  ]
]
