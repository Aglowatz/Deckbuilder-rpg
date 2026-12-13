extends RefCounted
## Dec 13 (shots): Auntie Alembic's brewing screen with padlocks only; the Warden's trial picker (none passed, two passed); a trial's
## "Before the fight" card; the trial badge in the battle and its tooltip; a dimmed off-Path card with its reason on hover. JPGs in
## docs/overnight_shots/dec13/. Saving is off and the launcher runs under the save guard. Loaded by tools/dec13_shots.gd.

const OUT: String = "res://docs/overnight_shots/dec13/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	var parts: PackedStringArray = OS.get_environment("DEC13_SHOTS").split(",", false) if not OS.get_environment("DEC13_SHOTS").is_empty() else PackedStringArray(["brew", "picker", "brief", "battle"])
	if parts.has("brew"):
		await _brew()
	if parts.has("picker"):
		await _picker()
	if parts.has("brief"):
		await _brief()
	if parts.has("battle"):
		await _battle()
	print("dec13_shots: done")


func _fresh() -> void:
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.set_flag(&"trial_cleared")
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


func _settle(frames: int) -> void:
	for i: int in frames:
		await tree.process_frame


func _backdrop() -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.09, 0.08, 0.12)
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec13_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _brew() -> void:
	_fresh()
	Session.gold = 6400
	Session.profile.level = 18
	for pair: Array in [[1, 30], [4, 22], [2, 12], [3, 5]]:
		Session.profile.set_essence(int(pair[0]) as Affinity.Type, int(pair[1]))
	var screen: Control = (load("res://ui/town/alchemist_screen.gd") as GDScript).new() as Control
	root.add_child(screen)
	await _settle(420)
	_save("a_brewing_screen_padlocks_only")
	for name: String in ["EssenceRow1", "EssenceRow4"]:
		var button: BaseButton = screen.find_child(name, true, false) as BaseButton
		if button != null:
			button.pressed.emit()
	await _settle(60)
	_save("a_brewing_screen_two_paths_chosen")
	screen.queue_free()
	await _settle(4)


func _picker() -> void:
	_fresh()
	var back: ColorRect = _backdrop()
	var picker: TrialPicker = TrialPicker.open(back, Session.flags)
	await _settle(40)
	_save("b_trial_picker_none_passed")
	picker._close()
	await _settle(4)
	Session.set_flag(VaultTrials.flag_for(Affinity.Type.BEEFCAKE))
	Session.set_flag(VaultTrials.flag_for(Affinity.Type.REFUSEMANCER))
	picker = TrialPicker.open(back, Session.flags)
	await _settle(40)
	_save("b_trial_picker_progress_two_passed")
	picker._close()
	back.queue_free()
	await _settle(4)


func _brief() -> void:
	_fresh()
	for path: Affinity.Type in VaultTrials.PATHS:
		var back: ColorRect = _backdrop()
		var brief: RulesBrief = RulesBrief.open(back, VaultTrials.badges(path), "Before the fight: %s" % VaultGuardian.DISPLAY_NAME, Callable(), false)
		await _settle(30)
		_save("b_before_the_fight_%s_trial" % VaultTrials.key_of(path))
		if brief != null:
			brief.queue_free()
		back.queue_free()
		await _settle(4)


## The Gourmand trial with a deck that is half Beefcake, half Gourmand: the Beefcake cards in hand are dimmed.
func _battle() -> void:
	_fresh()
	Settings.battle_speed = 2
	var gourmand: Array[CardData] = []
	for id: String in ["BAS-G", "BAS-G", "BAS-G", "BAS-G", "BAS-G", "BAS-G", "BAS-G", "BAS-G", "G-01", "G-01", "G-06", "G-06", "G-07", "G-07", "G-09", "G-09", "G-23", "G-23", "G-04", "G-05"]:
		gourmand.append(Session.content.card(id))
	while Session.deck.cards.size() > 20:
		Session.deck.cards.pop_back()
	Session.deck.cards.append_array(gourmand)
	print("dec13_shots: the hero's deck has %d cards" % Session.deck.cards.size())
	# for the picture only: a smaller floor of Gourmand cards, so the five-card opening hand shows cards of both Paths
	var floors: Vector2i = Vector2i(GameState.trial_hand_infrastructure, GameState.trial_hand_plays)
	GameState.trial_hand_infrastructure = 2
	GameState.trial_hand_plays = 1
	var context: BattleContext = Session.make_vault_battle(int(Affinity.Type.GOURMAND))
	GameState.trial_hand_infrastructure = floors.x
	GameState.trial_hand_plays = floors.y
	Session.pending_battle = context
	var screen: BattleScreen = (load("res://scenes/battle.tscn") as PackedScene).instantiate() as BattleScreen
	root.add_child(screen)
	await _settle(30)
	if screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_done():
		screen.boss_intro.call("_finish")
	await _settle(200)
	_save("b_trial_mulligan_off_path_cards_dimmed")
	for _i: int in range(40):
		if screen.mode == BattleScreen.Mode.MAIN:
			break
		if screen.mode == BattleScreen.Mode.MULLIGAN and screen._mulligan_panel != null:
			screen._mulligan_choice(true)
		await _settle(45)
	print("dec13_shots: after keeping, mode %d, stage %d, awaiting %d" % [int(screen.mode), int(screen.game.stage), screen.game.awaiting_player()])
	await _settle(60)
	_save("b_trial_badge_in_the_battle")
	var found: Array[Node] = screen.find_children("Badge_Gourmand_Trial", "", true, false)
	print("dec13_shots: trial badge buttons in the battle = %d, mode %d" % [found.size(), int(screen.mode)])
	if not found.is_empty():
		var button: Control = found[0] as Control
		root.warp_mouse(button.get_global_rect().get_center())
		button.mouse_entered.emit()
		await _settle(40)
		_save("b_trial_badge_tooltip")
		button.mouse_exited.emit()
		await _settle(10)
	# an off-Path card in hand, hovered: dimmed, with the reason
	for card: CardInstance in screen.game.players[0].hand:
		if screen.game.path_barred(0, card.data) and screen.board.views.has(card.uid):
			var view: CardView = screen.board.views[card.uid] as CardView
			root.warp_mouse(view.get_global_rect().get_center())
			screen._on_card_hovered(view)
			await _settle(50)
			_save("b_dimmed_off_path_card_with_reason")
			print("dec13_shots: hovered %s, note '%s', dimmed %s" % [card.data.display_name, screen._hover_note(view), str(view.get_meta("dimmed", false))])
			screen._on_card_unhovered(view)
			break
	screen.queue_free()
	await _settle(4)
