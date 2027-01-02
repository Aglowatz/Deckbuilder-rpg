extends SceneTree
## Trailer V6 fact checks: the collectible card count and the cards behind the Path taglines.
##   Godot --headless --path . -s res://tools/trailer/v6/v6_facts.gd


func _init() -> void:
	var content: ContentSet = ContentLibrary.load_all()
	var collectible: int = 0
	var foe_only: int = 0
	var golems: PackedStringArray = []
	var recycle: PackedStringArray = []
	var multi: int = 0
	for card: CardData in content.all_collectible():
		if card.availability == 2:
			foe_only += 1
			continue
		collectible += 1
		if card.color2 != 0 and card.color2 != card.color:
			multi += 1
		var text: String = card.rules_text.replace("\n", " ")
		var low: String = text.to_lower()
		if low.contains("golem") and low.contains("ingredient"):
			golems.append("%s (%s): %s" % [card.display_name, card.id, text])
		if low.contains("garbage") and (low.contains("refuse pile") or low.contains("recycle") or low.contains("return")):
			recycle.append("%s (%s): %s" % [card.display_name, card.id, text])
	print("FACT collectible=%d foe_only=%d all=%d multipath=%d" % [collectible, foe_only, content.all_collectible().size(), multi])
	print("FACT golems_from_ingredients=%d" % golems.size())
	for line: String in golems:
		print("  G ", line)
	print("FACT garbage_recycled=%d" % recycle.size())
	for line: String in recycle:
		print("  R ", line)
	quit(0)
