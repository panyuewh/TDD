let handler _socket request body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" ->
      Cohttp_eio.Server.respond_string ~status:`OK ~body:Page.registration
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"]) ()
  | `POST, "/" ->
      let fields = Uri.query_of_encoded (Eio.Buf_read.(parse_exn take_all) body ~max_size:65536) in
      let present name = match List.assoc_opt name fields with Some [value] -> value <> "" | _ -> false in
      if present "username" && present "password" then
        Cohttp_eio.Server.respond_string ~status:`OK ~body:Page.confirmation
          ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"]) ()
      else Cohttp_eio.Server.respond_string ~status:`Bad_request ~body:"Username and password are required." ()
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun ex -> Printf.eprintf "HTTP connection error: %s\n%!" (Printexc.to_string ex))
