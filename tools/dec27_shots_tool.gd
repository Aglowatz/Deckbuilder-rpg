extends RefCounted
## Dec 27 (shots): every picture of Batch 25 where the game shows it. The two loading screens with their tip, the title in both
## states, the opening still with its three captions, every cutscene beat over a replaced still, memories 2 and 4, the three
## ending beats, the credits pan (start, middle, end), the Verdant Dump's banner, the D.N.A. map with its markers and the five
## Dump kit pieces from the zone's usual camera. JPGs in docs/overnight_shots/dec27/. Saving is off; the launcher runs under the save guard.
##   DEC27_SHOTS=loading,title,wake,cutscenes,memories,ending,credits,map,dump picks parts

const OUT: String = "res://docs/overnight_shots/dec27/"
const CUTSCENES: Array[String] = ["flex", "rescue", "wonder", "vacancy", "sever", "primm_end"]
const REPLACED: Array[String] = ["STORY-CLENCH-THRONE", "STORY-RESCUE", "STORY-WONDER", "STORY-VACANCY", "STORY-SEVER", "STORY-PRIMM-FALL"]
const ENDING_FX: Array[String] = ["unite", "dove", "stamp"]
const DUMP_PIECES: Array[String] = ["DUMP-HERO-JUNK-MOUNTAIN", "DUMP-HERO-THRONE-DUMPSTER", "DUMP-PROP-TYRE", "DUMP-TREE-BIRCH", "DUMP-PROP-SCRAPPILE"]

var root: Window
var tree: SceneTree


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.toasts.visible = false
	SceneManager.show_loading_screens = false
	var wanted: String = OS.get_environment("DEC27_SHOTS")
	var parts: PackedStringArray = wanted.split(",", false) if not wanted.is_empty() else PackedStringArray(
		["loading", "title", "wake", "cutscenes", "memories", "ending", "credits", "map", "dump"])
	for part: String in parts:
		match part:
			"loading":
				await _loading()
			"title":
				await _title()
			"wake":
				await _wake()
			"cutscenes":
				await _cutscenes()
			"memories":
				await _memories()
			"ending":
				await _ending()
			"credits":
				await _credits()
			"map":
				await _map()
			"dump":
				await _dump()
	print("dec27_shots: done")


func _settle(frames: int) -> void:
	for i: int in frames:
		Session.toasts.visible = false
		for layer: Node in root.find_children("*", "QuestNoticeLayer", true, false):
			(layer as CanvasLayer).visible = false
		await tree.process_frame


func _seconds(seconds: float) -> void:
	await tree.create_timer(seconds).timeout
	await _settle(2)


func _backdrop(color: Color = Color.BLACK) -> ColorRect:
	var back: ColorRect = ColorRect.new()
	back.color = color
	back.size = Vector2(root.size)
	root.add_child(back)
	return back


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec27_shots: %s.jpg (%dx%d)" % [name, image.get_width(), image.get_height()])


func _fresh(path: Affinity.Type = Affinity.Type.REFUSEMANCER) -> void:
	Session.new_game()
	Session.ensure_game(path)
	Session.profile.intro_dungeon_cleared = true
	Session.toasts.visible = false


func _loading() -> void:
	for area: String in [Areas.DUMP, Areas.GAINLANDS]:
		var back: ColorRect = _backdrop()
		var screen: LoadingScreen = LoadingScreen.make(area)
		back.add_child(screen)
		screen.set_progress(0.6)
		await _seconds(1.5)
		var tip: Control = screen.find_child("TipText", true, false) as Control
		print("dec27_shots: loading %s shows %s; the tip sits at %s" % [area, screen.loading_id, str(tip.get_global_rect()) if tip != null else "?"])
		_save("load_%s" % screen.loading_id.trim_prefix("LOAD-").to_lower())
		back.queue_free()
		await _settle(6)


