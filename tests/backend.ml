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

let password_tests =
  [ "six characters", "Aa1!bc", true;
    "longer password", "Password1!", true;
    "underscore punctuation", "Aa1_bc", true;
    "tilde punctuation", "Aa1~bc", true;
    "empty password", "", false;
    "five characters", "Aa1!b", false;
    "missing uppercase", "aa1!bc", false;
    "missing lowercase", "AA1!BC", false;
    "missing digit", "AaB!bc", false;
    "missing punctuation", "Aa12bc", false;
    "space is not punctuation", "Aa1 bc", false;
    "tab is not punctuation", "Aa1\tbc", false;
    "newline is not punctuation", "Aa1\nbc", false;
    "non-ASCII punctuation", "Aa1\226\128\148bc", false;
    "five Unicode characters", "Aa1!\195\169", false;
    "six Unicode characters", "Aa1!\195\169\195\169", true;
    "whitespace with punctuation", "Aa1! b", true ]
  |> List.map (fun (name, password, expected) ->
         Alcotest.test_case name `Quick (fun () ->
             Alcotest.(check bool) name expected
               (Registration_app.Validation.valid_password password)))

let () =
  Alcotest.run "Backend"
    [ "username", username_tests; "password", password_tests ]
