#!/usr/bin/env bash
# Trailer V4: runs the headless take finder (tools/trailer/v4/v4_finder.gd) with the capture's own user-data folder and the save guard on.
#   bash trailer/scripts/v4/find.sh --list=beefcake      bash trailer/scripts/v4/find.sh --take=hook --from=1 --count=500
set -e
cd "$(dirname "$0")/../../.."
if [ -f STOP_OVERNIGHT ]; then echo "STOP_OVERNIGHT found"; exit 3; fi
if tasklist //FO CSV //NH | grep -qi '^"Godot'; then echo "another Godot is running: one Godot at a time"; exit 3; fi
GODOT_BIN="${GODOT_CONSOLE:-C:/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe}"
mkdir -p trailer/_capture/userdata
APPDATA="$(cygpath -w "$(pwd)/trailer/_capture/userdata")" WAYWARD_TEST_SAVES=1 "$GODOT_BIN" --headless --path . -s res://tools/trailer/v4/v4_finder.gd -- --no-save "$@" 2>&1 | grep --line-buffered -v "^Godot Engine\|^$"
