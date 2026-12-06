extends Node
## Main scene for the debug-mesh probe (Dec 6, Part B): starts DebugMeshProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: DebugMeshProbe = DebugMeshProbe.new()
	probe.name = "DebugMeshProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
