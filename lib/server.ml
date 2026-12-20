let field fields name =
  match List.assoc_opt name fields with
  | Some values -> String.concat "," values
  | None -> ""

let handler _socket request body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"])
        ~body:Page.registration ()
  | `POST, "/register" ->
      let fields = Uri.query_of_encoded (Eio.Flow.read_all body) in
      let username = field fields "username" in
      if not (Validation.valid_username username) then
        Cohttp_eio.Server.respond_string ~status:`Bad_request
          ~body:"Username is required and may contain only ASCII letters and digits." ()
      else if not (Validation.valid_password (field fields "password")) then
        Cohttp_eio.Server.respond_string ~status:`Bad_request
          ~body:"Password must have at least 6 characters, uppercase and lowercase letters, a digit, and ASCII punctuation." ()
      else Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"])
        ~body:Confirmation.registration ()
  | `GET, "/style.css" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list ["content-type", "text/css; charset=utf-8"])
        ~body:Style.registration ()
  | `GET, "/register.js" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list ["content-type", "text/javascript; charset=utf-8"])
        ~body:Script.registration ()
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let listen ~sw ~net ~port =
  Eio.Net.listen net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, port))

let serve socket =
  Cohttp_eio.Server.run socket
    (Cohttp_eio.Server.make ~callback:handler ()) ~on_error:raise

let run ~net =
  Eio.Switch.run @@ fun sw -> serve (listen ~sw ~net ~port:5000)
