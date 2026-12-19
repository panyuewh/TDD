let username value =
  value <> "" && String.for_all (function
    | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
    | _ -> false) value
let password value =
  let rec length index count =
    if index >= String.length value then count
    else
      let decoded = String.get_utf_8_uchar value index in
      length (index + Uchar.utf_decode_length decoded) (count + 1)
  in
  length 0 0 >= 6
  && String.exists (function 'A' .. 'Z' -> true | _ -> false) value
  && String.exists (function 'a' .. 'z' -> true | _ -> false) value
  && String.exists (function '0' .. '9' -> true | _ -> false) value
  && String.exists (function
    | '!' .. '/' | ':' .. '@' | '[' .. '`' | '{' .. '~' -> true
    | _ -> false) value
