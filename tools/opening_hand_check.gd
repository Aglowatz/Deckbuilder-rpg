extends RefCounted
## Dec 17 day (Part B): the Opening-hand smoke. Every fight that starts with an ally, a guest or a start-of-fight display is opened
## in the real battle scene, and from its first frame until the opening hand is kept `OpeningHandGuard.covering` is asked whether
## anything draws over the Opening-hand box. Then the hand is kept with one input (the mouse on Keep Hand, Space, or the pad's A).
## It fails when anything is ever over the box, when the box is up while a boss's entrance still plays, when the mouse over
## Keep Hand is not over Keep Hand (something takes the click first), or when the input does not keep the hand.
##   bash tools/run_opening_hand_smoke.sh [--only=lab] [--quick]     (--old-fault: the game before the fix, which must fail)

const INPUTS: Array[String] = ["mouse", "space", "pad"]
const BATTLE_SCENE: String = "res://scenes/battle.tscn"
const MAX_FRAMES: int = 1500

var failures: Array[String] = []
var lines: PackedStringArray = []
var cases: int = 0
var frames: int = 0
var intros_seen: int = 0


func fail(what: String) -> void:
	if not failures.has(what):
		failures.append(what)
		print("opening_hand: FAILED - %s" % what)


func summary() -> String:
	return "opening_hand: %d fights x inputs, %d frames checked, %d boss entrances seen, %d failure(s)" % [cases, frames, intros_seen, failures.size()]


## The fights: [name, a Callable that returns the fight's BattleContext with the Session set up for it].
func plans() -> Array[Array]:
	var list: Array[Array] = [
		["lab: Dr. Siphon with Elowen", _lab.bind(true)],
		["lab: Dr. Siphon alone", _lab.bind(false)],
		["house of gains: Clench with Flex", _gains],
		["castle: Primm phase 1 with four leaders", _primm.bind(0)],
		["castle: Primm phase 2 with four leaders", _primm.bind(1)],
		["castle: Primm phase 3 with four leaders", _primm.bind(2)],
	]
	for path: Affinity.Type in VaultTrials.PATHS:
		list.append(["vault: the %s trial" % Affinity.display_name(path), _trial.bind(int(path))])
	list.append(["draft: the first rival", _draft])
	list.append(["practice: a plain duel", _practice])
	return list


func run_all(tree: SceneTree, only: String = "", quick: bool = false) -> bool:
	Session.save_enabled = false
	var n: int = 0
	for plan: Array in plans():
		if not only.is_empty() and not str(plan[0]).contains(only):
			continue
		var inputs: Array[String] = INPUTS.duplicate()
		if quick:
			inputs = [INPUTS[n % INPUTS.size()]] as Array[String]
		for input: String in inputs:
			await run_case(tree, str(plan[0]), plan[1] as Callable, input)
		n += 1
	return failures.is_empty()


func run_case(tree: SceneTree, name: String, make: Callable, input: String) -> bool:
	cases += 1
	var before: int = failures.size()
	var label: String = "%s [%s]" % [name, input]
	var context: BattleContext = make.call() as BattleContext
	if context == null:
		fail("%s: the fight could not be made" % label)
		return false
	Session.pending_battle = context
	var screen: BattleScreen = (load(BATTLE_SCENE) as PackedScene).instantiate() as BattleScreen
	screen.screenshot_prepare({"no_tutorial": "true"})
	tree.root.add_child(screen)
	var waited: int = 0
	var had_intro: bool = false
	var up: int = 0
	# from the first frame: the boss's entrance (if any), then the box
	while waited < MAX_FRAMES and up < 45:
		await tree.process_frame
		waited += 1
		var intro: bool = screen.boss_intro != null and is_instance_valid(screen.boss_intro) and not screen.boss_intro.is_queued_for_deletion()
		var box: bool = not screen.mulligan_rect().size.is_zero_approx()
		had_intro = had_intro or intro
		if intro and box:
			fail("%s: the Opening-hand box is up while the boss's entrance still plays" % label)
		if intro and waited % 30 == 0:
			_tap_key(KEY_SHIFT)  # any key skips an entrance
		if box:
			up += 1
			frames += 1
			var over: String = OpeningHandGuard.describe(screen)
			if not over.is_empty():
				fail("%s: over the Opening-hand box: %s" % [label, over])
	if had_intro:
		intros_seen += 1
	if up == 0:
		fail("%s: the Opening-hand box never came up (%d frames)" % [label, waited])
	else:
		await _keep(tree, screen, label, input)
	var allies: PackedStringArray = []
	for card: CardInstance in context.game.players[0].field:
		allies.append(card.data.display_name)
	lines.append("%s: %s%s%s" % [label, "OK" if failures.size() == before else "FAILED", ", after the boss's entrance" if had_intro else "", (", on your field: " + ", ".join(allies)) if not allies.is_empty() else ""])
	screen.queue_free()
	Session.pending_battle = null
	_leave()
	for i: int in range(6):
		await tree.process_frame
	return failures.size() == before


