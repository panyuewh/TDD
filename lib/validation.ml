let username value =
  value <> "" && String.for_all (function
    | 'a' .. 'z' | 'A' .. 'Z' | '0' .. '9' -> true
    | _ -> false) value

let password value =
  let length = ref 0 in
  String.iter (fun byte -> if Char.code byte land 0xc0 <> 0x80 then incr length) value;
  let has low high = String.exists (fun c -> c >= low && c <= high) value in
  String.is_valid_utf_8 value && !length >= 6 && has 'A' 'Z' && has 'a' 'z' && has '0' '9'
  && (has '!' '/' || has ':' '@' || has '[' '`' || has '{' '~')
