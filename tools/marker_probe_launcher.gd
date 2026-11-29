extends Node
## Main scene for the marker probe (Nov 28, Part A.1): starts MarkerProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: MarkerProbe = MarkerProbe.new()
	probe.name = "MarkerProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
