open Playwright
let with_page = Test_support.Fixture.with_page
let loc page selector = Page.locator page selector
let initial () = with_page @@ fun page _ ->
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account");
  List.iter (fun label -> Expect.to_be_visible (Page.get_by_label page label)) ["Username"; "Password"];
  List.iter (fun id -> Expect.to_have_attribute_present "required" (loc page id)) ["#username"; "#password"];
  Expect.to_have_attribute "name" ~value:"username" (loc page "#username");
  Expect.to_have_attribute "name" ~value:"password" (loc page "#password");
  Expect.to_have_attribute "type" ~value:"password" (loc page "#password");
  Expect.to_have_attribute "method" ~value:"post" (loc page "form");
  Expect.to_have_attribute "action" ~value:"/register" (loc page "form");
  Expect.to_be_disabled (Page.get_by_role page `Button ~name:"Register")

let () = Alcotest.run "Registration Chromium" ["form", [Alcotest.test_case "initial accessible form" `Quick initial]]
