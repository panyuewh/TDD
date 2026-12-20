let handler _socket request _body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" ->
      Cohttp_eio.Server.respond_string ~status:`OK ~body:Page.registration
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"]) ()
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun ex -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string ex))
