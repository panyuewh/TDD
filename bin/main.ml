let () =
  let port = ref 5000 in
  Arg.parse ["--port", Arg.Set_int port, "Listening port (default 5000)"]
    (fun _ -> ()) "registration";
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Registration_app.Server.listen ~sw env#net !port in
  Printf.printf "Registration listening on http://127.0.0.1:%d\n%!" !port;
  Registration_app.Server.run socket
