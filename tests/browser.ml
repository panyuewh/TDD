let registration_page () =
  Browser_support.with_page @@ fun page ->
  Playwright.Expect.to_be_visible ~timeout:2000.
    (Playwright.Page.get_by_role page `Heading ~level:1 ~name:"Create Account" ~exact:true)

let () = Alcotest.run "Registration browser" ["page", [
  Alcotest.test_case "registration heading" `Quick registration_page]]
