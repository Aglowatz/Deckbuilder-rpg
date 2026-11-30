extends Node
## Main scene for the feet probe (Nov 29 night, Part D.1): starts FeetProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: FeetProbe = FeetProbe.new()
	probe.name = "FeetProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
