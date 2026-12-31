extends SceneTree
## Trailer V4 (Dec 31): the take finder. Headless, one Godot process, its own user-data folder (start it through
## `trailer/scripts/v4/find.sh`, which sets APPDATA to the capture folder and the save guard on):
##   find.sh --list=<text>                      encounters whose id, title or enemy holds the text (deck recipes included)
##   find.sh --refdeck=<path>:<level>           the progression model's reference deck for a Path at a level
##   find.sh --mkfixture=<name>                 build the V4 fixture <name> (`V4Takes.FIXTURES`) and check its deck with the game's rules
##   find.sh --take=<id> --from=1 --count=400 [--max=3] [--verbose]   search seeds for a legal game that holds the take's play
## The work is in `v4_finder_tool.gd`, loaded once the autoloads exist.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/trailer/v4/v4_finder_tool.gd") as GDScript
	var ok: bool = bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
