class_name DebugMeshProbe
extends Node
## Dec 6 (Part B): no debug or editor-only shape is visible in any area. The owner found pale green double cones floating on the
## Gainlands' islands (an old "energy crystal" decoration that read as an editor gizmo left in the game). The probe loads the
## opening forest, Crosspath, the four zones and the Capital (the zones and the Capital again once they are freed), and looks
## at everything that draws in the world:
## - a floating double cone (two cones tip to tip or base to base: the shape of the removed crystals and of an engine gizmo);
## - a mesh surface with no material at all (the engine draws it plain white: a forgotten stand-in);
## - a flat unshaded mesh in a pure debug colour (magenta, pure red / green / blue / yellow / cyan);
## - a node, or a parent of it, named like a debug aid (debug, gizmo, placeholder, waypoint, editor only, dev only, helper),
##   in the group "debug" / "editor_only" or carrying the meta `debug` / `editor_only`;
## - a 3D label whose text is a debug note (debug, todo, placeholder, a bare coordinate);
## - the engine's own debug drawing left on (collision shapes, paths, navigation, a debug draw mode on the viewport).
## `scan(scene)` is the rule itself (the tests call it on a built zone and on a rebuilt crystal). Headless, under the save guard:
##   bash tools/run_debug_mesh_probe.sh      (DEBUG_MESH_AREAS=beefcake,town to limit it)     Report: _screenshots/debug_mesh_probe/report.md

const OUT_DIR: String = "res://_screenshots/debug_mesh_probe/"
const TAG: String = "debug_mesh_probe"
const AREAS: Array[String] = ["forest", "town", "beefcake", "necrocrat", "gourmand", "refusemancer", "final"]
const NAME_WORDS: Array[String] = ["debug", "gizmo", "placeholder", "waypoint", "editoronly", "editor_only", "devonly", "dev_only", "helper"]
const GROUPS: Array[StringName] = [&"debug", &"editor_only"]
const DEBUG_COLORS: Array[Color] = [Color(1, 0, 1), Color(1, 0, 0), Color(0, 1, 0), Color(0, 0, 1), Color(1, 1, 0), Color(0, 1, 1)]

var driver: UiDriver
var _rows: PackedStringArray = []
var _failures: PackedStringArray = []


# ---- the rule -------------------------------------------------------------------------------------------------------------------


## Every debug or editor-only shape that draws under `scene`, one line each (empty = clean).
static func scan(scene: Node) -> PackedStringArray:
	var found: PackedStringArray = []
	var cones_by_parent: Dictionary = {}
	var open: Array[Node] = [scene]
	while not open.is_empty():
		var node: Node = open.pop_back()
		for child: Node in node.get_children():
			open.append(child)
		var visual: Node3D = node as Node3D
		if visual == null or not (node is VisualInstance3D) or not visual.is_visible_in_tree():
			continue
		if node is Light3D or node is Decal or node is ReflectionProbe or node is FogVolume or node is GPUParticlesCollision3D or node is GPUParticlesAttractor3D:
			continue
		var where: String = "%s at %s" % [str(scene.get_path_to(node)), str(visual.global_position.snapped(Vector3(0.1, 0.1, 0.1)))]
		var named: String = _debug_name(scene, node)
		if not named.is_empty():
			found.append("named like a debug aid (%s): %s" % [named, where])
		var label: Label3D = node as Label3D
		if label != null and _debug_text(label.text):
			found.append("a 3D label with a debug note (\"%s\"): %s" % [label.text.left(40), where])
		var instance: MeshInstance3D = node as MeshInstance3D
		if instance == null or instance.mesh == null:
			continue
		for surface: int in range(instance.mesh.get_surface_count()):
			var material: Material = instance.get_active_material(surface)
			if material == null:
				found.append("a mesh surface with no material (drawn plain white): %s" % where)
				break
			var standard: BaseMaterial3D = material as BaseMaterial3D
			if standard != null and standard.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and standard.albedo_texture == null and _debug_color(standard.albedo_color):
				found.append("a flat mesh in a pure debug colour (%s): %s" % [standard.albedo_color.to_html(false), where])
				break
		if is_cone(instance.mesh):
			var parent: Node = instance.get_parent()
			if not cones_by_parent.has(parent):
				cones_by_parent[parent] = []
			(cones_by_parent[parent] as Array).append(instance)
	for parent: Node in cones_by_parent.keys():
		var cones: Array = cones_by_parent[parent] as Array
		for first: int in range(cones.size()):
			for second: int in range(first + 1, cones.size()):
				if is_double_cone(cones[first] as MeshInstance3D, cones[second] as MeshInstance3D):
					var at: Vector3 = ((cones[first] as MeshInstance3D).global_position + (cones[second] as MeshInstance3D).global_position) * 0.5
					found.append("a floating double cone (a diamond gizmo): %s at %s" % [str(scene.get_path_to(parent)), str(at.snapped(Vector3(0.1, 0.1, 0.1)))])
	return found


