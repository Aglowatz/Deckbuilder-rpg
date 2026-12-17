extends RefCounted
## Dec 17 (shots): Grandmaster Flex at the House of Gains before and after the portrait rule (Part C); "You own 1/3" under an
## enlarged prize card on the champion's prize, the keep-one screen and a fight's reward (Part D); the Beefcake Alarm Clock with
## its keyword explanations (Part A). JPGs in docs/overnight_shots/dec17/. Saving is off and the launcher runs under the save guard.

const OUT: String = "res://docs/overnight_shots/dec17/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	Settings.reduce_motion = true
	var wanted: String = OS.get_environment("DEC17_SHOTS")
	var parts: PackedStringArray = wanted.split(",", false) if not wanted.is_empty() else PackedStringArray(["flex", "prize", "keep", "reward", "clock"])
	for part: String in parts:
		match part:
			"flex":
				await _flex()
			"prize":
				await _prize()
			"keep":
				await _keep()
			"reward":
				await _reward()
			"clock":
				await _clock()
	print("dec17_shots: done")


func _settle(frames: int) -> void:
	for i: int in frames:
		Session.toasts.visible = false  # a quest notice raised by the set-up must not sit on the picture
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _backdrop(color: Color = Color(0.09, 0.08, 0.12)) -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = color
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec17_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh(path: Affinity.Type = Affinity.Type.GOURMAND) -> void:
	Session.new_game()
	Session.ensure_game(path)
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


## Part C. Flex walks with the player through the House of Gains (here a second run: the Gainlands are long freed, the owner's
## case) and speaks after the Stretching Hall. Before the fix his line showed the revealed portrait; now the robes, until this
## run's throne room is behind him.
func _flex() -> void:
	_fresh()
	Session.complete_zone("beefcake")
	Session.dungeon_key = "beefcake"
	Session.dungeon_map = MainDungeons.build_map("beefcake")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	Session.main_dungeon_active = true
	Session.run.dungeon_sources.append(MainDungeonDef.boon_source(HouseOfGainsDungeon.BOON_NAME, [] as Array[Modifier]))
	var lines: Array[String] = ZoneStoryText.for_zone("beefcake").get_lines("dungeon.hg_stretch.after")
	var line: String = str(lines[0]) if not lines.is_empty() else "Breathe, son. In through the nose."
	var back: ColorRect = _backdrop(Color(0.2, 0.16, 0.13))
	var dialogue: DialogueBox = DialogueBox.new()
	back.add_child(dialogue)
	await _settle(10)
	# before: the picture the old rule chose (the zone flag alone), shown here with the line's own expression tag
	dialogue.start("Grandmaster Flex", ["[reveal] " + line] as Array[String], "NPC-FLEX")
	await _settle(40)
	dialogue.press()
	await _settle(30)
	_save("c1_flex_freed_in_the_house_before_the_fix_revealed")
	dialogue.close_now()
	await _settle(20)
	print("dec17_shots: inside the run, freed, throne room ahead: expression '%s'" % Portraits.default_expression("NPC-FLEX"))
	dialogue.start("Grandmaster Flex", [line] as Array[String], "NPC-FLEX")
	await _settle(40)
	dialogue.press()
	await _settle(30)
	_save("c2_flex_freed_in_the_house_after_the_fix_robes")
	dialogue.close_now()
	await _settle(20)
	# the throne room is behind them: revealed from here on
	Session.dungeon_map.cleared.append(Session.dungeon_map.boss().id)
	print("dec17_shots: the throne room behind him: expression '%s'" % Portraits.default_expression("NPC-FLEX"))
	dialogue.start("Grandmaster Flex", ["They took my weights, son. They forgot to take me."] as Array[String], "NPC-FLEX")
	await _settle(40)
	dialogue.press()
	await _settle(30)
	_save("c3_flex_after_the_throne_room_revealed")
	dialogue.close_now()
	Session.main_dungeon_active = false
	Session.run = null
	Session.dungeon_map = null
	back.queue_free()
	await _settle(6)


