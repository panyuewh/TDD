let handler _socket _request _body =
  Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let listen ~sw ~net ~port =
  Eio.Net.listen net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, port))

let serve socket =
  Cohttp_eio.Server.run socket
    (Cohttp_eio.Server.make ~callback:handler ()) ~on_error:raise

let run ~net =
  Eio.Switch.run @@ fun sw -> serve (listen ~sw ~net ~port:5000)
