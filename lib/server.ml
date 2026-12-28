let respond status content_type body =
  Cohttp_eio.Server.respond_string ~status
    ~headers:(Http.Header.of_list ["content-type", content_type; "cache-control", "no-store"])
    ~body ()

let handler _connection request _body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" -> respond `OK "text/html; charset=utf-8" Assets.html
  | `GET, "/style.css" -> respond `OK "text/css; charset=utf-8" Assets.css
  | `GET, "/app.js" -> respond `OK "text/javascript; charset=utf-8" Assets.js
  | _ -> respond `Not_found "text/plain; charset=utf-8" "Not found"

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun error -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string error))
