let username value =
  value <> "" && String.for_all (function
    | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
    | _ -> false) value
let password _ = false
