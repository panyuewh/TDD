#!/bin/sh
# Runtime versions match the Playwright source revision pinned in dune-project.
set -eu
project_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
runtime_cache="$project_dir/.runtime/cache"
shared_cache=${XDG_CACHE_HOME:-"$HOME/.cache"}
driver_dir="$runtime_cache/ocaml-playwright/driver-1.65.0"
browser_dir="$runtime_cache/ms-playwright/chromium-1254"
command -v node >/dev/null
node_major=$(node --version | cut -d. -f1 | tr -d v)
if [ "$node_major" -lt 20 ]; then
  echo 'Node.js 20 or newer is required.' >&2
  exit 1
fi
command -v curl >/dev/null
command -v openssl >/dev/null
command -v unzip >/dev/null
command -v tar >/dev/null
setup_temp=$(mktemp -d)
trap 'rm -rf "$setup_temp"' EXIT HUP INT TERM
mkdir -p "$runtime_cache/ocaml-playwright" "$runtime_cache/ms-playwright"
if [ ! -e "$driver_dir" ] && [ -f "$shared_cache/ocaml-playwright/driver-1.65.0/package/cli.js" ]; then
  ln -s "$shared_cache/ocaml-playwright/driver-1.65.0" "$driver_dir"
fi
if [ ! -f "$driver_dir/package/cli.js" ]; then
  curl --proxy socks5h://127.0.0.1:1080 -fL --retry 3 \
    https://registry.npmjs.org/playwright-core/-/playwright-core-1.65.0.tgz \
    -o "$setup_temp/driver.tgz"
  actual_checksum=$(openssl dgst -sha512 -binary "$setup_temp/driver.tgz" | openssl base64 -A)
  expected_checksum='vNSKgH6YqtN7cdT/L334zo0a+YwkrpicyrHJlWWPIm/Q+Nn2SWInil01oT0mbu96U4GgoRtCYQD9CzJQgju+lA=='
  if [ "$actual_checksum" != "$expected_checksum" ]; then
    echo 'Playwright driver checksum mismatch.' >&2
    exit 1
  fi
  mkdir -p "$driver_dir"
  tar -xzf "$setup_temp/driver.tgz" -C "$driver_dir"
fi
if [ ! -e "$browser_dir" ] && [ -x "$shared_cache/ms-playwright/chromium-1254/chrome-linux64/chrome" ]; then
  ln -s "$shared_cache/ms-playwright/chromium-1254" "$browser_dir"
fi
if [ ! -x "$browser_dir/chrome-linux64/chrome" ]; then
  curl --proxy socks5h://127.0.0.1:1080 -fL --retry 3 \
    https://cdn.playwright.dev/builds/cft/158.0.8127.18/linux64/chrome-linux64.zip \
    -o "$setup_temp/chromium.zip"
  mkdir -p "$browser_dir"
  unzip -q "$setup_temp/chromium.zip" -d "$browser_dir"
fi
export XDG_CACHE_HOME="$runtime_cache"
export PLAYWRIGHT_BROWSERS_PATH="$runtime_cache/ms-playwright"
export NODE_USE_ENV_PROXY=0
dune exec -- ocaml-playwright --version
dune exec tests/smoke.exe -- --verbose
dune exec tests/prerequisite.exe -- --headed --verbose
