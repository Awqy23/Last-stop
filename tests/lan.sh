#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT
godot --headless --max-fps 90 -s tests/lan.gd -- --host >"$logs/host" 2>&1 &
server=$!
sleep 2
status=0
godot --headless --max-fps 90 -s tests/lan.gd -- --client >"$logs/client" 2>&1 || status=1
wait "$server" || status=1
cat "$logs/host" "$logs/client"
if grep -q 'ERROR:' "$logs/"*; then status=1; fi
exit "$status"
