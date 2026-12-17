#!/usr/bin/env bash
# Batch 24 (Dec 17 day): the whole import, one Godot at a time. See tools/art/batch24_import.py.
#   bash tools/art/batch24_import.sh
GODOT="/c/Tools/Godot/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/../.."
quiet() { grep -v "leaked\|Leaked\|ObjectDB\|resources still in use\|at: \|^Godot Engine"; }
python tools/art/batch24_import.py || exit 1
echo "== portraits";  bash tools/import_portraits.sh
echo "== key art";    bash tools/import_key_art.sh
echo "== UI art";     bash tools/import_ui_art.sh
echo "== zone kit";   bash tools/import_zone_kit.sh buffet --only=BUFF-NPC-OLD-MEATLOAF-BROKEN,BUFF-NPC-OLD-MEATLOAF-MENDED
echo "== sprites"
"$GODOT" --headless --path . -s res://tools/world_test_import.gd -- --npcs --npc_inbox=res://_art_inbox/batch24_sprites/ 2>&1 | quiet
python tools/art/batch24_import.py --finish || exit 1
"$GODOT" --headless --path . --import >/dev/null 2>&1
"$GODOT" --headless --path . -s res://tools/sprite_normals.gd -- --only=AGNES_GHOST,WHEEL_RUNNER --hats=false 2>&1 | quiet
"$GODOT" --headless --path . --import >/dev/null 2>&1
node tools/apply_import_rules.js && "$GODOT" --headless --path . --import >/dev/null 2>&1
python tools/art/batch24_import.py --check