func _unlock_drafts() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	DevActions.set_level(20, true)
	Session.gold = 5000
	for zone_id: String in ZoneDefs.ids():
		Session.complete_zone(zone_id)
	Session.complete_zone(CapitalZone.ID)
	Session.open_shuffle_house_if_due()


func _hover(tile: Control, name: String) -> void:
	CardHoverZoom.zoom_in(tile)
	await _settle(14)
	print("dec17_shots: %s -> '%s'%s" % [name, OwnedCaption.shown_text(tile), " (amber)" if OwnedCaption.shown_max(tile) else ""])
	var plate: Control = OwnedCaption.plate_of(tile)
	if plate != null:
		var alpha: float = 1.0
		var chain: PackedStringArray = []
		var at: Node = plate
		while at != null:
			if at is CanvasItem:
				alpha *= (at as CanvasItem).modulate.a
				chain.append("%s z%d%s a%.2f" % [at.name, (at as CanvasItem).z_index, "" if (at as CanvasItem).z_as_relative else "abs", (at as CanvasItem).modulate.a])
			at = at.get_parent()
		print("dec17_probe: rect %s alpha %.2f chain %s" % [str(plate.get_global_rect()), alpha, " < ".join(chain)])
	_save(name)
	CardHoverZoom.zoom_out(tile)
	await _settle(10)


## Part D. A champion's prize in a House of Gains draft: the first card owned once, the second at its limit, the third not owned.
func _prize() -> void:
	_unlock_drafts()
	var paths: Array[int] = [int(Affinity.Type.BEEFCAKE), int(Affinity.Type.GOURMAND)]
	if not Session.start_draft(DraftArena.dungeon_id("beefcake"), paths):
		print("dec17_shots: the House of Gains draft did not start")
		return
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 120:
		guard += 1
		Session.draft_pick(guard % 3)
	Session.draft_begin_run()
	Session.prepare_draft_dungeon()
	DraftEngine.make_dungeon_offer(Session.content, Session.draft, 6, true)
	var options: Array = Session.draft.offer.get("options", []) as Array
	var real: PlayerProfile = Session.collection_profile()
	for index: int in range(options.size()):
		var card: CardData = Session.card_by_id(str(options[index]))
		var kept: Array[CardData] = []
		for owned: CardData in real.owned_cards:
			if owned.id != card.id:
				kept.append(owned)
		real.owned_cards = kept
		var copies: int = 1 if index == 0 else (CopyCaps.for_card(card, real.level) if index == 1 else 0)
		for _i: int in range(copies):
			real.owned_cards.append(card)
	var back: ColorRect = _backdrop(Color(0.12, 0.1, 0.09))
	var screen: DraftScreen = DraftScreen.new()
	screen.name = "DraftPick"
	screen.dungeon_mode = true
	screen.covers_world = false
	back.add_child(screen)
	await _settle(30)
	var names: Array[String] = ["d1_champions_prize_you_own_1", "d2_champions_prize_at_the_limit_amber", "d3_champions_prize_not_owned"]
	for index: int in range(mini(options.size(), 3)):
		var tile: Control = screen.find_child("Card%d" % index, true, false) as Control
		if tile != null:
			await _hover(tile, names[index])
	back.queue_free()
	Session.resolve_draft_dungeon(false)
	await _settle(6)


