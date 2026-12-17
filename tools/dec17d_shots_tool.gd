extends RefCounted
## Dec 17 day (shots): every picture of Batch 24 in the game. Agnes Overdue's ghost portrait and her ghost in the D.N.A.; the
## graveside behind the royal funeral; Clench's throne room behind the "flex" cutscene; Foil Fenwick's stall before the Prismatic
## Pack is stocked; Old Meatloaf broken and mended; the Gainlands' loading screen; a wheel of the Capital with its runner.
## JPGs in docs/overnight_shots/dec17d/. Saving is off and the launcher runs under the save guard.
##   DEC17D_SHOTS=portrait,graveside,throne,fenwick,loading,agnes,meatloaf,wheel picks parts

const OUT: String = "res://docs/overnight_shots/dec17d/"

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	SceneManager.show_loading_screens = false
	var wanted: String = OS.get_environment("DEC17D_SHOTS")
	var parts: PackedStringArray = wanted.split(",", false) if not wanted.is_empty() else PackedStringArray(
		["portrait", "graveside", "throne", "fenwick", "loading", "agnes", "meatloaf", "wheel"])
	for part: String in parts:
		match part:
			"portrait":
				await _portrait()
			"graveside":
				await _graveside()
			"throne":
				await _throne()
			"fenwick":
				await _fenwick()
			"loading":
				await _loading()
			"agnes":
				await _agnes()
			"meatloaf":
				await _meatloaf()
			"wheel":
				await _wheel()
	print("dec17d_shots: done")


func _settle(frames: int) -> void:
	for i: int in frames:
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _seconds(seconds: float) -> void:
	await tree.create_timer(seconds).timeout
	await _settle(2)


func _backdrop(color: Color = Color(0.2, 0.19, 0.24)) -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = color
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec17d_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh(path: Affinity.Type = Affinity.Type.GOURMAND) -> void:
	Session.new_game()
	Session.ensure_game(path)
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


## Agnes speaks: the painted ghost, no tint in code; Old Hob beside her for comparison.
func _portrait() -> void:
	_fresh()
	var back: ColorRect = _backdrop()
	var dialogue: DialogueBox = DialogueBox.new()
	back.add_child(dialogue)
	await _settle(10)
	var lines: Array[String] = ZoneStoryText.for_zone("necrocrat").get_lines("freed_npc.agnes")
	dialogue.start("Agnes Overdue", [str(lines[0])] as Array[String], "NPC-AGNES")
	await _settle(50)
	dialogue.press()
	await _settle(40)
	print("dec17d_shots: Agnes's portrait: tinted in code = %s, alpha %.2f, picture %s" % [str(dialogue._portrait.ghost),
		dialogue._portrait._image.self_modulate.a, Portraits.shown_id("NPC-AGNES")])
	_save("a1_agnes_ghost_portrait")
	dialogue.close_now()
	back.queue_free()
	await _settle(6)


## The royal funeral at the end of Grave Row, over the graveside painting: every line's shot, so a line that covers the picture shows.
func _graveside() -> void:
	_fresh()
	var back: ColorRect = _backdrop(Color(0.05, 0.05, 0.07))
	var dialogue: DialogueBox = DialogueBox.new()
	back.add_child(dialogue)
	await _settle(10)
	var done: Array[bool] = [false]
	StoryScenePlayer.play(dialogue, "royal_funeral", func() -> void: done[0] = true)
	var n: int = 0
	for _step: int in range(40):
		if done[0]:
			break
		await _settle(30)
		dialogue.press()
		await _settle(24)
		n += 1
		if n == 1 or n == 3 or n == 6:
			_save("a3_graveside_royal_funeral_line_%d" % n)
		dialogue.press()
	for still: Node in root.find_children("*", "StillBackdrop", true, false):
		print("dec17d_shots: the funeral's backdrop was %s" % str(still.get("still_id")))
	print("dec17d_shots: the funeral %s after %d lines" % ["ended" if done[0] else "did NOT end", n])
	back.queue_free()
	await _settle(6)


