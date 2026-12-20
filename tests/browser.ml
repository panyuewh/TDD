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

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "registration heading" `Quick registration_page;
  Alcotest.test_case "accessible initial form" `Quick initial_form]]
