let valid_username value =
  value <> "" && String.for_all (function
    | 'A'..'Z' | 'a'..'z' | '0'..'9' -> true
    | _ -> false) value

let character_count value =
  let rec count offset total =
    if offset = String.length value then Some total
    else
      let decoded = String.get_utf_8_uchar value offset in
      if Uchar.utf_decode_is_valid decoded then
        count (offset + Uchar.utf_decode_length decoded) (total + 1)
      else None
  in
  count 0 0

let valid_password value =
  let has predicate = String.exists predicate value in
  let length_valid = match character_count value with Some n -> n >= 6 | None -> false in
  length_valid && has (function 'A'..'Z' -> true | _ -> false)
  && has (function 'a'..'z' -> true | _ -> false)
  && has (function '0'..'9' -> true | _ -> false)
  && has (function '!'..'/' | ':'..'@' | '['..'`' | '{'..'~' -> true | _ -> false)
