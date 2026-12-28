#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${GODOT_BIN:-}" ]]; then
  if command -v godot >/dev/null; then GODOT_BIN=godot
  elif command -v godot4 >/dev/null; then GODOT_BIN=godot4
  elif [[ -x /Applications/Godot.app/Contents/MacOS/Godot ]]; then GODOT_BIN=/Applications/Godot.app/Contents/MacOS/Godot
  else echo "Set GODOT_BIN to Godot 4.6.2" >&2; exit 1; fi
fi
"$GODOT_BIN" --version
run_engine() {
  local marker="$1" out
  shift
  out=$("$GODOT_BIN" --headless "$@" 2>&1) || { printf '%s\n' "$out" >&2; return 1; }
  printf '%s\n' "$out"
  if grep -q 'ERROR:' <<< "$out"; then return 1; fi
  [[ -z "$marker" || "$out" == *"$marker"* ]]
}
for dir in starter reference; do
  run_engine "" --path "$dir" --quit-after 4
  printf 'CLEAN BOOT PASSED %s\n' "$dir"
done
run_engine "ALL ACCEPTANCE TESTS PASSED" --path reference --script res://tests/run.gd --quit-after 180
run_engine "SCENE PASSED" --path reference --script res://tests/play_scene.gd --quit-after 180
python3 -B tests/verify_offline.py