## The talk in the throne hall before the Clench fight: the "flex" cutscene, beats 1 and 2.
func _throne() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	var screen: CutsceneScreen = CutsceneScreen.make("flex")
	root.add_child(screen)
	await _seconds(2.5)
	print("dec17d_shots: the flex cutscene's backdrop is %s" % screen.backdrop_id())
	_save("a4_clench_throne_room_beat_1")
	screen.advance()
	await _seconds(0.4)
	screen.advance()
	await _seconds(2.0)
	_save("a4_clench_throne_room_beat_2")
	screen.queue_free()
	await _settle(6)


## Foil Fenwick's stall as a new player sees it: the Prismatic Pack is not stocked yet.
func _fenwick() -> void:
	_fresh()
	await _seconds(7.0)  # the new game's own notices fade first
	var shop_script: GDScript = load("res://ui/town/pack_shop_screen.gd") as GDScript
	var shop: Node = shop_script.call("make", "pack_vendor", "town.pack_vendor") as Node
	root.add_child(shop)
	await _seconds(2.5)
	_save("a5_fenwick_stall_prismatic_pack_locked")
	shop.queue_free()
	await _settle(6)


func _loading() -> void:
	var back: ColorRect = _backdrop(Color.BLACK)
	var screen: LoadingScreen = LoadingScreen.make(Areas.GAINLANDS)
	back.add_child(screen)
	screen.set_progress(0.6)
	await _seconds(1.5)
	var tip: Control = screen.find_child("TipText", true, false) as Control
	print("dec17d_shots: the Gainlands loading screen shows %s; the tip sits at %s" % [screen.loading_id, str(tip.get_global_rect()) if tip != null else "?"])
	_save("a7_gainlands_loading_screen")
	back.queue_free()
	await _settle(6)


func _zone(zone_id: String) -> ZoneScene:
	Session.enter_zone(zone_id)
	for _i: int in range(600):
		await _settle(5)
		var scene: Node = tree.current_scene
		if scene is ZoneScene and not SceneManager.busy:
			var zone: ZoneScene = scene as ZoneScene
			for _n: int in range(16):  # the zone title card, the arrival lines, the first-visit tips
				await _seconds(0.5)
				_quiet(zone)
			for enemy: ZoneEnemy in zone.enemies:
				enemy.process_mode = Node.PROCESS_MODE_DISABLED
			return zone
	print("dec17d_shots: zone %s never loaded" % zone_id)
	return null


## Closes whatever talks over the picture: an open dialogue, a first-visit tip.
func _quiet(zone: ZoneScene) -> void:
	if zone.dialogue != null and zone.dialogue.active:
		zone.dialogue.close_now()
	for button: Node in root.find_children("*", "BaseButton", true, false):
		if button is Button and (button as Button).text == "Got it" and (button as Button).is_visible_in_tree():
			(button as Button).pressed.emit()


## The picture, and a close-up of it around a point of the world (the whole frame is small on a figure 2 m tall).
func _save_near(zone: ZoneScene, name: String, at: Vector3, half: int = 330) -> void:
	_quiet(zone)
	await _settle(6)
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	# the close-up: the zone's own camera brought near for one picture (the game never stands this close)
	var near: Camera3D = Camera3D.new()
	near.fov = zone._camera.fov
	zone.add_child(near)
	near.global_position = at + Vector3(0.0, 1.6, float(half) / 70.0)
	near.look_at(at, Vector3.UP)
	near.make_current()
	await _settle(24)
	root.get_texture().get_image().save_jpg(OUT + name + "_closeup.jpg", 0.92)
	zone._camera.make_current()
	near.queue_free()
	await _settle(4)
	print("dec17d_shots: %s.jpg and its close-up" % name)


func _stand(zone: ZoneScene, pos: Vector3) -> void:
	var builder: Object = zone.get("builder") as Object
	if builder != null and builder.has_method("height_at"):
		pos.y = float(builder.call("height_at", pos))
	zone.player.position = pos
	zone._spawn_grace = 100000.0
	zone._invulnerable = 100000.0
	zone._camera.position = zone.player.position + CameraRig.shape(zone.camera_offset)


