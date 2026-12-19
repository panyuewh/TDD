let handle ~meth:(_ : Cohttp.Code.meth) ~path:_ ~body:_ =
  ((`Not_found : Cohttp.Code.status_code), "text/plain; charset=utf-8", "Not found")
