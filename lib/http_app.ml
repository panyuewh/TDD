let handle ~meth ~path ~body:_ =
  match meth, path with
  | `GET, "/" -> (`OK, "text/html; charset=utf-8", Assets.html)
  | `GET, "/register.js" -> (`OK, "text/javascript; charset=utf-8", Script.contents)
  | `GET, "/style.css" -> (`OK, "text/css; charset=utf-8", Stylesheet.contents)
  | _ -> (`Not_found, "text/plain; charset=utf-8", "Not found")