func _title() -> void:
	for night: bool in [false, true]:
		var title: Control = (load("res://scenes/title.tscn") as PackedScene).instantiate() as Control
		title.call("screenshot_prepare", {"postgame": "true" if night else "false"})
		root.add_child(title)
		await _seconds(3.0)
		_save("title_after_the_story" if night else "title_new_game")
		title.queue_free()
		await _settle(6)


func _wake() -> void:
	_fresh()
	var back: ColorRect = _backdrop()
	var id: String = StoryStills.opening_wake()
	var lines: Array[String] = StoryStills.captions(id)
	var screen: StoryStillScreen = StoryStillScreen.make(id)
	back.add_child(screen)
	await _seconds(2.0)
	for n: int in lines.size():
		await _seconds(2.6)
		print("dec27_shots: wake caption %d: %s" % [n + 1, lines[n]])
		_save("wake_night_caption_%d" % (n + 1))
		var box: DialogueBox = screen.get("dialogue") as DialogueBox
		if box != null and n < lines.size() - 1:
			box.press()
			await _seconds(0.3)
			box.press()
	back.queue_free()
	await _settle(6)


func _cutscenes() -> void:
	_fresh(Affinity.Type.BEEFCAKE)
	for scene_id: String in CUTSCENES:
		var beats: Array = CutsceneDefs.beats(scene_id)
		for index: int in beats.size():
			var n: int = int((beats[index] as Dictionary)["n"])
			var still: String = StoryStills.cutscene_backdrop(scene_id, n)
			if not REPLACED.has(still):
				continue
			var screen: CutsceneScreen = CutsceneScreen.make(scene_id)
			screen.set("_index", index)
			root.add_child(screen)
			await _seconds(2.4)
			_save("scene_%s_beat_%d" % [scene_id, n])
			screen.queue_free()
			await _settle(4)


func _memories() -> void:
	_fresh()
	var story: StoryText = StoryText.shared()
	for number: int in [2, 4]:
		var back: ColorRect = _backdrop()
		var lines: Array[String] = story.get_lines(MemoryDefs.key(number, "fragment"))
		var screen: MemoryScreen = MemoryScreen.make(number, story.text(MemoryDefs.key(number, "title")), lines)
		back.add_child(screen)
		await _seconds(4.0)
		_save("memory_%d_first_line" % number)
		while int(screen.get("_shown")) < lines.size():
			screen.call("_next_line")
			await _seconds(0.4)
		await _seconds(2.5)
		_save("memory_%d_last_line" % number)
		back.queue_free()
		await _settle(6)


func _ending() -> void:
	_fresh()
	for index: int in EndingDefs.BEATS.size():
		var beat: Dictionary = EndingDefs.BEATS[index]
		if not ENDING_FX.has(str(beat["fx"])):
			continue
		var ending: Control = (load("res://scenes/ending.tscn") as PackedScene).instantiate() as Control
		ending.call("screenshot_prepare", {"beat": index, "nostill": true})
		root.add_child(ending)
		await _seconds(3.2)
		_save("ending_%s" % StoryStills.ending_backdrop(str(beat["fx"])).trim_prefix("STORY-EPI-").to_lower())
		ending.queue_free()
		await _settle(6)


func _credits() -> void:
	_fresh()
	var ending: Control = (load("res://scenes/ending.tscn") as PackedScene).instantiate() as Control
	ending.call("screenshot_prepare", {"beat": EndingDefs.BEATS.size() - 1, "nostill": true, "credits": true})
	root.add_child(ending)
	await _seconds(4.0)
	var picture: TextureRect = ending.get_node_or_null("CreditsPanorama") as TextureRect
	if picture == null:
		print("dec27_shots: NO credits panorama")
		ending.queue_free()
		return
	var x0: float = picture.position.x
	await _seconds(10.0)
	var speed: float = (x0 - picture.position.x) / 10.0
	var travel: float = picture.size.x - 1920.0
	print("dec27_shots: credits panorama texture %s, drawn %s, pans %.0f px at %.1f px/s (%.0f s for the whole pan)" % [
		str(picture.texture.get_size()), str(picture.size), travel, speed, travel / maxf(speed, 0.001)])
	_save("credits_pan_start")
	for tween: Tween in tree.get_processed_tweens():
		tween.pause()
	picture.position.x = -travel * 0.5
	await _settle(4)
	_save("credits_pan_middle")
	picture.position.x = -travel
	await _settle(4)
	_save("credits_pan_end")
	var credits: Control = ending.get_node_or_null("Credits") as Control
	if credits != null:
		credits.visible = false
	for child: Node in ending.get_children():
		if child is ColorRect and (child as ColorRect).z_index == 60:
			(child as ColorRect).visible = false
	await _settle(4)
	_save("credits_pan_end_no_words_no_shade")
	ending.queue_free()
	await _settle(6)


