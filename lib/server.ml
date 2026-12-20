let decode_form encoded =
  let decode value = Uri.pct_decode (String.map (fun c -> if c = '+' then ' ' else c) value) in
  String.split_on_char '&' encoded |> List.map (fun field ->
    match String.index_opt field '=' with
    | None -> decode field, ""
    | Some index -> decode (String.sub field 0 index),
        decode (String.sub field (index + 1) (String.length field - index - 1)))

let field name fields =
  match List.filter (fun (key, _) -> key = name) fields with
  | [_, value] -> value
  | _ -> ""

let handler _socket request body =
  match Http.Request.meth request, Http.Request.resource request with
  | `GET, "/" -> Cohttp_eio.Server.respond_string ~status:`OK
      ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"])
      ~body:Page.registration ()
  | `POST, "/" ->
      (try
      let fields = decode_form (Eio.Buf_read.take_all (Eio.Buf_read.of_flow body ~max_size:65536)) in
      let valid = Validation.username (field "username" fields)
        && Validation.password (field "password" fields) in
      if valid then Cohttp_eio.Server.respond_string ~status:`OK ~body:Page.confirmation
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"]) ()
      else Cohttp_eio.Server.respond_string ~status:`Bad_request ~body:Page.rejection
        ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"]) ()
      with Eio.Buf_read.Buffer_limit_exceeded ->
        Cohttp_eio.Server.respond_string ~status:`Request_entity_too_large
          ~headers:(Http.Header.of_list ["content-type", "text/html; charset=utf-8"])
          ~body:Page.rejection ())
  | _ -> Cohttp_eio.Server.respond_string ~status:`Not_found ~body:"Not found" ()

let run socket =
  Cohttp_eio.Server.run socket (Cohttp_eio.Server.make ~callback:handler ())
    ~on_error:(fun ex -> Printf.eprintf "HTTP error: %s\n%!" (Printexc.to_string ex))
