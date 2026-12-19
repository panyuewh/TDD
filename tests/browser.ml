open Playwright

let headed, argv = Browser_test_support.Browser_config.current ()
let with_page = Registration_test_support.Browser_support.with_page ~headed

let registration_page page =
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create account" ~exact:true);
  Expect.to_be_visible (Page.get_by_label page "Username" ~exact:true);
  Expect.to_be_visible (Page.get_by_label page "Password" ~exact:true);
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register" ~exact:true)

let () = Alcotest.run ~argv "Real Chromium browser" [
  "registration", [
    Alcotest.test_case "page labels and disabled default" `Quick (with_page registration_page)
  ]
]
