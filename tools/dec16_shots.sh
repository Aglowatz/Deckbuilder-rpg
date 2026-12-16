#!/usr/bin/env bash
# Dec 16: Primm's fight with the owner's equipment (a unit's hover text names every source of its bonus), Elowen's silent beat at the
# castle gate, Agnes Overdue's ghost portrait. One Godot window, under the save guard. JPGs in docs/overnight_shots/dec16/.
#   DEC16_SHOTS=primm,elowen,agnes picks parts
cd "$(dirname "$0")/.."
export WAYWARD_TEST_SAVES=1
mkdir -p docs/overnight_shots/dec16 _logs/dec16
[ -f STOP_OVERNIGHT ] && { echo "STOP_OVERNIGHT"; exit 3; }
timeout 420 /c/Tools/Godot/Godot_v4.7.2-stable_win64.exe --path . --resolution 1920x1080 -s res://tools/dec16_shots.gd > _logs/dec16/shots_tool.log 2>&1
grep -E "dec16_shots|SCRIPT ERROR|ERROR" _logs/dec16/shots_tool.log | grep -v "leaked\|never freed" | head -30
