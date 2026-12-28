let upper = function 'A' .. 'Z' -> true | _ -> false
let lower = function 'a' .. 'z' -> true | _ -> false
let digit = function '0' .. '9' -> true | _ -> false

let username_valid value =
  value <> "" && String.for_all (fun c -> upper c || lower c || digit c) value

let password_valid _ = false
