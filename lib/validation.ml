let username_valid value =
  String.length value > 0 && String.for_all (function
    | 'A' .. 'Z' | 'a' .. 'z' | '0' .. '9' -> true
    | _ -> false) value

let character_count value =
  let rec count offset total =
    if offset = String.length value then Some total
    else
      let decoded = String.get_utf_8_uchar value offset in
      if not (Uchar.utf_decode_is_valid decoded) then None
      else count (offset + Uchar.utf_decode_length decoded) (total + 1)
  in count 0 0

let password_valid value =
  let has predicate = String.exists predicate value in
  match character_count value with
  | Some length -> length >= 6
      && has (function 'A' .. 'Z' -> true | _ -> false)
      && has (function 'a' .. 'z' -> true | _ -> false)
      && has (function '0' .. '9' -> true | _ -> false)
      && has (function '!' .. '/' | ':' .. '@' | '[' .. '`' | '{' .. '~' -> true | _ -> false)
  | None -> false
