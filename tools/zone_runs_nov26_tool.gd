extends RefCounted
## Nov 26 day (Part C): whole runs through the zone dungeons (the House of Gains, the Test Kitchen, the Hall of Final Approvals, the
## Rotheart), run by `tools/zone_runs_nov26.gd`. Adapted from `tools/postgame_runs_nov25n_tool.gd`.
##   Godot --headless --path . -s res://tools/zone_runs_nov26.gd -- --dungeon=D-HOG [--route=A] [--runs=4] [--seed=9100] [--label=before]
##       [--out=res://docs/design/sim/nov26/zone_runs.md]
## A run is one HP pool through the route's fights in order, with the zone heal room (+5 HP; its price is not modelled). The hero is each
## Path's reference deck, gear and items at the level of the dungeon's boss, played by the planning AI. Every foe has its rules and
## scripts. Not modelled: events' boons and curses, treasure, card picks, the rescued ally (Flex), the challenge rooms. Measures only.

const ROUTES: Dictionary = {
	"D-HOG": {"A": [2, 6, 8, "heal5", 11, 13], "B": [3, 6, "heal5", 13]},
	"D-TTK": {"A": [2, 6, 8, "heal5", 11, 12, 13], "B": [3, 6, "heal5", 12, 13]},
	"D-HFA": {"A": [3, 7, 9, "heal5", 11, 13, 14], "B": [4, 7, "heal5", 13, 14]},
	"D-ROT": {"A": [2, 6, 8, "heal5", 10, 13], "B": [3, 6, "heal5", 11, 13]},
}
const DRAFT_PAIRS: Array = [["beefcake", "necrocrat"], ["gourmand", "refusemancer"], ["beefcake", "gourmand"], ["necrocrat", "refusemancer"]]

var args: Dictionary = {}
var content: ContentSet


