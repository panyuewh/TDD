let ascii_letter = function 'A' .. 'Z' | 'a' .. 'z' -> true | _ -> false
let digit = function '0' .. '9' -> true | _ -> false
let username value = value <> "" && String.for_all (fun char -> ascii_letter char || digit char) value