func _keep(tree: SceneTree, screen: BattleScreen, label: String, input: String) -> void:
	var keep: Button = null
	for node: Node in screen._mulligan_panel.find_children("*", "Button", true, false):
		if (node as Button).text.contains("Keep"):
			keep = node as Button
	if keep == null:
		fail("%s: no Keep Hand button" % label)
		return
	var spot: Vector2 = keep.get_global_rect().get_center()
	match input:
		"mouse":
			var driver: UiDriver = UiDriver.new(tree)
			await driver.move_to(spot)
			await tree.process_frame
			var under: Control = tree.root.gui_get_hovered_control()
			if under != keep:
				fail("%s: the mouse over Keep Hand is over %s" % [label, str(under.get_path()) if under != null else "nothing"])
			await driver.click(spot)
		"space":
			_tap_key(KEY_SPACE)
		"pad":
			var pad: PadDriver = PadDriver.new(tree)
			await pad.tap(JOY_BUTTON_A)
	for i: int in range(90):
		await tree.process_frame
		frames += 1
		if screen.game.stage != GameState.Stage.MULLIGAN:
			break
		var over: String = OpeningHandGuard.describe(screen)
		if not over.is_empty():
			fail("%s: over the Opening-hand box: %s" % [label, over])
	if screen.game.stage == GameState.Stage.MULLIGAN:
		fail("%s: the input did not keep the hand" % label)
	elif not screen.mulligan_rect().size.is_zero_approx():
		fail("%s: the hand is kept and the box is still up" % label)
	if input == "pad":
		_mouse_nudge()


func _tap_key(keycode: Key) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = keycode
		event.physical_keycode = keycode
		event.pressed = pressed
		Input.parse_input_event(event)


## After a pad case: a mouse move, so the next case starts with the mouse and keyboard in use again.
func _mouse_nudge() -> void:
	var motion: InputEventMouseMotion = InputEventMouseMotion.new()
	motion.position = Vector2(40, 40)
	motion.relative = Vector2(4, 4)
	Input.parse_input_event(motion)


# ---- the fights -------------------------------------------------------------------------------------------------------------------

func _fresh() -> void:
	_leave()
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	DungeonCatalog.reset()
	MainDungeons.reset()


func _leave() -> void:
	Session.main_dungeon_active = false
	Session.mini_active = false
	Session.town_side_active = false
	Session.run = null
	Session.zone_run = null
	Session.boss_phase = 0
	if Session.get("_draft_real_profile") != null:
		Session.profile = Session.get("_draft_real_profile") as PlayerProfile
		Session.set("_draft_real_profile", null)
	Session.draft = null
	Session.pending_draft_result = {}


func _lab(with_elowen: bool) -> BattleContext:
	_fresh()
	Session.dungeon_key = PathologyLab.DUNGEON_ID
	Session.dungeon_map = MainDungeons.build_map(PathologyLab.DUNGEON_ID)
	Session.mini_active = true
	Session.town_side_active = true
	var sources: Array[ModifierSource] = []
	if DungeonRules.player_source(PathologyLab.DUNGEON_ID) != null:
		sources.append(DungeonRules.player_source(PathologyLab.DUNGEON_ID))
	if with_elowen:
		sources.append(PathologyLab.rescuer_boon())
	Session.run = DungeonRun.enter(Session.profile, Session.deck, sources)
	var context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	if with_elowen and not ProtocolJam.has_ally(context.game, 0):
		fail("lab: Elowen is not on the field")
	return context


func _gains() -> BattleContext:
	_fresh()
	Session.begin_zone_visit(HouseOfGainsDungeon.ZONE_ID)
	Session.dungeon_key = HouseOfGainsDungeon.ZONE_ID
	Session.dungeon_map = MainDungeons.build_map(HouseOfGainsDungeon.ZONE_ID)
	var sources: Array[ModifierSource] = Session.zone_run.run.dungeon_sources.duplicate()
	sources.append(MainDungeonDef.boon_source(HouseOfGainsDungeon.BOON_NAME, [] as Array[Modifier]))
	Session.run = DungeonRun.enter(Session.profile, Session.deck, sources)
	Session.main_dungeon_active = true
	var context: BattleContext = Session.make_dungeon_battle(Session.dungeon_map.boss())
	if context.game.players[0].field.is_empty():
		fail("house of gains: Flex is not on the field")
	return context


func _primm(phase: int) -> BattleContext:
	_fresh()
	for zone_id: String in CastleAllies.ZONES:
		Session.complete_zone(zone_id)
	Session.begin_zone_visit(CapitalZone.ID)
	Session.dungeon_key = CapitalZone.ID
	Session.dungeon_map = MainDungeons.build_map(CapitalZone.ID)
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	Session.boss_phase_pending = false
	Session.boss_boons_given = false
	for number: int in CastleAllies.ROOMS:
		CastleAllies.win_room(Session.run, Session.flags, "final", number)
	if CastleAllies.earned(Session.run).size() != 4:
		fail("castle: %d of 4 leaders won over" % CastleAllies.earned(Session.run).size())
	Session.boss_phase = phase
	return Session.make_dungeon_battle(Session.dungeon_map.boss())


func _trial(path: int) -> BattleContext:
	_fresh()
	return Session.make_vault_battle(path)


func _draft() -> BattleContext:
	_fresh()
	DevActions.set_level(20, true)
	Session.gold = 5000
	for zone_id: String in ZoneDefs.ids():
		Session.complete_zone(zone_id)
	Session.complete_zone(CapitalZone.ID)
	Session.open_shuffle_house_if_due()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	if not Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE), int(Affinity.Type.GOURMAND)] as Array[int]):
		fail("draft: the Classic Draft did not start")
		return null
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	Session.draft_begin_run()
	var context: BattleContext = Session.make_draft_battle()
	Session.set("_draft_real_profile", Session.profile)
	Session.profile = context.draft_profile
	return context


func _practice() -> BattleContext:
	_fresh()
	return Session.make_practice_battle()