## Part D. The keep-one screen after a won draft.
func _keep() -> void:
	_unlock_drafts()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	if not Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE), int(Affinity.Type.GOURMAND)] as Array[int]):
		print("dec17_shots: the Classic Draft did not start")
		return
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	Session.draft_begin_run()
	guard = 0
	while not Session.draft.is_finished() and guard < 8:
		var real: PlayerProfile = Session.profile
		var context: BattleContext = Session.make_draft_battle()
		Session._draft_real_profile = real
		Session.profile = context.draft_profile
		context.game.winner = 0
		Session.resolve_draft_battle(context)
		guard += 1
	if not DraftHubScreen.needs_keep(Session.draft):
		print("dec17_shots: no keep-one screen (full win %s)" % str(Session.draft.full_win()))
		return
	var back: ColorRect = _backdrop(Color(0.12, 0.1, 0.09))
	var screen: OverlayScreen = DraftHubScreen.for_state("", {})
	back.add_child(screen)
	await _settle(30)
	var tiles: Array[Node] = screen.find_children("Keep_*", "Button", true, false)
	print("dec17_shots: the keep-one screen shows %d card(s) to keep" % tiles.size())
	if not tiles.is_empty():
		await _hover(tiles[0] as Control, "d4_keep_one_screen_owned_line")
		if tiles.size() > 4:
			await _hover(tiles[4] as Control, "d5_keep_one_screen_another_card")
	back.queue_free()
	Session.draft = null
	Session.pending_draft_result = {}
	await _settle(6)


## Part D. A fight's card reward.
func _reward() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 60
	offer.xp = 45
	offer.enemy_name = "Rival Lifter at Base Camp"
	offer.cards = RewardGenerator.card_choices(Session.content, Session.profile, Session.rng, 3, false)
	while not Session.at_copy_cap(offer.cards[2]):
		Session.profile.owned_cards.append(offer.cards[2])
	if Session.owned_count(offer.cards[0].id) == 0:
		Session.profile.owned_cards.append(offer.cards[0])
	offer.reroll_price = 340
	offer.reroll = func() -> Array[CardData]: return offer.cards
	Session.pending_reward = offer
	var screen: Control = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as Control
	root.add_child(screen)
	await _settle(40)
	var holders: Array[Control] = []
	for node: Node in screen.find_children("*", "Control", true, false):
		if (node as Control).has_meta(OwnedCaption.META):
			holders.append(node as Control)
	print("dec17_shots: the reward screen has %d card(s) with the owned line" % holders.size())
	if holders.size() >= 3:
		await _hover(holders[0], "d6_fight_reward_you_own_some")
		await _hover(holders[2], "d7_fight_reward_three_owned_extra_becomes_essence")
	screen.queue_free()
	Session.pending_reward = null
	await _settle(6)


## Part A. The Beefcake Alarm Clock enlarged, with what Hustle and Bulldoze mean beside it.
func _clock() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	var back: ColorRect = _backdrop(Color(0.14, 0.11, 0.1))
	var card: CardData = Session.card_by_id("B-22")
	var view: Control = CardView.wrapped(card, 1.0)
	view.position = Vector2(root.size.x * 0.5 - CardView.SIZE.x - 30.0, (root.size.y - CardView.SIZE.y) * 0.5)
	back.add_child(view)
	var column: VBoxContainer = UIKit.vbox(14)
	column.position = Vector2(root.size.x * 0.5 + 30.0, root.size.y * 0.5 - 220.0)
	column.custom_minimum_size = Vector2(620, 0)
	back.add_child(column)
	column.add_child(UIKit.label("What its tooltip explains", &"HeadingLabel", 34))
	for entry: Array in KeywordInfo.entries_for(card):
		column.add_child(KeywordInfo.title_row(str(entry[0]), str(entry[2]), 28))
		var words: Label = UIKit.label(str(entry[1]), &"", 24, UIStyle.PARCHMENT)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size = Vector2(600, 0)
		column.add_child(words)
	column.add_child(UIKit.label("The coin on the board: %s  /  %s" % [BattleBoard.coin_words(1), BattleBoard.coin_words(0)], &"", 26, UIStyle.GOLD))
	await _settle(30)
	_save("a1_beefcake_alarm_clock_card_and_tooltips")
	back.queue_free()
	await _settle(6)