## The engine's own debug drawing that is switched on, one line each.
static func engine_debug(tree: SceneTree) -> PackedStringArray:
	var found: PackedStringArray = []
	if tree.debug_collisions_hint:
		found.append("collision shapes are drawn (debug_collisions_hint)")
	if tree.debug_paths_hint:
		found.append("paths are drawn (debug_paths_hint)")
	if tree.debug_navigation_hint:
		found.append("navigation is drawn (debug_navigation_hint)")
	if tree.root.debug_draw != Viewport.DEBUG_DRAW_DISABLED:
		found.append("the viewport is in a debug draw mode (%d)" % tree.root.debug_draw)
	return found


## A cone: a cylinder mesh that comes to a point at one end.
static func is_cone(mesh: Mesh) -> bool:
	var cylinder: CylinderMesh = mesh as CylinderMesh
	if cylinder == null:
		return false
	return (cylinder.top_radius <= 0.001) != (cylinder.bottom_radius <= 0.001)


## Two cones of one parent on one axis, pointing opposite ways and touching: a diamond.
static func is_double_cone(a: MeshInstance3D, b: MeshInstance3D) -> bool:
	var up_a: Vector3 = _tip_direction(a)
	var up_b: Vector3 = _tip_direction(b)
	if up_a.dot(up_b) > -0.9:
		return false
	var between: Vector3 = b.global_position - a.global_position
	var reach: float = ((a.mesh as CylinderMesh).height * a.global_basis.get_scale().y + (b.mesh as CylinderMesh).height * b.global_basis.get_scale().y) * 0.5
	if between.length() > reach * 1.25 + 0.01:
		return false
	# on one axis: the line between them runs along the cones
	return between.length() < 0.01 or absf(between.normalized().dot(up_a)) > 0.9


## The way a cone's point faces in the world.
static func _tip_direction(cone: MeshInstance3D) -> Vector3:
	var up: Vector3 = cone.global_basis.y.normalized()
	return up if (cone.mesh as CylinderMesh).top_radius <= 0.001 else -up


static func _debug_color(color: Color) -> bool:
	for debug: Color in DEBUG_COLORS:
		if absf(color.r - debug.r) < 0.004 and absf(color.g - debug.g) < 0.004 and absf(color.b - debug.b) < 0.004:
			return true
	return false


static func _debug_text(text: String) -> bool:
	var lower: String = text.to_lower().strip_edges()
	for word: String in ["debug", "todo", "placeholder", "fixme"]:
		if lower.contains(word):
			return true
	# a bare coordinate, "(12.5, 3.0)" or "12, -4, 7"
	var bare: String = lower.replace("(", "").replace(")", "").replace(" ", "")
	if bare.contains(",") and bare.replace(",", "").replace(".", "").replace("-", "").is_valid_int():
		return true
	return false


## The debug word in the name of `node` or of a parent up to `scene`, the group or the meta that marks it; "" when none.
static func _debug_name(scene: Node, node: Node) -> String:
	var at: Node = node
	while at != null and at != scene:
		var lower: String = str(at.name).to_snake_case()
		for word: String in NAME_WORDS:
			if ("_%s_" % lower).contains("_%s_" % word) or lower.replace("_", "").begins_with(word.replace("_", "")):
				return "\"%s\"" % at.name
		for group: StringName in GROUPS:
			if at.is_in_group(group):
				return "group %s" % group
		if bool(at.get_meta(&"debug", false)) or bool(at.get_meta(&"editor_only", false)):
			return "meta on %s" % at.name
		at = at.get_parent()
	return ""


