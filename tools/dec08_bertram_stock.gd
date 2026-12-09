extends SceneTree
## Dec 8 (Part D3): prints Bertram Beetsworth's stock as a table (slot, piece, rarity, price, when it is for sale). Headless:
##   Godot --headless --path . -s res://tools/dec08_bertram_stock.gd
## The work is in `tools/dec08_bertram_stock_tool.gd`, loaded once the autoloads exist.


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var tool_script: GDScript = load("res://tools/dec08_bertram_stock_tool.gd") as GDScript
	var ok: bool = tool_script != null and bool((tool_script.new() as RefCounted).call("run"))
	quit(0 if ok else 1)
