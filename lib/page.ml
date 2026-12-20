let document title body =
  "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>"
  ^ title ^ "</title><style>" ^ Assets.style ^ "</style></head><body>" ^ body ^ "</body></html>"

let registration = document "Create Account"
  (Assets.registration ^ "<script>" ^ Assets.script ^ "</script>")

let confirmation = "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\"><title>Registration successful</title></head><body><main><h1>Registration successful</h1><p>Your registration is complete.</p></main></body></html>"
