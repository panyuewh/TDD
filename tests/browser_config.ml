let parse ~argv ~headed_env:_ = (false, argv)

let current () =
  parse ~argv:Sys.argv ~headed_env:(Sys.getenv_opt "REGISTRATION_HEADED")
