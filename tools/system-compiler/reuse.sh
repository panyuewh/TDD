#!/bin/sh
set -eu
compiler=$(command -v ocamlc)
version=$("$compiler" -version)
test "$version" = 5.5.2 || { echo "Expected preinstalled OCaml 5.5.2, got $version" >&2; exit 1; }
compiler_prefix=$(CDPATH= cd -- "$(dirname "$compiler")/.." && pwd)
test -f "$compiler_prefix/share/ocaml/clone" || { echo 'Installed compiler clone script is missing' >&2; exit 1; }
echo "Reusing OCaml $version from $compiler_prefix"
mkdir -p "$1"
printf '%s\n' 'cd "$src" && cp -pf "$@" "$dest/"' > "$1/clone-files"
sh "$compiler_prefix/share/ocaml/clone" "$compiler_prefix" "$1"
rm -f "$1/clone-files"
