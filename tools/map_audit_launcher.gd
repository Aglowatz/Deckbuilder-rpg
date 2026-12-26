extends Node
## Main scene for the map audit (Dec 26, Part C): starts MapAudit on the root so it survives the scene changes.


func _ready() -> void:
	var audit: MapAudit = MapAudit.new()
	audit.name = "MapAudit"
	get_tree().root.add_child.call_deferred(audit)
	audit.run.call_deferred()
