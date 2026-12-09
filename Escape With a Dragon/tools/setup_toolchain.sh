#!/usr/bin/env bash
# Installe la chaîne d'outils Linux (CI / session cloud). Sur Windows : utiliser Rokit (rokit.toml).
set -euo pipefail
D=${1:-/usr/local/bin}; T=$(mktemp -d); cd "$T"
get(){ curl -fsSL -o "$1" "$2"; }
get rojo.zip   https://github.com/rojo-rbx/rojo/releases/download/v7.6.1/rojo-7.6.1-linux-x86_64.zip
get lune.zip   https://github.com/lune-org/lune/releases/download/v0.10.4/lune-0.10.4-linux-x86_64.zip
get stylua.zip https://github.com/JohnnyMorganz/StyLua/releases/download/v2.1.0/stylua-linux-x86_64.zip
get lsp.zip    https://github.com/JohnnyMorganz/luau-lsp/releases/download/1.53.0/luau-lsp-linux-x86_64.zip
for z in *.zip; do unzip -o -q "$z" -d x; done; install -m755 x/* "$D"/
mkdir -p "$(dirname "$0")/.cache"
curl -fsSL -o "$(dirname "$0")/.cache/globalTypes.d.luau" https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/1.53.0/scripts/globalTypes.d.luau
echo "OK : rojo, lune, stylua, luau-lsp installés dans $D"
