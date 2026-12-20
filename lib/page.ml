let registration =
  Assets.registration
  |> Str.global_substitute (Str.regexp_string "{{style}}") (fun _ -> Assets.style)
  |> Str.global_substitute (Str.regexp_string "{{script}}") (fun _ -> Assets.script)
