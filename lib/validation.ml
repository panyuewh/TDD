let username_valid value =
  String.length value > 0 && String.for_all (function
    | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
    | _ -> false) value

let password_valid _ = false
