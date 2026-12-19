let handle ~meth ~path ~body:_ =
  match meth, path with
  | `GET, "/" -> ((`OK : Cohttp.Code.status_code), "text/html; charset=utf-8", Assets.html)
  | _ -> (`Not_found, "text/plain; charset=utf-8", "Not found")