# ---- the run --------------------------------------------------------------------------------------------------------------------


func run() -> void:
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.flags[QuestDefinitions.LEGACY_FLAG] = true
	driver = UiDriver.new(get_tree())
	await driver.frames(5)
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var wanted: String = OS.get_environment("DEBUG_MESH_AREAS")
	if wanted.is_empty() or wanted.split(",").has("forest"):
		await _area("forest", "as the game starts")
	for zone_id: String in Gatekeepers.IDS:
		Session.set_flag(CorruptedNpcs.unlock_flag(zone_id))
	Session.set_flag(CapitalZone.FLAG_GATE_OPEN)
	Session.set_flag(CapitalZone.FLAG_INSIDE)
	Session.set_flag(CapitalZone.FLAG_HUB_KNOWN)
	for area: String in AREAS:
		if area != "forest" and (wanted.is_empty() or wanted.split(",").has(area)):
			await _area(area, "before it is freed" if area != "town" else "mid game")
	if OS.get_environment("DEBUG_MESH_FREED") != "0":
		for zone_id: String in Gatekeepers.IDS:
			Session.complete_zone(zone_id)
		for area: String in AREAS:
			if area != "forest" and (wanted.is_empty() or wanted.split(",").has(area)):
				await _area(area, "freed" if area != "town" else "late game")
	var report: FileAccess = FileAccess.open(OUT_DIR + "report.md", FileAccess.WRITE)
	if report != null:
		report.store_string("# Debug-mesh probe\n\nEverything that draws in each area, checked for debug and editor-only shapes (tools/debug_mesh_probe.gd).\n\n| Area | State | Things that draw | Meshes | Cones | Problems |\n|---|---|---:|---:|---:|---:|\n%s\n\n%s\n" % ["\n".join(_rows), ("## Problems\n\n- " + "\n- ".join(_failures)) if not _failures.is_empty() else "No problems."])
		report.close()
	print("%s: %s - %d area states, %d problems" % [TAG, "OK" if _failures.is_empty() else "FAILED", _rows.size(), _failures.size()])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _area(area: String, state: String) -> void:
	var previous: Node = get_tree().current_scene
	match area:
		"forest":
			SceneManager.go_to_start_area()
		"town":
			SceneManager.go_to_town()
		_:
			Session.enter_zone(area)
	var scene: Node = await _wait_for_world(previous)
	if scene == null:
		_fail("%s (%s): the scene did not load" % [area, state])
		return
	await driver.seconds(3.0)
	var counts: Array[int] = [0, 0, 0]
	for node: Node in scene.find_children("*", "VisualInstance3D", true, false):
		if not (node as Node3D).is_visible_in_tree():
			continue
		counts[0] += 1
		var instance: MeshInstance3D = node as MeshInstance3D
		if instance != null and instance.mesh != null:
			counts[1] += 1
			if is_cone(instance.mesh):
				counts[2] += 1
	var problems: PackedStringArray = scan(scene)
	problems.append_array(engine_debug(get_tree()))
	_rows.append("| %s | %s | %d | %d | %d | %d |" % [area, state, counts[0], counts[1], counts[2], problems.size()])
	print("%s: %s  %s (%s): %d things that draw, %d meshes, %d cones, %d problems" % [TAG, "ok   " if problems.is_empty() else "FAIL ", area, state, counts[0], counts[1], counts[2], problems.size()])
	for problem: String in problems:
		_fail("%s (%s): %s" % [area, state, problem])


func _fail(message: String) -> void:
	_failures.append(message)
	print("%s: FAIL  %s" % [TAG, message])


func _wait_for_world(previous: Node) -> Node:
	var started: int = Time.get_ticks_msec()
	await driver.frames(10)
	while Time.get_ticks_msec() - started < 90000:
		var scene: Node = get_tree().current_scene
		if scene != null and scene != previous and not SceneManager.busy and scene.get("player") != null:
			return scene
		await driver.frames(5)
	return null
