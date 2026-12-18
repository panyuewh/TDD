let check_mode ~argv ~headed_env expected expected_args =
  let headed, args = Browser_test_support.Browser_config.parse ~argv ~headed_env in
  Alcotest.(check bool) "headed mode" expected headed;
  Alcotest.(check (list string)) "remaining runner arguments" expected_args (Array.to_list args)

let default () =
  check_mode ~argv:[|"browser"; "--verbose"|] ~headed_env:None false ["browser"; "--verbose"]
let flag () =
  check_mode ~argv:[|"browser"; "--headed"; "--verbose"|] ~headed_env:None true ["browser"; "--verbose"];
  check_mode ~argv:[|"browser"; "--headed"; "--headed"|] ~headed_env:(Some "0") true ["browser"]
let environment () =
  List.iter (fun value -> check_mode ~argv:[|"browser"|] ~headed_env:(Some value) true ["browser"]) ["1"; "true"]
let disabled_environment () =
  List.iter (fun value -> check_mode ~argv:[|"browser"|] ~headed_env:(Some value) false ["browser"]) ["0"; "false"; ""]

let () = Alcotest.run "Browser configuration" ["mode", [
  Alcotest.test_case "headless by default" `Quick default;
  Alcotest.test_case "--headed selects headed mode and is consumed" `Quick flag;
  Alcotest.test_case "environment selects headed mode" `Quick environment;
  Alcotest.test_case "disabled environment stays headless" `Quick disabled_environment
]]
