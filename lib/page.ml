let with_style template =
  Str.global_substitute (Str.regexp_string "{{style}}")
    (fun _ -> Assets.style) template

let registration =
  with_style Assets.registration
  |> Str.global_substitute (Str.regexp_string "{{script}}")
       (fun _ -> Assets.script)

let confirmation = with_style Assets.confirmation
let rejection = with_style Assets.rejection
