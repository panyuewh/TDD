let handler _socket _request _body =
  Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun ex -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string ex))
