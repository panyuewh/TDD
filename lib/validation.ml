let upper = function 'A' .. 'Z' -> true | _ -> false
let lower = function 'a' .. 'z' -> true | _ -> false
let digit = function '0' .. '9' -> true | _ -> false

let username_valid value =
  value <> "" && String.for_all (fun c -> upper c || lower c || digit c) value

let punctuation c =
  let n = Char.code c in
  n >= 33 && n <= 47 || n >= 58 && n <= 64 ||
  n >= 91 && n <= 96 || n >= 123 && n <= 126

let character_count value =
  let rec loop offset count =
    if offset = String.length value then Some count else
    let decoded = String.get_utf_8_uchar value offset in
    if not (Uchar.utf_decode_is_valid decoded) then None else
    loop (offset + Uchar.utf_decode_length decoded) (count + 1)
  in loop 0 0

let password_valid value =
  (match character_count value with Some count -> count >= 6 | None -> false) &&
  List.for_all (fun predicate -> String.exists predicate value)
    [upper; lower; digit; punctuation]