func run() -> bool:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--"):
			var parts: PackedStringArray = arg.substr(2).split("=", true, 1)
			args[parts[0]] = parts[1] if parts.size() > 1 else "true"
	content = ContentLibrary.load_all()
	var dungeon: String = str(args.get("dungeon", "D-HOG"))
	var route_name: String = str(args.get("route", "A"))
	var runs: int = int(args.get("runs", 4))
	var seed_value: int = int(args.get("seed", 9100))
	var decks: String = str(args.get("decks", "ref"))
	var boon: String = str(args.get("boon", ""))
	var out_path: String = str(args.get("out", "res://docs/design/sim/nov26/zone_runs.md"))
	var started: int = Time.get_ticks_msec()
	var by_id: Dictionary = {}
	for spec: EncounterSpec in EncounterCatalog.all(content):
		by_id[spec.id] = spec
	var steps: Array = []
	if dungeon == "VAULT":
		for id: Variant in by_id.keys():
			if str(id).contains("vault"):
				steps.append(by_id[id])
				break
	else:
		for step: Variant in (ROUTES[dungeon] as Dictionary)[route_name] as Array:
			if step is String:
				steps.append(step)
			elif by_id.has("%s:%d" % [dungeon, int(step)]):
				steps.append(by_id["%s:%d" % [dungeon, int(step)]])
	var fights: Array[EncounterSpec] = []
	var foe_hp: int = int(args.get("foe_hp", 100))
	# Dec 8 (Part A): `--foe_attack=-1` puts an attack ease on every foe's units (the old zone-order ease, to measure "before"), and
	# `--level=11` plays the heroes at that level instead of the boss's model level (a zone met as the second, third or fourth)
	var foe_attack: int = int(args.get("foe_attack", 0))
	for step: Variant in steps:
		if step is EncounterSpec:
			if foe_hp != 100:
				(step as EncounterSpec).enemy_hp = maxi(1, int(round(float((step as EncounterSpec).enemy_hp) * float(foe_hp) / 100.0)))
			if foe_attack != 0:
				var ease: Modifier = CardBuilder.modifier(Modifier.Kind.STAT_CHANGE, foe_attack, Modifier.ANY_COLOR, 0)
				ease.label = ZoneOrderEase.LABEL
				(step as EncounterSpec).enemy_sources.append(CardBuilder.modifier_source(ZoneOrderEase.LABEL, ModifierSource.SourceKind.ZONE, [ease] as Array[Modifier]))
			fights.append(step as EncounterSpec)
	if fights.is_empty():
		printerr("no fights for %s %s" % [dungeon, route_name])
		return false
	var reached: Dictionary = {}
	var won: Dictionary = {}
	var total: int = 0
	var cleared: int = 0
	var hp_sum: int = 0
	var fights_won_sum: int = 0
	var hero_basis: EncounterSpec = fights[fights.size() - 1]
	if args.has("level"):
		hero_basis = EncounterSpec.new()
		hero_basis.expected_level = int(args["level"])
	var players: Array[PlayerSpec] = _players(hero_basis, decks, seed_value)
	BalanceSim.full_opponent_hands = str(args.get("hands", "on")) != "off"
	var extra_hp: int = int(args.get("extra_hp", 0))
	for player: PlayerSpec in players:
		if extra_hp != 0:
			player.extra_sources.append(CardBuilder.modifier_source("Measured extra HP", ModifierSource.SourceKind.BOON, [CardBuilder.modifier(Modifier.Kind.MAX_HP, extra_hp)] as Array[Modifier]))
		if boon != "" and dungeon == ShatteredGallery.DUNGEON_ID:
			var source: ModifierSource = ShatteredGallery.silver_boon(boon)
			if source != null:
				player.extra_sources.append(source)
		for run_index: int in range(runs):
			total += 1
			var hp: int = 0
			var max_hp: int = 0
			var items: Dictionary = player.items.duplicate()
			var alive: bool = true
			for index: int in range(steps.size()):
				var step: Variant = steps[index]
				if step is String:
					if str(step).begins_with("heal") and hp > 0 and max_hp > 0:
						hp = mini(max_hp, hp + int(str(step).substr(4)))
					continue
				var encounter: EncounterSpec = step as EncounterSpec
				reached[encounter.id] = int(reached.get(encounter.id, 0)) + 1
				if boon == "mend" and hp > 0 and max_hp > 0:
					hp = mini(max_hp, hp + 8)
				var scratch: BalanceSim.Result = BalanceSim.Result.new()
				scratch.encounter = encounter
				var first: int = encounter.first_player if encounter.first_player >= 0 else (run_index + index) % 2
				var game: GameState = BalanceSim.play_game(content, player, encounter, seed_value + run_index * 31 + index * 7 + total * 101, first, hp, items, scratch)
				max_hp = maxi(max_hp, game.players[0].max_hp)
				if args.has("verbose"):
					print("fight %s: %s vs %s, turns %d, you %d/%d HP, foe %d HP, winner %d, deck %d cards, hand at start %d" % [encounter.id, player.label, encounter.enemy_name, GameState.turn_number_of(game.turn), game.players[0].hp, game.players[0].max_hp, game.players[1].hp, game.winner, player.deck.size(), game.players[1].hand.size()])
				if game.winner != 0:
					alive = false
					break
				won[encounter.id] = int(won.get(encounter.id, 0)) + 1
				fights_won_sum += 1
				hp = maxi(1, game.players[0].hp)
			if alive:
				cleared += 1
				hp_sum += hp
	var per_fight: PackedStringArray = []
	for encounter: EncounterSpec in fights:
		var seen: int = int(reached.get(encounter.id, 0))
		per_fight.append("%s %s" % [encounter.enemy_name.get_slice(",", 0), ("%d/%d" % [int(won.get(encounter.id, 0)), seen]) if seen > 0 else "-"])
	var label: String = str(args.get("label", boon if boon != "" else "-"))
	if args.has("pocket") or args.has("items"):
		label += " (pocket %s, items %s)" % [str(args.get("pocket", "model")), str(args.get("items", "model"))]
	if not BalanceSim.full_opponent_hands:
		label += " (hands as before)"
	if extra_hp != 0:
		label += " (+%d HP)" % extra_hp
	if foe_hp != 100:
		label += " (foes at %d%% HP)" % foe_hp
	if foe_attack != 0:
		label += " (foe units %d attack)" % foe_attack
	if args.has("level"):
		label += " (heroes L%d)" % int(args["level"])
	var row: String = "| %s | %s | %s | %s | %d | **%s** | %.1f of %d | %s | %s | %d s |" % [dungeon, route_name, decks, label, total,
		BalanceSim.percent(float(cleared) / float(maxi(1, total))), float(fights_won_sum) / float(maxi(1, total)), fights.size(), ("%.1f" % (float(hp_sum) / float(cleared))) if cleared > 0 else "-",
		"; ".join(per_fight), int((Time.get_ticks_msec() - started) / 1000.0)]
	print(row)
	var existing: String = FileAccess.get_file_as_string(out_path) if FileAccess.file_exists(out_path) else ""
	if existing.is_empty():
		existing = "# Zone dungeon whole runs (Nov 26 day, Part C)

Generated by `tools/zone_runs_nov26_tool.gd` (see its header for what is modelled). Per fight: won / reached.

