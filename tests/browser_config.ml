let parse ~argv ~headed_env =
  let has_flag = Array.exists (( = ) "--headed") argv in
  let from_env = match headed_env with Some ("1" | "true") -> true | _ -> false in
  let args = Array.to_list argv |> List.filter (( <> ) "--headed") |> Array.of_list in
  (has_flag || from_env, args)

let current () =
  parse ~argv:Sys.argv ~headed_env:(Sys.getenv_opt "REGISTRATION_HEADED")
