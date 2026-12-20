let valid_username username =
  String.length username > 0
  && String.for_all
       (function 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true | _ -> false)
       username
