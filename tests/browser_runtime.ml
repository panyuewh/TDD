let setup () =
  let rec find_cache directory =
    let cache = Filename.concat directory ".runtime/cache" in
    if Sys.file_exists cache then Some cache
    else let parent = Filename.dirname directory in
      if parent = directory then None else find_cache parent
  in
  (match find_cache (Sys.getcwd ()) with
   | None -> ()
   | Some cache ->
       Unix.putenv "PLAYWRIGHT_OCAML_DRIVER" (Filename.concat cache "ocaml-playwright/driver-1.65.0");
       Unix.putenv "PLAYWRIGHT_BROWSERS_PATH" (Filename.concat cache "ms-playwright"));
  Unix.putenv "NODE_USE_ENV_PROXY" "0";
