extends Node
## Dec 6 (Part C): the exported release smoke (tools/release_smoke_exported_body.gd, inside the test pack) started as a main scene,
## so it can run on a release template binary, which refuses -s (tools/run_on_template.sh copies this beside the binary).


func _ready() -> void:
	var body: Node = (load("res://tools/release_smoke_exported_body.gd") as GDScript).new() as Node
	body.name = "ReleaseSmokeExported"
	get_tree().root.add_child.call_deferred(body)
