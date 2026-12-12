#!/bin/zsh
set -eu
godot=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
tmp=$(mktemp -d)
suite=${1:-lan}
run_peer() {
  "$godot" --headless --path . --max-fps 120 --log-file "$tmp/$1.log" --script "res://tests/$suite.gd" -- "$1" > "$tmp/$1.out" 2>&1
}
run_peer host &
server=$!
for attempt in {1..100}; do
  if grep -q 'HOST LISTENING' "$tmp/host.out" 2>/dev/null; then break; fi
  sleep 0.1
done
if ! grep -q 'HOST LISTENING' "$tmp/host.out"; then
  cat "$tmp/host.out"
  exit 1
fi
run_peer guest &
guest=$!
pids=($server $guest)
roles=(host guest)
if [[ $suite == lan ]]; then
  sleep 5
  run_peer late &
  pids+=($!)
  roles+=(late)
fi
result=0
for pid in $pids; do
  wait "$pid" || result=1
done
for role in $roles; do
  echo "== $role =="
  head -40 "$tmp/$role.out"
  if grep -Eq 'ERROR:|FAIL' "$tmp/$role.out"; then result=1; fi
done
echo "Logs in $tmp"
exit "$result"
