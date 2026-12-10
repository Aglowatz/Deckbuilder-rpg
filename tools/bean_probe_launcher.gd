extends Node
## Dec 9 night (Part B8): prints the Verdant Dump's beans against its growth spots (HeapBeanProbe) and exits 0 when every mound
## has a bean of its own and there is a spare.   bash tools/run_bean_probe.sh


func _ready() -> void:
	var result: Dictionary = HeapBeanProbe.run()
	for row: String in result["rows"] as Array[String]:
		print("bean_probe: %s" % row)
	for problem: String in result["problems"] as Array[String]:
		print("bean_probe: PROBLEM %s" % problem)
	print("bean_probe: %d beans, %d growth spots, %d problems: %s" % [int(result["beans"]), int(result["mounds"]), (result["problems"] as Array).size(), "OK" if (result["problems"] as Array).is_empty() else "FAILED"])
	get_tree().quit(0 if (result["problems"] as Array).is_empty() else 1)
