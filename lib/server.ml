let result_page ~success =
  let heading, message =
    if success then "Registration successful", "Your registration has been accepted."
    else "Registration unsuccessful", "Please check your username and password. Use ASCII letters and digits for the username and follow all password requirements."
  in
  Printf.sprintf {|<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>%s</title><link rel="stylesheet" href="/style.css"></head>
<body><main><h1>%s</h1><p>%s</p><a href="/">Back to registration</a></main></body></html>|}
    heading heading message

let html_response ~status ~body =
  Cohttp_eio.Server.respond_string ~status
    ~headers:(Http.Header.of_list [ "content-type", "text/html; charset=utf-8" ])
    ~body ()

let handler _socket request body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" ->
      html_response ~status:`OK ~body:Page.registration
  | `POST, "/register" ->
      let decode value =
        Uri.pct_decode (String.map (function '+' -> ' ' | c -> c) value)
      in
      let fields = Eio.Flow.read_all body |> String.split_on_char '&'
        |> List.map (fun pair ->
            match String.index_opt pair '=' with
            | None -> decode pair, ""
            | Some index ->
                decode (String.sub pair 0 index),
                decode (String.sub pair (index + 1) (String.length pair - index - 1))) in
      let field name =
        Option.value (List.assoc_opt name fields) ~default:""
      in
      let success = Validation.valid_username (field "username")
          && Validation.valid_password (field "password") in
      html_response ~status:(if success then `OK else `Bad_request)
        ~body:(result_page ~success)
  | `GET, "/register.js" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list [ "content-type", "text/javascript; charset=utf-8" ])
        ~body:Script.registration ()
  | `GET, "/style.css" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list [ "content-type", "text/css; charset=utf-8" ])
        ~body:Style.registration ()
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let listen ~sw ~net ~port =
  Eio.Net.listen net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, port))

let serve socket =
  Cohttp_eio.Server.run socket
    (Cohttp_eio.Server.make ~callback:handler ()) ~on_error:raise

let run ~net =
  Eio.Switch.run @@ fun sw -> serve (listen ~sw ~net ~port:5000)
