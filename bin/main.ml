let () = Eio_main.run @@ fun env -> Registration_app.Server.run ~net:env#net
