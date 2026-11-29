extends Node
## Main scene for the building overlap probe (Nov 28, Part B.4): starts BuildingOverlapProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: BuildingOverlapProbe = BuildingOverlapProbe.new()
	probe.name = "BuildingOverlapProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
