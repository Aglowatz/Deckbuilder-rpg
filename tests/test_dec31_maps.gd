extends GutTest
## Dec 31 (Part F): unvisited dungeon rooms show their kind, the map key, and the area maps keep every marker on the picture.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func after_all() -> void:
	Session.new_game()


func _button(node: DungeonMap.MapNode, fogged: bool) -> MapNodeButton:
	var button: MapNodeButton = MapNodeButton.new()
	button.fogged = fogged
	button.setup(node, false, false)
	add_child_autofree(button)
	return button


func _labels(button: MapNodeButton) -> Array[String]:
	var names: Array[String] = []
	for label: Node in button.find_children("*", "Label", true, false):
		names.append((label as Label).text)
	return names


func _node_of(map: DungeonMap, kind: DungeonMap.Kind) -> DungeonMap.MapNode:
	for node: DungeonMap.MapNode in map.nodes:
		if node.kind == kind and not node.hidden:
			return node
	return null


func test_the_usual_kinds_show_and_the_secrets_do_not() -> void:
	for kind: int in [DungeonMap.Kind.BATTLE, DungeonMap.Kind.ELITE, DungeonMap.Kind.BOSS, DungeonMap.Kind.SHRINE, DungeonMap.Kind.EVENT, DungeonMap.Kind.TREASURE]:
		assert_true(MapNodeButton.shows_kind_unvisited(kind), "kind %d shows on an unvisited room" % kind)
		assert_ne(MapNodeButton.unvisited_title(kind), MapNodeButton.FOG_TITLE)
		assert_true(MapNodeButton.NODE_ICONS.has(kind), "and has a medallion")
	for kind: int in [DungeonMap.Kind.CHALLENGE, DungeonMap.Kind.RESCUE]:
		assert_false(MapNodeButton.shows_kind_unvisited(kind), "kind %d stays a secret" % kind)
		assert_eq(MapNodeButton.unvisited_title(kind), "???")
	assert_eq(MapNodeButton.unvisited_title(DungeonMap.Kind.BATTLE), "Fight")
	assert_eq(MapNodeButton.unvisited_title(DungeonMap.Kind.SHRINE), "Rest")
	assert_eq(MapNodeButton.unvisited_title(DungeonMap.Kind.BOSS), "Boss")


func test_an_unvisited_fight_shows_its_medallion_and_its_kind_not_its_name() -> void:
	var map: DungeonMap = TrialOfTheHollow.build_map()
	var boss: DungeonMap.MapNode = map.boss()
	var button: MapNodeButton = _button(boss, true)
	await get_tree().process_frame
	assert_null(button.find_child("FogMark", true, false), "no question mark")
	assert_true(button.kind_only())
	assert_not_null(button._medallion, "the boss medallion")
	assert_has(_labels(button), "Boss")
	assert_does_not_have(_labels(button), boss.title, "the room's own name is still kept back")
	assert_does_not_have(_labels(button), "???")
	assert_false(button._locked_stamp.visible, "no padlock over the icon")
	assert_true(button._medallion.modulate.r < 0.7, "an unreachable unvisited room is dimmed")
	var known: MapNodeButton = _button(boss, false)
	await get_tree().process_frame
	assert_has(_labels(known), boss.title, "a room stepped on shows its name as before")
	assert_true(known._locked_stamp.visible, "and an unreachable known room keeps its padlock")


func test_every_dungeon_room_of_a_usual_kind_has_an_icon_on_file() -> void:
	for kind: int in MapNodeButton.KEY_ORDER:
		assert_true(IconArt.has(str(MapNodeButton.NODE_ICONS[kind])), "%s has its medallion art" % str(MapNodeButton.KIND_LABELS[kind]))
		var icon: Control = MapNodeButton.kind_icon(kind, 30.0)
		assert_not_null(icon)
		icon.free()


func _map_screen(dungeon: String, progress: int) -> DungeonMapScreen:
	var screen: DungeonMapScreen = (load("res://scenes/dungeon_map.tscn") as PackedScene).instantiate() as DungeonMapScreen
	screen.screenshot_prepare({"dungeon": dungeon, "progress": str(progress), "quiet": "true"})
	add_child_autofree(screen)
	return screen


func test_the_house_of_gains_map_shows_kinds_and_a_key() -> void:
	var screen: DungeonMapScreen = _map_screen("D-HOG", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var marks: int = 0
	var typed: int = 0
	for node: DungeonMap.MapNode in screen.map.nodes:
		var button: MapNodeButton = screen.find_child("Room_%d" % node.number, true, false) as MapNodeButton
		if button == null or not button.visible or not button.fogged:
			continue
		if button.find_child("FogMark", true, false) != null:
			marks += 1
			assert_false(MapNodeButton.shows_kind_unvisited(node.kind), "%s keeps its ? only as a secret" % node.title)
		else:
			typed += 1
	assert_gt(typed, 3, "the unvisited fights, rests and treasures show what they are")
	var key: Control = screen.find_child("MapKey", true, false) as Control
	assert_not_null(key, "the map key")
	if key == null:
		return
	var rows: Array[Array] = screen.map_key_rows()
	assert_eq(str(rows[0][1]), "Fight")
	var words: Array[String] = []
	for row: Array in rows:
		words.append(str(row[1]))
	assert_has(words, "Boss")
	assert_eq(words.has("Secret"), marks > 0, "the ? is in the key exactly while the map still shows one")
	await get_tree().process_frame
	var screen_rect: Rect2 = Rect2(Vector2.ZERO, Vector2(1920.0, 1080.0))
	assert_true(screen_rect.encloses(key.get_global_rect()), "the key is on the screen: %s" % str(key.get_global_rect()))
	assert_true(key.get_global_rect().end.x <= 160.0, "and in the side band, no wider than the HP and gold panels over it: %s" % str(key.get_global_rect()))
	var rules: Control = screen.find_child("RulesButton", true, false) as Control
	if rules != null:
		assert_false(key.get_global_rect().intersects(rules.get_global_rect()), "and clear of the Rules button")


func test_the_hover_text_names_the_kind() -> void:
	assert_string_contains(DungeonMapScreen.unvisited_text(DungeonMap.Kind.BATTLE), "A fight.")
	assert_string_contains(DungeonMapScreen.unvisited_text(DungeonMap.Kind.SHRINE), "rest")
	assert_eq(DungeonMapScreen.unvisited_text(DungeonMap.Kind.RESCUE), "Unknown.")
	var screen: DungeonMapScreen = _map_screen("D-HOG", 2)
	await get_tree().process_frame
	for node: DungeonMap.MapNode in screen.map.nodes:
		if node.hidden or screen.node_known(node) or node.kind != DungeonMap.Kind.BATTLE:
			continue
		screen._on_node_hovered(node.id)
		assert_eq(screen._info_title.text, "Fight")
		assert_string_contains(screen._info_body.text, "A fight.")
		assert_false(screen._info_body.text.contains(node.enemy_name), "who it is stays back")
		return
	fail_test("no unvisited fight on the map")
