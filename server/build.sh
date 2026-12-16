#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
godot=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
out=.godot/tren-web
stage=.godot/web-stage
mkdir -p "$out" "$stage"
version=$("$godot" --version | cut -d. -f1-2)
template=${WEB_TEMPLATE:-"$HOME/Library/Application Support/Godot/export_templates/$version.stable/web_nothreads_release.zip"}
if [ -f "$template" ]; then
  cp "$template" .godot/web_release.zip
elif [ ! -f .godot/web_release.zip ]; then
  echo "Install Godot $version export templates or set WEB_TEMPLATE to web_nothreads_release.zip." >&2
  exit 1
fi
"$godot" --headless --path . --log-file "$PWD/.godot/web-export.log" --export-release Web "$PWD/$stage/index.html"
# Keep the engine below the Workers static asset size limit.
gzip -f "$stage/index.wasm"
mv "$stage/index.wasm.gz" "$out/engine.gz"
mv "$stage"/index.* "$out/"
