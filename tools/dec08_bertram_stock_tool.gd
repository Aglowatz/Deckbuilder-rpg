extends RefCounted
## Dec 8 (Part D3): Bertram's stock as a table, run by `tools/dec08_bertram_stock.gd`.


func run() -> bool:
	var content: ContentSet = ContentLibrary.load_all()
	var stock: EquipmentVendorData = EquipmentVendorScreen.default_stock()
	var rows: Array[Array] = []
	for entry: EquipmentVendorEntry in stock.entries:
		var piece: EquipmentData = content.equipment_piece(entry.equipment_id)
		if piece == null:
			print("stock: MISSING ", entry.equipment_id)
			continue
		rows.append([int(piece.slot), entry.price, "| %s | %s | %s | %s | %d | %s | %s |" % [EquipmentData.slot_name(piece.slot), piece.source_name, piece.id, EquipmentData.Rarity.keys()[int(piece.rarity)].capitalize(), entry.price,
			"from the start" if entry.unlock == null else Condition.teaser(entry.unlock), GearText.effect(piece).replace("\n", " ")]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	print("stock: | Slot | Piece | id | Rarity | Price | For sale | Effect |")
	print("stock: |---|---|---|---|---:|---|---|")
	for row: Array in rows:
		print("stock: ", row[2])
	return true
