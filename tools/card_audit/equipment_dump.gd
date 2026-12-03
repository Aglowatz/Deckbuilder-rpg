extends SceneTree
## Dec 3 (Part B): every piece of equipment in the game (the main game's and the draft pool's) with the text the game shows and
## the Modifiers it grants, as JSON, for writing the equipment audit's expectations from the TEXT and comparing with the rules.
##   Godot --headless --path . -s res://tools/card_audit/equipment_dump.gd -- [--out=res://_logs/dec03/equipment_dump.json]


func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)


func _run() -> void:
	var out: String = "res://_logs/dec03/equipment_dump.json"
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			out = arg.substr(6)
	var content: ContentSet = ContentLibrary.load_all()
	var draft_pool: Dictionary = {}
	for piece: EquipmentData in DraftEngine.equipment_pool(content):
		draft_pool[piece.id] = true
	var rows: Array = []
	var seen: Dictionary = {}
	var pieces: Array[EquipmentData] = []
	var main_ids: Dictionary = {}
	for piece: EquipmentData in GearCatalog.all_pieces(content):
		if piece != null:
			pieces.append(piece)
			main_ids[piece.id] = true
	for piece: EquipmentData in DraftEngine.equipment_pool(content):
		pieces.append(piece)
	for piece: EquipmentData in pieces:
		if seen.has(piece.id):
			continue
		seen[piece.id] = true
		var mods: Array = []
		for modifier: Modifier in piece.modifiers:
			var entry: Dictionary = {"kind": Modifier.Kind.keys()[modifier.kind], "value": modifier.value, "value2": modifier.value2, "color": modifier.color}
			if modifier.effect != null:
				entry["effect"] = {"op": CardEnums.EffectOp.keys()[modifier.effect.op], "amount": modifier.effect.amount, "target": int(modifier.effect.target) if "target" in modifier.effect else -1}
			if not modifier.tokens.is_empty():
				var ids: Array = []
				for token: CardData in modifier.tokens:
					ids.append(token.id if token != null else "null")
				entry["tokens"] = ids
			if modifier.label != "":
				entry["label"] = modifier.label
			if modifier.skip_tokens:
				entry["skip_tokens"] = true
			mods.append(entry)
		rows.append({"id": piece.id, "name": piece.source_name, "slot": EquipmentData.slot_name(piece.slot), "rarity": EquipmentData.RARITY_NAMES[piece.rarity],
			"text": piece.description, "drawback": piece.drawback, "draft": draft_pool.has(piece.id), "main": main_ids.has(piece.id), "mods": mods})
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var file: FileAccess = FileAccess.open(out, FileAccess.WRITE)
	file.store_string(JSON.stringify(rows, "\t"))
	file.close()
	print("equipment_dump: %d pieces (%d in the draft pool) -> %s" % [rows.size(), draft_pool.size(), out])
	quit()
