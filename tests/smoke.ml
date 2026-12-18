let () = Alcotest.run "OCaml prerequisite" ["runtime", [
  Alcotest.test_case "OCaml 5.2 or newer" `Quick (fun () ->
    Scanf.sscanf Sys.ocaml_version "%d.%d" (fun major minor ->
      Alcotest.(check bool) "supported compiler" true (major > 5 || major = 5 && minor >= 2)))
]]
