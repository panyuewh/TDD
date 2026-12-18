let uppercase c = c >= 'A' && c <= 'Z'
let lowercase c = c >= 'a' && c <= 'z'
let digit c = c >= '0' && c <= '9'
let username value =
  value <> "" && String.for_all (fun c -> uppercase c || lowercase c || digit c) value
let password _ = false
