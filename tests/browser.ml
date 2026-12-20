open Playwright
let registration_page () =
  Registration_test_support.Browser_support.with_page @@ fun page url ->
  ignore (Page.goto page url);
  Expect.to_be_visible (Page.get_by_role page `Heading ~name:"Create Account")
let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "Create Account heading" `Quick registration_page]]
