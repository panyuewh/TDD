let registration body =
  let fields = Uri.query_of_encoded body in
  let field name =
    match List.concat_map (fun (key, values) -> if key = name then values else []) fields with
    | [value] -> value
    | _ -> ""
  in
  let json status message = status, "application/json; charset=utf-8", message in
  if not (Validation.username (field "username")) then
    json `Bad_request {|{"success":false,"message":"Username is required and must contain only ASCII letters and digits."}|}
  else if not (Validation.password (field "password")) then
    json `Bad_request {|{"success":false,"message":"Password needs at least 6 characters, an uppercase ASCII letter, a lowercase ASCII letter, a digit and ASCII punctuation."}|}
  else json `OK {|{"success":true,"message":"Registration successful."}|}

let handle ~meth ~path ~body =
  match meth, path with
  | `GET, "/" -> ((`OK : Cohttp.Code.status_code), "text/html; charset=utf-8", Assets.html)
  | `GET, "/register.js" -> (`OK, "text/javascript; charset=utf-8", Script.contents)
  | `GET, "/style.css" -> (`OK, "text/css; charset=utf-8", Stylesheet.contents)
  | `POST, "/register" -> registration body
  | _ -> (`Not_found, "text/plain; charset=utf-8", "Not found")