func _enter(zone_id: String, quiet: bool = true) -> ZoneScene:
	Session.enter_zone(zone_id)
	for _i: int in range(600):
		await _settle(5)
		var scene: Node = tree.current_scene
		if scene is ZoneScene and not SceneManager.busy:
			var zone: ZoneScene = scene as ZoneScene
			if not quiet:
				return zone
			for _n: int in range(16):
				await _seconds(0.5)
				_quiet(zone)
			for enemy: ZoneEnemy in zone.enemies:
				enemy.process_mode = Node.PROCESS_MODE_DISABLED
			return zone
	print("dec27_shots: zone %s never loaded" % zone_id)
	return null


func _quiet(zone: ZoneScene) -> void:
	if zone.dialogue != null and zone.dialogue.active:
		zone.dialogue.close_now()
	for button: Node in root.find_children("*", "BaseButton", true, false):
		if button is Button and (button as Button).text == "Got it" and (button as Button).is_visible_in_tree():
			(button as Button).pressed.emit()


func _stand(zone: ZoneScene, pos: Vector3) -> void:
	var builder: Object = zone.get("builder") as Object
	if builder != null and builder.has_method("height_at"):
		pos.y = float(builder.call("height_at", pos))
	zone.player.position = pos
	zone._spawn_grace = 100000.0
	zone._invulnerable = 100000.0
	zone._camera.position = zone.player.position + CameraRig.shape(zone.camera_offset)


func _leave(zone: ZoneScene) -> void:
	if zone != null and is_instance_valid(zone):
		zone.queue_free()
	await _settle(10)


## The D.N.A.'s map (M): as a new player sees it, then with every place revealed.
func _map() -> void:
	_fresh(Affinity.Type.NECROCRAT)
	var zone: ZoneScene = await _enter("necrocrat")
	if zone == null:
		return
	zone.call("_screenshot_open", "map")
	await _seconds(2.5)
	_save("dna_map_new_player")
	for screen: Node in root.find_children("*", "FullMapScreen", true, false):
		(screen as FullMapScreen).closed.emit()
	await _seconds(1.0)
	zone.call("_screenshot_open", "map_all")
	await _seconds(3.0)
	_save("dna_map_all_markers")
	for button: Node in root.find_children("*", "BaseButton", true, false):
		if button is BaseButton and str(button.get("text")).begins_with("Point me to") and (button as Control).is_visible_in_tree():
			(button as BaseButton).pressed.emit()
	await _seconds(1.5)
	_save("dna_map_point_me_to")
	await _leave(zone)


## Every texture a mesh draws with (plain and shader materials).
func _textures_of(mesh: MeshInstance3D) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	var materials: Array[Material] = []
	if mesh.material_override != null:
		materials.append(mesh.material_override)
	if mesh.mesh != null:
		for s: int in mesh.mesh.get_surface_count():
			var m: Material = mesh.get_active_material(s)
			if m != null:
				materials.append(m)
	for m: Material in materials:
		if m is BaseMaterial3D and (m as BaseMaterial3D).albedo_texture != null:
			found.append((m as BaseMaterial3D).albedo_texture.resource_path)
		elif m is ShaderMaterial and (m as ShaderMaterial).shader != null:
			for uniform: Dictionary in (m as ShaderMaterial).shader.get_shader_uniform_list():
				var value: Variant = (m as ShaderMaterial).get_shader_parameter(str(uniform["name"]))
				if value is Texture2D:
					found.append((value as Texture2D).resource_path)
	return found


