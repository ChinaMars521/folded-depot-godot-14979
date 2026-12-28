#!/usr/bin/env bash
set -euo pipefail
GODOT_BIN="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
"$GODOT_BIN" --version
"$GODOT_BIN" --headless --path reference --script res://tests/run.gd
