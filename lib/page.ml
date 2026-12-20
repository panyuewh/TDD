let document title body =
  "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>"
  ^ title ^ "</title><style>" ^ Assets.style ^ "</style></head><body>" ^ body ^ "</body></html>"

let registration = document "Create Account"
  (Assets.registration ^ "<script>" ^ Assets.script ^ "</script>")

let confirmation = document "Registration successful" Assets.confirmation
