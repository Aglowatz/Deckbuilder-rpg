extends Node
## Main scene for the bunting probe (Nov 29, Part A.1): starts BuntingProbe on the root so it survives the scene changes.


func _ready() -> void:
	var probe: BuntingProbe = BuntingProbe.new()
	probe.name = "BuntingProbe"
	get_tree().root.add_child.call_deferred(probe)
	probe.run.call_deferred()
