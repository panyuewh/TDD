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

let eligibility () = with_page @@ fun page _ ->
  let user = loc page "#username" and pass = loc page "#password" and button = loc page "#register" in
  Locator.fill "Az09" user;
  Expect.to_be_disabled button;
  Locator.fill "Aa1!bc" pass;
  Expect.to_be_enabled button;
  List.iter (fun value -> Locator.fill value user; Expect.to_be_disabled button)
    [""; "a b"; "a_b"; "a,b"; "é"];
  Locator.fill "A" user;
  Expect.to_be_enabled button;
  List.iter (fun value -> Locator.fill value pass; Expect.to_be_disabled button)
    [""; "Aa1!b"; "aa1!bc"; "AA1!BC"; "Aaa!bc"; "Aa123b"; "Aa1 bc"; "Aa1😀bc"; "Aa1!😀"];
  List.iter (fun value -> Locator.fill value pass; Expect.to_be_enabled button)
    ["Aa1!bc"; "Aa1,bc"; "Aa1+bc"; "Aa1!😀x"; "Aa1! x"];
  Locator.fill "" user;
  Expect.to_be_disabled button;
  Locator.fill "0" user;
  Expect.to_be_enabled button

let feedback () = with_page @@ fun page _ ->
  let user = loc page "#username" and pass = loc page "#password" in
  Expect.to_have_text "" (loc page "#username-feedback");
  Locator.fill "a_b" user;
  Expect.to_have_attribute "aria-invalid" ~value:"true" user;
  Expect.to_have_text "Use only ASCII letters and numbers, without spaces." (loc page "#username-feedback");
  Locator.fill "Ab9" user;
  Expect.to_have_attribute "aria-invalid" ~value:"false" user;
  Expect.to_have_text "Username looks good." (loc page "#username-feedback");
  Locator.fill "" user;
  Expect.to_have_text "Username is required." (loc page "#username-feedback");
  Locator.fill "A" pass;
  Expect.to_have_texts ["Not met"; "Met"; "Not met"; "Not met"; "Not met"] (loc page ".rule-status");
  Locator.fill "Aa1!bc" pass;
  Expect.to_have_texts ["Met"; "Met"; "Met"; "Met"; "Met"] (loc page ".rule-status");
  Expect.to_have_attribute "aria-invalid" ~value:"false" pass;
  Locator.fill "" pass;
  Expect.to_have_texts ["Not met"; "Not met"; "Not met"; "Not met"; "Not met"] (loc page ".rule-status")

let bypass () = with_page @@ fun page _ ->
  ignore (Page.evaluate page "() => { document.querySelector('#username').value = 'a_b'; document.querySelector('#password').value = 'Aa1!bc'; document.querySelector('form').submit(); }");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration unsuccessful");
  Expect.to_be_visible (Page.get_by_role page `Link ~name:"Try again");
  Alcotest.(check bool) "password not reflected" false
    (Js.to_bool (Page.evaluate page "() => document.body.textContent.includes('Aa1!bc')"))

let success () = with_page @@ fun page _ ->
  ignore (Page.evaluate page "() => { document.querySelector('#username').value = 'a_b'; document.querySelector('#password').value = 'Aa1!bc'; document.querySelector('form').submit(); }");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration unsuccessful");
  Locator.click (Page.get_by_role page `Link ~name:"Try again");
  Locator.fill "Az09" (loc page "#username");
  Locator.fill "Aa1,bc" (loc page "#password");
  Locator.click (loc page "#register");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful");
  Alcotest.(check bool) "credentials not reflected" false
    (Js.to_bool (Page.evaluate page "() => /Az09|Aa1,bc/.test(document.body.textContent)"))

let screenshot page path =
  let output = open_out_bin path in
  Fun.protect ~finally:(fun () -> close_out output) (fun () ->
    output_string output (Page.screenshot ~full_page:true page))

let layout width height name () = with_page ~viewport:(width,height) @@ fun page _ ->
  let check description expression = Alcotest.(check bool) description true
    (Js.to_bool (Page.evaluate page expression)) in
  check "no horizontal overflow" "() => document.documentElement.scrollWidth <= innerWidth";
  check "constrained centered card" "() => { const r=document.querySelector('.card').getBoundingClientRect(); return r.width <= 560 && Math.abs(r.left+r.width/2-innerWidth/2) < 2; }";
  check "touch-sized controls" "() => ['#username','#password','#toggle-password','#register'].every(s=>{const r=document.querySelector(s).getBoundingClientRect();return r.height>=44 && r.width>=44;})";
  check "eye inside password field" "() => {const p=document.querySelector('#password').getBoundingClientRect(),t=document.querySelector('#toggle-password').getBoundingClientRect();return t.left>=p.left && t.right<=p.right && t.top>=p.top && t.bottom<=p.bottom;}";
  check "full-width Register below requirements" "() => {const b=document.querySelector('#register').getBoundingClientRect(),u=document.querySelector('#username').getBoundingClientRect(),r=document.querySelector('#password-rules').getBoundingClientRect();return Math.abs(b.width-u.width)<2 && b.top>=r.bottom;}";
  Locator.press "Tab" (loc page "body");
  Expect.to_be_focused (loc page "#username");
  check "visible keyboard focus" "() => {const s=getComputedStyle(document.activeElement);return s.outlineStyle!=='none' && parseFloat(s.outlineWidth)>=2;}";
  if not (Sys.file_exists "test-results") then Sys.mkdir "test-results" 0o755;
  screenshot page ("test-results/" ^ name ^ ".png");
  Locator.fill "a_b" (loc page "#username");
  Locator.fill "Aa1" (loc page "#password");
  check "feedback fits viewport" "() => document.documentElement.scrollWidth <= innerWidth";
  screenshot page ("test-results/feedback-" ^ name ^ ".png");
  Locator.fill "Az09" (loc page "#username");
  Locator.fill "Aa1!bc" (loc page "#password");
  Locator.click (loc page "#register");
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Registration successful");
  check "confirmation fits viewport" "() => document.documentElement.scrollWidth <= innerWidth";
  check "confirmation card centered" "() => {const r=document.querySelector('.card').getBoundingClientRect();return r.width<=560 && Math.abs(r.left+r.width/2-innerWidth/2)<2;}";
  screenshot page ("test-results/confirmation-" ^ name ^ ".png")

let () = Alcotest.run "Registration Chromium" ["form", [
  Alcotest.test_case "initial accessible form" `Quick initial;
  Alcotest.test_case "associated field requirements" `Quick guidance;
  Alcotest.test_case "password visibility preserves value" `Quick visibility;
  Alcotest.test_case "live Register eligibility and recovery" `Quick eligibility;
  Alcotest.test_case "live accessible feedback and rule progress" `Quick feedback;
  Alcotest.test_case "server rejects browser bypass" `Quick bypass;
  Alcotest.test_case "successful registration after correction" `Quick success];
  "layout", [
  Alcotest.test_case "desktop" `Quick (layout 1280 900 "desktop");
  Alcotest.test_case "wireframe viewport" `Quick (layout 701 948 "wireframe");
  Alcotest.test_case "mobile" `Quick (layout 390 844 "mobile");
  Alcotest.test_case "narrow mobile" `Quick (layout 320 740 "narrow")]]
