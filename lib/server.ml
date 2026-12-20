let handler _socket request _body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list [ "content-type", "text/html; charset=utf-8" ])
        ~body:Page.registration ()
  | `GET, "/register.js" ->
      Cohttp_eio.Server.respond_string ~status:`OK
        ~headers:(Http.Header.of_list [ "content-type", "text/javascript; charset=utf-8" ])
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
