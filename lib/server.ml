let listen ~sw net port =
  Eio.Net.listen net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, port))

let run ?stop socket =
  let callback _ request body =
    let body = Eio.Buf_read.(parse_exn take_all body ~max_size:1_048_576) in
    let status, content_type, body = Http_app.handle
      ~meth:(Cohttp.Request.meth request)
      ~path:(Uri.path (Cohttp.Request.uri request)) ~body in
    Cohttp_eio.Server.respond_string ~status ~body
      ~headers:(Cohttp.Header.of_list ["content-type", content_type]) () in
  Cohttp_eio.Server.run ?stop socket (Cohttp_eio.Server.make ~callback ())
    ~on_error:(fun ex -> Format.eprintf "%a@." Eio.Exn.pp ex)
