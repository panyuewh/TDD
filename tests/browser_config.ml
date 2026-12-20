let parse ~argv ~headed_env =
  let has_flag = Array.exists (( = ) "--headed") argv in
  let from_env = match headed_env with Some ("1" | "true") -> true | _ -> false in
  let args = Array.to_list argv |> List.filter (( <> ) "--headed") |> Array.of_list in
  (has_flag || from_env, args)

let configure_runtime () =
  let rec find_cache dir =
    let cache = Filename.concat dir ".runtime/cache" in
    if Sys.file_exists cache then Some cache
    else
      let parent = Filename.dirname dir in
      if parent = dir then None else find_cache parent
  in
  Option.iter
    (fun cache ->
      Unix.putenv "XDG_CACHE_HOME" cache;
      Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright"))
    (find_cache (Sys.getcwd ()))

let current () =
  configure_runtime ();
  parse ~argv:Sys.argv ~headed_env:(Sys.getenv_opt "REGISTRATION_HEADED")
