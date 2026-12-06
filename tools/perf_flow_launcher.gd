extends Node
## Dec 5 night (Part C): launches tools/perf_flow.gd (the play-script driver with the measuring commands).


func _ready() -> void:
	var bot: Node = (load("res://tools/perf_flow.gd") as GDScript).new()
	get_tree().root.add_child.call_deferred(bot)
	bot.ready.connect(Callable(bot, "run"), CONNECT_ONE_SHOT)
