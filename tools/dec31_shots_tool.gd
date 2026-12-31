extends RefCounted
## Dec 31 (shots): the after-pictures of this pass, in docs/critic/after/. Saving is off; the launcher runs under the save guard.
##   DEC31_SHOTS=ending picks parts

const OUT: String = "res://docs/critic/after/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	SceneManager.show_loading_screens = false
	var wanted: String = OS.get_environment("DEC31_SHOTS")
	var parts: PackedStringArray = wanted.split(",", false) if not wanted.is_empty() else PackedStringArray(["ending"])
	for part: String in parts:
		match part:
			"ending":
				await _ending()
			"reward":
				await _reward()
			"defeat":
				await _defeat()
			"prize":
				await _prize()
	print("dec31_shots: done")


func _settle(frames: int) -> void:
	for i: int in frames:
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _seconds(seconds: float) -> void:
	await tree.create_timer(seconds).timeout
	await _settle(2)


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec31_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh(path: Affinity.Type = Affinity.Type.BEEFCAKE) -> void:
	Session.new_game()
	Session.ensure_game(path)
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


## Part A5: the File Complete beat, both pages, fully typed.
func _ending() -> void:
	_fresh()
	var index: int = -1
	for at: int in EndingDefs.BEATS.size():
		if int(EndingDefs.BEATS[at]["n"]) == 10:
			index = at
	for page: int in 2:
		var ending: EndingScreen = (load("res://scenes/ending.tscn") as PackedScene).instantiate() as EndingScreen
		ending.screenshot_prepare({"beat": index, "page": page, "nostill": true})
		root.add_child(ending)
		await _seconds(2.0)
		ending.advance() if ending._text.visible_ratio < 1.0 else null
		await _seconds(1.5)
		_save("d1080_43_ending_file_complete_page%d" % (page + 1))
		ending.queue_free()
		await _settle(6)


## Part C2: the fight's reward with the pointer on the first card (the critic's a1080_06: the grown card covered the heading, its
## neighbour's name and the line under the cards).
func _reward() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 40
	offer.xp = 15
	offer.enemy_name = "Cave Scavenger"
	var won: BattleContext = Session.make_npc_challenge_battle("necrocrat")
	won.won = true
	won.town_npc_id = ""
	offer.cards = Session.reward_pick(won, true)
	Session.pending_reward = offer
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	root.add_child(screen)
	await _seconds(2.5)
	screen._select(0)
	var holder: Control = screen._card_row.get_child(0) as Control
	root.warp_mouse(holder.get_global_rect().get_center())
	CardHoverZoom.zoom_in(holder)
	await _seconds(1.0)
	_save("a1080_06_reward_selected_after")
	screen.queue_free()
	await _settle(6)


## Part E: the first duel's defeat panel. DEC31_TAG names the picture ("before" is shot with the old battle screen put back).
func _defeat() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.profile.intro_dungeon_cleared = false
	Session.dungeon_map = TrialOfTheHollow.build_map()
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	var first: DungeonMap.MapNode = null
	for node: DungeonMap.MapNode in Session.dungeon_map.available():
		if node.tutorial:
			first = node
	Session.pending_battle = Session.make_dungeon_battle(first)
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	screen.screenshot_prepare({"no_tutorial": "true", "no_intro": "true", "fast": "true"})
	root.add_child(screen)
	await _seconds(3.0)
	if screen.mode == BattleScreen.Mode.MULLIGAN:
		screen._mulligan_choice(true)
	await _seconds(2.0)
	# a hero who never attacked or blocked: six turns, five attacking units, none stopped (the recap reads these)
	if "_recap_attacks_taken" in screen:
		screen.set("_recap_player_turns", 6)
		screen.set("_recap_attacks_taken", 5)
		screen.set("_recap_attacks_made", 2)
	screen.game.end_by_script(1)
	screen._drive()
	await _seconds(4.0)
	_save("e_first_duel_defeat_%s" % _tag())
	screen.queue_free()
	await _settle(6)


func _tag() -> String:
	var tag: String = OS.get_environment("DEC31_TAG")
	return tag if not tag.is_empty() else "after"


## Part E: the first boss's reward. "before" is the old pick (the boss weights over every rarity, no prize line).
func _prize() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.GOURMAND)
	Session.profile.intro_dungeon_cleared = false
	Session.dungeon_map = TrialOfTheHollow.build_map()
	Session.run = DungeonRun.enter(Session.profile, Session.deck, [] as Array[ModifierSource])
	var before: bool = _tag() == "before"
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 31
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 60
	offer.xp = 40
	offer.is_boss = true
	offer.enemy_name = "Hollow Warden"
	if before:
		offer.cards = RewardGenerator.card_choices_for_color(Session.content, Affinity.Type.GOURMAND, rng, 3, true, {})
	else:
		offer.cards = RewardGenerator.first_boss_prize(Session.content, Affinity.Type.GOURMAND, rng, 3, {}, Session.at_copy_cap)
		offer.prize_title = Session.FIRST_BOSS_PRIZE_TITLE
		offer.prize_note = Session.FIRST_BOSS_PRIZE_NOTE
	Session.pending_reward = offer
	Session.trial_finished = true
	root.warp_mouse(Vector2(1840.0, 1040.0))  # off the cards: a card under the pointer grows
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	root.add_child(screen)
	if not before:
		await _seconds(0.75)
		_save("e_first_boss_prize_arriving")
	await _seconds(3.0)
	_save("e_first_boss_prize_%s" % _tag())
	screen.queue_free()
	await _settle(6)
