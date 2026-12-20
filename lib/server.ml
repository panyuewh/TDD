let handler _socket request _body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" -> Cohttp_eio.Server.respond_string ~status:`OK
      ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"])
      ~body:"<!doctype html><html><head><title>Registration</title></head><body></body></html>" ()
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun ex -> Printf.eprintf "HTTP error: %s\n%!" (Printexc.to_string ex))
