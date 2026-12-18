let handle ~meth:_ ~path:_ ~body:_ =
  (`Not_found, "text/plain; charset=utf-8", "Not found")
