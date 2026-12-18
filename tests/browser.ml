open Playwright
let headed, argv = Browser_test_support.Browser_config.current ()

let with_page f () =
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw env#net 0 in
  let port = match Eio.Net.listening_addr socket with
    | `Tcp (_, port) -> port | _ -> failwith "Expected TCP listener" in
  let stop, resolver = Eio.Promise.create () in
  Eio.Fiber.fork ~sw (fun () -> Registration_app.Server.run ~stop socket);
  Fun.protect ~finally:(fun () -> Eio.Promise.resolve resolver ()) @@ fun () ->
  Playwright.run ~env @@ fun pw ->
  Expect.set_default_timeout pw 1500.;
  let browser = BrowserType.launch ~channel:"chromium" ~headless:(not headed) (chromium pw) in
  Fun.protect ~finally:(fun () -> Browser.close browser) @@ fun () ->
  let context = Browser.new_context browser in
  let page = BrowserContext.new_page context in
  ignore (Page.goto page (Printf.sprintf "http://127.0.0.1:%d/" port));
  f page

let registration_page page =
  Expect.to_have_title page "Create account";
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create account");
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
  List.iter (fun value -> Locator.fill value username; Expect.to_be_disabled register)
    [""; "a b"; "a_b"; "é"; "用户"; "a-b"; "a!"; " alice"];
  Locator.fill "Alice1" username;
  Expect.to_be_enabled register;
  List.iter (fun value -> Locator.fill value password; Expect.to_be_disabled register)
    [""; "Aa1!a"; "aaaa1!"; "AAAA1!"; "Aaaaa!"; "Aaaaa1"; "Aa1   "; "Aa1ééé"; "Aa1💡ab"; "Aa1!é"];
  List.iter (fun value -> Locator.fill value password; Expect.to_be_enabled register)
    ["Aa1!aa"; "Aa1@aa"; "Aa1[aa"; "Aa1~aa"; "Aa1! a"; "Aa1!éa"]

let submission_feedback page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Alice1" username;
  Locator.fill "Aa1!aa" password;
  Locator.click register;
  Expect.to_contain_text "Registration successful." (Page.get_by_role page `Status);
  Expect.to_have_value "Aa1!aa" password;
  Page.evaluate page {js|() => {
    document.querySelector('#username').value = 'Alice Bob';
    document.querySelector('form').dispatchEvent(new Event('submit', {cancelable:true}));
  }|js} |> ignore;
  Expect.to_contain_text "Username must contain only ASCII letters and digits."
    (Page.get_by_role page `Status);
  Locator.fill "Alice2" username;
  Expect.to_be_empty (Page.get_by_role page `Status);
  Locator.click register;
  Expect.to_contain_text "Registration successful." (Page.get_by_role page `Status);
  Page.evaluate page {js|() => {
    document.querySelector('#password').value = 'Aaaaa1';
    document.querySelector('form').dispatchEvent(new Event('submit', {cancelable:true}));
  }|js} |> ignore;
  Expect.to_contain_text "Password needs at least 6 characters" (Page.get_by_role page `Status)

let guidance page =
  let username = Page.get_by_label page "Username" ~exact:true in
  let password = Page.get_by_label page "Password" ~exact:true in
  Expect.to_have_accessible_description_regex "/ASCII letters.*digits/" username;
  Expect.to_have_accessible_description_regex "/6 characters.*uppercase.*lowercase.*digit.*punctuation/" password;
  Expect.to_have_count 5 (Page.locator page "#password-requirements li");
  Expect.to_have_count 0 (Page.locator page "#password-requirements li[data-met=true]");
  Locator.fill "Aa1!aa" password;
  Expect.to_have_count 5 (Page.locator page "#password-requirements li[data-met=true]");
  Expect.to_contain_text "Met:" (Page.locator page "#password-requirements");
  Locator.fill "aaaa1!" password;
  Expect.to_have_count 4 (Page.locator page "#password-requirements li[data-met=true]");
  Expect.to_have_attribute "aria-invalid" ~value:"true" password;
  Locator.fill "Alice Bob" username;
  Expect.to_have_attribute "aria-invalid" ~value:"true" username;
  Expect.to_contain_text "Use only ASCII letters and digits." (Page.locator page "#username-error");
  Locator.fill "Alice1" username;
  Expect.to_have_attribute "aria-invalid" ~value:"false" username;
  Expect.to_be_empty (Page.locator page "#username-error")

