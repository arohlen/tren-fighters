#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
base=https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if [[ -z ${GODOT:-} ]]; then
  curl -fsSL --retry 3 "$base"_linux.x86_64.zip -o "$tmp/editor.zip"
  echo "3b56f9fe8f0ea24c9af9ed820d6f7897664aef4aa0fba5fa8cfc2ed6022782bba1a7a1ca69b940e680b0e942b3e154c651db1609c9eb9c96f31f2fad8352193b  $tmp/editor.zip" | sha512sum -c -
  unzip -q "$tmp/editor.zip" -d "$tmp"
  export GODOT="$tmp/Godot_v4.8-stable_linux.x86_64"
fi

# Fetch the single-threaded web entry from the pinned 4.8 release archive.
# Verify the decompressed template before Godot can use it.
curl -fsSL --retry 3 --range 1123487494-1133176437 --max-filesize 10000000 \
  "$base"_export_templates.tpz -o "$tmp/entry"
export WEB_TEMPLATE="$tmp/web.zip"
node server/extract-template.mjs "$tmp/entry" "$WEB_TEMPLATE"
npm ci --prefix server --no-audit --no-fund
"$GODOT" --headless --import
for suite in latency landing replica_motion movement rounds; do
  log="$tmp/$suite.log"
  echo "Running $suite"
  timeout 60 "$GODOT" --headless --fixed-fps 120 --script "res://tests/$suite.gd" 2>&1 | tee "$log"
  if grep -q 'SCRIPT ERROR:' "$log"; then exit 1; fi
done
sh server/build.sh
test -s .godot/tren-web/index.pck
test -s .godot/tren-web/engine.gz
