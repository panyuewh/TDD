let valid_username username =
  String.length username > 0
  && String.for_all
       (function 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true | _ -> false)
       username

let valid_password password =
  let rec unicode_length offset length =
    if offset = String.length password then length
    else
      let decoded = String.get_utf_8_uchar password offset in
      unicode_length (offset + Uchar.utf_decode_length decoded) (length + 1)
  in
  let contains predicate = String.exists predicate password in
  unicode_length 0 0 >= 6
  && contains (function 'A' .. 'Z' -> true | _ -> false)
  && contains (function 'a' .. 'z' -> true | _ -> false)
  && contains (function '0' .. '9' -> true | _ -> false)
  && contains
       (function
         | '!' .. '/' | ':' .. '@' | '[' .. '`' | '{' .. '~' -> true
         | _ -> false)