let password_toggle page =
  let password = Page.get_by_label page "Password" ~exact:true in
  let register = Page.get_by_role page `Button ~name:"Register" ~exact:true in
  Locator.fill "Aa1!aa" password;
  Expect.to_have_attribute "type" ~value:"password" password;
  let show = Page.get_by_role page `Button ~name:"Show password" ~exact:true in
  Expect.to_have_attribute "type" ~value:"button" show;
  Locator.click show;
  Expect.to_have_attribute "type" ~value:"text" password;
  Expect.to_have_value "Aa1!aa" password;
  Expect.to_be_disabled register;
  let hide = Page.get_by_role page `Button ~name:"Hide password" ~exact:true in
  Expect.to_have_attribute "aria-pressed" ~value:"true" hide;
  Locator.press "Enter" hide;
  Expect.to_have_attribute "type" ~value:"password" password;
  Expect.to_have_value "Aa1!aa" password;
  Expect.to_have_attribute "aria-pressed" ~value:"false" show;
  Expect.to_be_empty (Page.get_by_role page `Status)

let responsive_layout page =
  List.iter (fun width ->
    Page.set_viewport_size page (width, 900);
    let fits = Page.evaluate page {js|() => {
      const card = document.querySelector('.card').getBoundingClientRect();
      const u = document.querySelector('#username').getBoundingClientRect();
      const p = document.querySelector('#password').getBoundingClientRect();
      const t = document.querySelector('#toggle-password').getBoundingClientRect();
      const b = document.querySelector('#register').getBoundingClientRect();
      return document.documentElement.scrollWidth <= innerWidth && card.x >= 12
        && card.right <= innerWidth - 12 && card.width <= 520
        && u.height >= 44 && p.height >= 44 && b.height >= 44
        && t.width >= 44 && t.height >= 44 && u.bottom < p.top && p.bottom < b.top
        && Math.abs(u.width - b.width) < 2;
    }|js} |> Js.to_bool in
    Alcotest.(check bool) (Printf.sprintf "layout at %d pixels" width) true fits
  ) [320; 375; 768; 1280];
  let username = Page.get_by_label page "Username" ~exact:true in
  Locator.focus username;
  let focus_visible = Page.evaluate page {js|() => {
    const style = getComputedStyle(document.activeElement);
    return style.outlineStyle !== 'none' && parseFloat(style.outlineWidth) >= 2;
  }|js} |> Js.to_bool in
  Alcotest.(check bool) "visible keyboard focus" true focus_visible;
  let save name =
    let channel = open_out_bin name in
    Fun.protect ~finally:(fun () -> close_out channel) (fun () ->
      output_string channel (Page.screenshot ~full_page:true page)) in
  save "desktop.png";
  Page.set_viewport_size page (375, 812);
  save "mobile.png";
  Locator.fill "Alice1" username;
  Locator.fill "Aa1!aa" (Page.get_by_label page "Password" ~exact:true);
  Locator.click (Page.get_by_role page `Button ~name:"Register" ~exact:true);
  Expect.to_contain_text "Registration successful." (Page.get_by_role page `Status)

let () = Alcotest.run ~argv (if headed then "Browser (headed Chromium)" else "Browser (headless Chromium)") ["registration", [
  Alcotest.test_case "page, accessible labels and disabled default" `Quick (with_page registration_page);
  Alcotest.test_case "live validation enables and disables Register" `Quick (with_page live_validation);
  Alcotest.test_case "success, server rejection and correction feedback" `Quick (with_page submission_feedback);
  Alcotest.test_case "accessible guidance and live password requirements" `Quick (with_page guidance);
  Alcotest.test_case "password visibility button preserves value and supports keyboard" `Quick (with_page password_toggle);
  Alcotest.test_case "responsive card, touch targets, focus and mobile registration" `Quick (with_page responsive_layout)
]]
