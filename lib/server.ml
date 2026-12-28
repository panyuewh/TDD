let respond status content_type body =
  Cohttp_eio.Server.respond_string ~status
    ~headers:(Http.Header.of_list ["content-type", content_type; "cache-control", "no-store"])
    ~body ()

let handler _connection _request _body = respond `OK "text/html; charset=utf-8" ""

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun error -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string error))
