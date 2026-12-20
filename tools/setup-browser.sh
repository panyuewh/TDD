#!/bin/sh
set -eu
project=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cache="$project/.runtime/cache"
driver="$cache/ocaml-playwright/driver-1.65.0"
browser="$cache/ms-playwright/chromium-1254"
node_major=$(node --version | cut -d. -f1 | tr -d v)
test "$node_major" -ge 20
shared=${XDG_CACHE_HOME:-"$HOME/.cache"}
mkdir -p "$cache/ocaml-playwright" "$cache/ms-playwright"
if [ ! -e "$driver" ] && [ -f "$shared/ocaml-playwright/driver-1.65.0/package/cli.js" ]; then
  ln -s "$shared/ocaml-playwright/driver-1.65.0" "$driver"
fi
if [ ! -e "$browser" ] && [ -x "$shared/ms-playwright/chromium-1254/chrome-linux64/chrome" ]; then
  ln -s "$shared/ms-playwright/chromium-1254" "$browser"
fi
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT HUP INT TERM
if [ ! -f "$driver/package/cli.js" ]; then
  curl --proxy socks5h://127.0.0.1:1080 -fL --retry 3 https://registry.npmjs.org/playwright-core/-/playwright-core-1.65.0.tgz -o "$temp/driver.tgz"
  mkdir -p "$driver"
  tar -xzf "$temp/driver.tgz" -C "$driver"
fi
if [ ! -x "$browser/chrome-linux64/chrome" ]; then
  curl --proxy socks5h://127.0.0.1:1080 -fL --retry 3 https://cdn.playwright.dev/builds/cft/158.0.8127.18/linux64/chrome-linux64.zip -o "$temp/browser.zip"
  mkdir -p "$browser"
  unzip -q "$temp/browser.zip" -d "$browser"
fi
export PLAYWRIGHT_OCAML_DRIVER="$driver" PLAYWRIGHT_BROWSERS_PATH="$cache/ms-playwright" NODE_USE_ENV_PROXY=0
cd "$project"
dune exec tests/prerequisite.exe -- --verbose
