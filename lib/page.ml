let registration =
  Assets.registration
  |> Str.global_substitute (Str.regexp_string "{{style}}") (fun _ -> Assets.style)
  |> Str.global_substitute (Str.regexp_string "{{script}}") (fun _ -> Assets.script)

let confirmation =
  Str.global_substitute (Str.regexp_string "{{style}}") (fun _ -> Assets.style) Assets.confirmation

let rejection = Printf.sprintf {|<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Check your details</title><style>%s</style></head>
<body><main class="card"><h1>Check your details</h1>
<p>Your username must use ASCII letters and numbers only.</p>
<p>Your password needs at least 6 characters, an uppercase letter, a lowercase letter, a number and an ASCII punctuation mark. Whitespace doesn't count as punctuation.</p>
<a class="register" href="/">Try again</a></main></body></html>|} Assets.style
