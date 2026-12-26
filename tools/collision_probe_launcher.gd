extends Node
## Main scene for the collision probe (Dec 26, Part B): starts CollisionProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: CollisionProbe = CollisionProbe.new()
	probe.name = "CollisionProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
