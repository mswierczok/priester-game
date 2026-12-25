#!/usr/bin/env bash
# GitHub Pages serves main at /<repo>/. Only copy files consumed by the shell.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/web web
touch build/.gdignore
godot --headless --export-release Web "$PWD/build/web/game.html"
for ext in js wasm audio.worklet.js audio.position.worklet.js pck html; do
    test -s "build/web/game.$ext"
done
cp build/web/game.{js,wasm,pck,audio.worklet.js,audio.position.worklet.js} web/
sed '$ { /^$/d; }' build/web/game.html > index.html
