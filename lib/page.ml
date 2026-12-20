let registration =
  Str.global_replace (Str.regexp_string "{{style}}") Assets.style Assets.registration
