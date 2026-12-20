let ascii_letter = function 'A' .. 'Z' | 'a' .. 'z' -> true | _ -> false
let digit = function '0' .. '9' -> true | _ -> false
let username value = value <> "" && String.for_all (fun char -> ascii_letter char || digit char) value

let character_count value =
  let rec count index total =
    if index >= String.length value then total
    else let decoded = String.get_utf_8_uchar value index in
      if not (Uchar.utf_decode_is_valid decoded) then 0
      else count (index + Uchar.utf_decode_length decoded) (total + 1)
  in count 0 0

let punctuation = function '!' .. '/' | ':' .. '@' | '[' .. '`' | '{' .. '~' -> true | _ -> false
let password value =
  character_count value >= 6
  && String.exists (function 'A' .. 'Z' -> true | _ -> false) value
  && String.exists (function 'a' .. 'z' -> true | _ -> false) value
  && String.exists digit value && String.exists punctuation value
