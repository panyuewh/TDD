let uppercase c = c >= 'A' && c <= 'Z'
let lowercase c = c >= 'a' && c <= 'z'
let digit c = c >= '0' && c <= '9'
let username value =
  value <> "" && String.for_all (fun c -> uppercase c || lowercase c || digit c) value
let punctuation c =
  (c >= '!' && c <= '/') || (c >= ':' && c <= '@')
  || (c >= '[' && c <= '`') || (c >= '{' && c <= '~')

let character_length value =
  String.fold_left (fun count c ->
    if Char.code c land 0xc0 = 0x80 then count else count + 1) 0 value

let password value =
  character_length value >= 6 && String.exists uppercase value
  && String.exists lowercase value && String.exists digit value
  && String.exists punctuation value