func _spot(zone: ZoneScene, id: String) -> ZoneSpot:
	for spot: ZoneSpot in zone.spots:
		if spot.id == id:
			return spot
	return null


func _leave(zone: ZoneScene) -> void:
	if zone != null and is_instance_valid(zone):
		zone.queue_free()
	await _settle(10)


## Agnes at the D.N.A.'s front desk: the hero to her south, then to her east and north (her side and back views).
func _agnes() -> void:
	_fresh(Affinity.Type.NECROCRAT)
	var zone: ZoneScene = await _zone("necrocrat")
	if zone == null:
		return
	var spot: ZoneSpot = _spot(zone, "dolores")
	if spot == null:
		print("dec17d_shots: no front desk spot")
		return
	var views: Dictionary = {"front": Vector3(0.4, 0, 2.4), "side": Vector3(2.6, 0, 0.3), "back": Vector3(0.3, 0, -2.6)}
	for key: String in views.keys():
		_stand(zone, spot.position + (views[key] as Vector3))
		await _seconds(2.5)
		_quiet(zone)
		for actor: Node in zone.find_children("Sprite_Agnes*", "SpriteActor", true, false):
			var sprite: WorldSprite = (actor as SpriteActor).sprite
			print("dec17d_shots: Agnes's sprite (%s): set %s, frame %s, flip %s, scale %s" % [key, (actor as SpriteActor).character, sprite.current_key if sprite != null else "?",
				str(sprite.current_flip) if sprite != null else "?", str((actor as Node3D).scale)])
		await _save_near(zone, "a2_agnes_ghost_sprite_%s" % key, spot.position + Vector3(0, 1.0, 0))
	await _leave(zone)


## Old Meatloaf by the Grand Pantry's west wall: broken, then mended.
func _meatloaf() -> void:
	_fresh(Affinity.Type.GOURMAND)
	var zone: ZoneScene = await _zone("gourmand")
	if zone == null:
		return
	var spot: ZoneSpot = _spot(zone, "old_meatloaf")
	if spot == null:
		print("dec17d_shots: no Old Meatloaf spot")
		return
	_stand(zone, spot.position + Vector3(1.6, 0.0, 2.6))
	await _seconds(2.5)
	for golem: Node in tree.get_nodes_in_group(BuffetProps.GOLEM_GROUP):
		print("dec17d_shots: Old Meatloaf painted = %s, at %s, hero at %s" % [str(golem.get_meta(&"painted", false)), str((golem as Node3D).global_position), str(zone.player.global_position)])
	await _save_near(zone, "a6_old_meatloaf_broken", spot.position + Vector3(0, 1.2, 0), 420)
	Session.set_flag(StringName(BuffetZone.FLAG_MENDED))
	zone.call("refresh_quest_signs")
	await _seconds(1.5)
	await _save_near(zone, "a6_old_meatloaf_mended", spot.position + Vector3(0, 1.2, 0), 420)
	await _leave(zone)


## A wheel of the Transit Yards with its runner (the Beefcakes not free yet).
func _wheel() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	var zone: ZoneScene = await _zone(CapitalZone.ID)
	if zone == null:
		return
	var builder: CapitalBuilder = zone.get("builder") as CapitalBuilder
	for n: int in [2, 3]:
		var crew: Dictionary = builder.wheel_crews.get(n, {}) as Dictionary
		var runner: SpriteActor = crew.get("actor", null) as SpriteActor
		_stand(zone, builder.anchor("wheel_%d" % n) + Vector3(1.5, 0.0, 0.6))
		await _seconds(2.5)
		if runner != null and is_instance_valid(runner):
			print("dec17d_shots: wheel %d: runner set %s, frame %s, scale %s" % [n, runner.character, runner.sprite.current_key if runner.sprite != null else "?", str(runner.scale)])
		var hub: Vector3 = builder.anchor("wheel_%d" % n) + Vector3(0, 2.0, 0)
		await _save_near(zone, "a8_capital_wheel_%d_runner" % n, hub, 420)
		await _seconds(0.12)
		await _save_near(zone, "a8_capital_wheel_%d_runner_next_frame" % n, hub, 420)
	await _leave(zone)