## The Dump: the banner as the zone opens, then each replaced kit piece from the zone's usual camera (the hero on the nearest
## ground he can stand on in front of a copy) and a close-up, with the piece's drawn size and its lowest point against the ground.
func _dump() -> void:
	_fresh(Affinity.Type.REFUSEMANCER)
	var zone: ZoneScene = await _enter("refusemancer", false)
	if zone == null:
		return
	await _seconds(2.2)
	_save("dump_zone_banner")
	for _n: int in range(16):
		await _seconds(0.5)
		_quiet(zone)
	for enemy: ZoneEnemy in zone.enemies:
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	var builder: Object = zone.get("builder") as Object
	var start: Vector3 = zone.player.position
	# piece id -> [[position, height], ...]
	var where: Dictionary = {}
	for id: String in DUMP_PIECES:
		where[id] = []
	for node: Node in zone.find_children("Kit_*", "Node3D", true, false):
		var n3: Node3D = node as Node3D
		var id: String = ""
		if n3.name.begins_with("Kit_DUMP-HERO-JUNK-MOUNTAIN") or n3.name.begins_with("Kit_DUMP-HERO-THRONE-DUMPSTER"):
			id = str(n3.name).trim_prefix("Kit_").rstrip("0123456789")
		elif n3.name.begins_with("Kit_tire_stack"):
			id = "DUMP-PROP-TYRE"
		elif n3.name.begins_with("Kit_junk_pile") and not str(n3.name).ends_with("_1"):
			id = "DUMP-PROP-SCRAPPILE"
		if where.has(id):
			var box: AABB = _bounds(n3)
			(where[id] as Array).append([n3.global_position, box.size.y, maxf(box.size.x, box.size.z), box.position.y])
	var trees: Array[Vector3] = []
	for node: Node in zone.find_children("*", "MultiMeshInstance3D", true, false):
		var field: MultiMeshInstance3D = node as MultiMeshInstance3D
		var paths: PackedStringArray = _material_textures(field.material_override)
		if field.multimesh != null and field.multimesh.mesh != null:
			for s: int in field.multimesh.mesh.get_surface_count():
				paths.append_array(_material_textures(field.multimesh.mesh.surface_get_material(s)))
		var birch: bool = false
		var tree: bool = false
		for path: String in paths:
			birch = birch or path.get_file().get_basename() == "DUMP-TREE-BIRCH"
			tree = tree or path.get_file().get_basename().begins_with("DUMP-TREE-")
		if field.multimesh == null or field.multimesh.mesh == null or not tree:
			continue
		var mesh_box: AABB = field.multimesh.mesh.get_aabb()
		for i: int in field.multimesh.instance_count:
			var t: Transform3D = field.global_transform * field.multimesh.get_instance_transform(i)
			var h: float = mesh_box.size.y * t.basis.get_scale().y
			trees.append(t.origin)
			if birch:
				(where["DUMP-TREE-BIRCH"] as Array).append([t.origin, h, mesh_box.size.x * t.basis.get_scale().x, t.origin.y + mesh_box.position.y * t.basis.get_scale().y])
	for id: String in DUMP_PIECES:
		var copies: Array = where[id] as Array
		print("dec27_shots: %s stands in %d places" % [id, copies.size()])
		var best: Array = []
		var best_spot: Vector3 = Vector3.ZERO
		var best_cost: float = INF
		for copy: Variant in copies:
			var at: Vector3 = (copy as Array)[0] as Vector3
			var h: float = float((copy as Array)[1])
			var spot: Vector3 = _stand_near(builder, at, maxf(1.6, h * 0.45))
			if spot == Vector3.INF:
				continue
			var crowd: int = 0
			for other: Vector3 in trees:
				if other.distance_to(at) > 0.2 and Vector2(other.x - at.x, other.z - at.z).length() < 7.0:
					crowd += 1
			var cost: float = float(crowd) * 30.0 + spot.distance_to(at) * 3.0 + absf(spot.x - at.x) * 2.0 + start.distance_to(spot) * 0.05 - (4.0 if spot.z > at.z else 0.0)
			if cost < best_cost:
				best_cost = cost
				best = copy as Array
				best_spot = spot
		if best.is_empty():
			print("dec27_shots: %s: nowhere to stand near any copy" % id)
			continue
		var at: Vector3 = best[0] as Vector3
		var ground: float = float(builder.call("height_at", at)) if builder.has_method("height_at") else 0.0
		print("dec27_shots: %s at %s: drawn %.2f m wide, %.2f m tall, lowest point %.2f, ground under it %.2f, hero at %s (%.1f m away)" % [id, str(at.snapped(Vector3.ONE * 0.01)),
			float(best[2]), float(best[1]), float(best[3]), ground, str(best_spot.snapped(Vector3.ONE * 0.01)), best_spot.distance_to(at)])
		_stand(zone, best_spot)
		await _seconds(2.5)
		_quiet(zone)
		await _settle(6)
		var name: String = "dump_%s" % id.trim_prefix("DUMP-").to_lower().replace("-", "_")
		_save(name)
		var near: Camera3D = Camera3D.new()
		near.fov = zone._camera.fov
		near.far = 400.0
		zone.add_child(near)
		var h: float = float(best[1])
		var away: Vector3 = best_spot - at
		away.y = 0.0
		away = away.normalized() if away.length() > 0.1 else Vector3(0, 0, 1)
		var mid: Vector3 = at + Vector3(0.0, h * 0.45, 0.0)
		near.global_position = mid + away * maxf(3.2, h * 1.5) + Vector3(0.0, h * 0.25 + 0.6, 0.0)
		near.look_at(mid, Vector3.UP)
		near.make_current()
		await _settle(24)
		_save(name + "_closeup")
		zone._camera.make_current()
		near.queue_free()
		await _settle(4)
	await _leave(zone)


