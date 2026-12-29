let respond status content_type body =
  Cohttp_eio.Server.respond_string ~status
    ~headers:(Http.Header.of_list ["content-type", content_type; "cache-control", "no-store"])
    ~body ()

let result_page heading message =
  Printf.sprintf {|<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>%s</title><link rel="stylesheet" href="/style.css"></head><body><main class="card result"><h1>%s</h1><p>%s</p><a class="return-link" href="/">Try again</a></main></body></html>|}
    heading heading message

let decode value = Uri.pct_decode (String.map (function '+' -> ' ' | c -> c) value)

let submission body =
  let fields = String.split_on_char '&' body |> List.map (fun field ->
    match String.index_opt field '=' with
    | None -> decode field, ""
    | Some index -> decode (String.sub field 0 index),
        decode (String.sub field (index + 1) (String.length field - index - 1))) in
  let values name = List.filter_map (fun (key, value) -> if key = name then Some value else None) fields in
  match values "username", values "password" with
  | (_ :: _ :: _), _ | _, (_ :: _ :: _) -> Error "Submit each username and password field once."
  | users, passwords ->
      let user = match users with [value] -> value | _ -> "" in
      let password = match passwords with [value] -> value | _ -> "" in
      if not (Validation.username_valid user) then
        Error "Username is required and must contain only ASCII letters and numbers, without spaces."
      else if not (Validation.password_valid password) then
        Error "Password needs at least 6 characters, one uppercase letter, one lowercase letter, one number and one ASCII punctuation character. Whitespace does not count as punctuation."
      else Ok ()

let handler _connection request body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" -> respond `OK "text/html; charset=utf-8" Assets.html
  | `GET, "/style.css" -> respond `OK "text/css; charset=utf-8" Assets.css
  | `GET, "/app.js" -> respond `OK "text/javascript; charset=utf-8" Assets.js
  | `POST, "/register" ->
      let outcome =
        try submission Eio.Buf_read.(of_flow ~max_size:1000000 body |> take_all)
        with Invalid_argument _ | Eio.Buf_read.Buffer_limit_exceeded -> Error "The submitted form could not be read. Please try again."
      in
      (match outcome with
       | Error message -> respond `Bad_request "text/html; charset=utf-8"
           (result_page "Registration unsuccessful" message)
       | Ok () -> respond `OK "text/html; charset=utf-8"
           (result_page "Registration successful" "Your registration has been accepted."))
  | _ -> respond `Not_found "text/plain; charset=utf-8" "Not found"

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun error -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string error))
