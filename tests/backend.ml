let username_tests =
  [ "mixed ASCII letters and digits", "Alice123", true;
    "ASCII letters alone", "AZaz", true;
    "ASCII digits alone", "0123456789", true;
    "empty username", "", false;
    "space", "Alice Smith", false;
    "tab", "Alice\t123", false;
    "newline", "Alice\n123", false;
    "punctuation", "Alice_123", false;
    "accented letter", "Al\195\175ce", false;
    "non-ASCII digits", "\217\161\217\162", false ]
  |> List.map (fun (name, username, expected) ->
         Alcotest.test_case name `Quick (fun () ->
             Alcotest.(check bool) name expected
               (Registration_app.Validation.valid_username username)))

let () = Alcotest.run "Backend" [ "username", username_tests ]
