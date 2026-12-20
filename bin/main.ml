let () =
  Eio_main.run @@ fun env ->
  Eio.Switch.run @@ fun sw ->
  let socket = Eio.Net.listen env#net ~sw ~backlog:128 ~reuse_addr:true
    (`Tcp (Eio.Net.Ipaddr.V4.loopback, 5000)) in
  Printf.printf "Listening on http://127.0.0.1:5000\n%!";
  Registration_app.Server.run socket