func _bounds(node: Node3D) -> AABB:
	var box: AABB = AABB(node.global_position, Vector3.ZERO)
	var first: bool = true
	var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
	if node is MeshInstance3D:
		meshes.append(node)
	for item: Node in meshes:
		var mesh: MeshInstance3D = item as MeshInstance3D
		if mesh.mesh == null or str(mesh.name).to_lower().contains("shadow"):
			continue
		var part: AABB = mesh.global_transform * mesh.get_aabb()
		box = part if first else box.merge(part)
		first = false
	return box


func _material_textures(m: Material) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if m is BaseMaterial3D and (m as BaseMaterial3D).albedo_texture != null:
		found.append((m as BaseMaterial3D).albedo_texture.resource_path)
	elif m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		for uniform: Dictionary in (m as ShaderMaterial).shader.get_shader_uniform_list():
			var value: Variant = (m as ShaderMaterial).get_shader_parameter(str(uniform["name"]))
			if value is Texture2D:
				found.append((value as Texture2D).resource_path)
	return found


## The nearest ground the hero can stand on, `from` metres or more from `at`, looking first to the south (the camera's side).
func _stand_near(builder: Object, at: Vector3, from: float) -> Vector3:
	if builder == null or not builder.has_method("is_walkable"):
		return Vector3.INF
	var r: float = from
	while r < 60.0:
		for step: int in range(0, 13):
			for side: int in [1, -1]:
				var a: float = PI * 0.5 + float(side) * float(step) * PI / 12.0
				var spot: Vector3 = at + Vector3(cos(a), 0.0, sin(a)) * r
				if bool(builder.call("is_walkable", spot)):
					return spot
		r += 0.5 if r < 6.0 else 2.0
	return Vector3.INF