| Dungeon | Route | Decks | When | Runs | Cleared | Fights won (average) | HP left | Per fight | Took |
|---|---|---|---|---:|---:|---:|---:|---|---:|
"
	var file: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if file != null:
		file.store_string(existing + row + "\n")
		file.close()
	return true


## The heroes: each Path's reference player at the last fight's level, or four drafted decks at that level.
func _players(last: EncounterSpec, decks: String, seed_value: int) -> Array[PlayerSpec]:
	var result: Array[PlayerSpec] = []
	if decks != "draft":
		for path: Affinity.Type in Affinity.colored_types():
			result.append(_kit_up(ProgressionModel.player_for(content, last, path)))
		return result
	var index: int = 0
	for pair: Array in DRAFT_PAIRS:
		index += 1
		var paths: Array[int] = []
		for word: Variant in pair:
			paths.append(_path_of(str(word)))
		var state: DraftState = DraftEngine.start(content, "open", paths, last.expected_level, seed_value + index * 977, true, false)
		var guard: int = 0
		while state.phase == DraftState.PHASE_PICK and guard < 100:
			guard += 1
			var options: Array = state.offer["options"] as Array
			var choice: int = 0
			if str(state.offer["kind"]) == DraftEngine.KIND_CARD:
				var picked: Array[CardData] = DraftEngine.picked_cards(content, state)
				var best: float = -1000.0
				for i: int in range(options.size()):
					var card: CardData = content.card(str(options[i]))
					var cost: int = card.energy_value()
					var taste: float = (1.6 + 0.3 * float(card.attack + card.defense) - 0.5 * float(cost)) if card.is_unit() else (0.9 - 0.2 * float(cost))
					var value: float = taste + 2.0 * DraftEngine.fit(card, picked, state.paths) + 0.4 * float(int(card.rarity))
					if value > best:
						best = value
						choice = i
			elif str(state.offer["kind"]) == DraftEngine.KIND_EQUIPMENT:
				var top: int = -1
				for i: int in range(options.size()):
					var piece: EquipmentData = content.equipment_piece(str(options[i]))
					if piece != null and int(piece.rarity) > top:
						top = int(piece.rarity)
						choice = i
			DraftEngine.pick(content, state, choice)
		DraftEngine.lock_deck(state)
		var spec: PlayerSpec = PlayerSpec.make(DraftEngine.build_deck(content, state), last.expected_level, "draft %s" % "+".join(pair))
		for id: Variant in state.equipment:
			spec.equipment_ids.append(str(id))
		for id: Variant in state.items:
			spec.items[str(id)] = 1
		result.append(spec)
	return result


## Nov 27 day (Part B, the Extra Pocket measured): `--items=heal|burn` replaces the model's items with a set (as the postgame hunt's), and
## `--pocket=on|off|none` wears the Extra Pocket in its slot (the relic, in place of whatever the model wears there), or the slot's other
## mid-game piece, the Dog-Eared Bookmark ("off"), or nothing ("none"). Without these flags the model's kit is kept.
const ITEM_SETS: Dictionary = {
	"heal": {"hearty_pie": 2, "healing_salve": 2},
	"burn": {"firebrand_charm": 2, "sharpening_stone": 1, "hearty_pie": 1},
}


func _kit_up(spec: PlayerSpec) -> PlayerSpec:
	var item_set: String = str(args.get("items", "model"))
	if ITEM_SETS.has(item_set):
		spec.items = (ITEM_SETS[item_set] as Dictionary).duplicate()
	var pocket: String = str(args.get("pocket", ""))
	if pocket.is_empty():
		return spec
	var pocket_piece: EquipmentData = content.equipment_piece("extra_pocket")
	var kept: Array[String] = []
	for id: String in spec.equipment_ids:
		var piece: EquipmentData = content.equipment_piece(id)
		if id == "extra_pocket" or (piece != null and pocket_piece != null and int(piece.slot) == int(pocket_piece.slot)):
			continue
		kept.append(id)
	if pocket != "none":  # "none": the relic slot left empty (the Pocket against nothing, for scale)
		kept.append("extra_pocket" if pocket == "on" else "dog_eared_bookmark")
	spec.equipment_ids = kept
	spec.label += " +pocket" if pocket == "on" else (" no relic" if pocket == "none" else " bookmark")
	return spec


func _path_of(word: String) -> int:
	for path: Affinity.Type in Affinity.colored_types():
		if Affinity.display_name(path).to_lower() == word:
			return int(path)
	return int(Affinity.Type.BEEFCAKE)
