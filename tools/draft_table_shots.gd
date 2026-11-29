extends Node
## Nov 28 (Part C.2): screenshots of the draft table's pick screens (a Classic draft pick, a dungeon "take one of three") at the window's size,
## to check that each card's place on the baize is under it.   Run: tools/draft_table_shots.sh  (1280x720 and 1920x1080)
## Saves _screenshots/draft_table/<pick|dungeon>_<w>x<h>.png. Runs under SaveGuard (test saves only).

const OUT_DIR: String = "res://_screenshots/draft_table/"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	Session.save_enabled = false
	SceneManager.show_loading_screens = false
	Session.new_game()
	Session.ensure_game()
	Session.draft = null
	Session.pending_draft_result = {}
	Session.gold = 1000
	DraftRules.reload()
	Session.set_flag(StringName(DraftChallenges.ARENA_FLAG))
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var size: Vector2i = get_window().size
	var tag: String = "%dx%d" % [size.x, size.y]
	Session.start_draft(DraftArena.CLASSIC_ID, [int(Affinity.Type.BEEFCAKE)] as Array[int])
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	var screen: DraftScreen = DraftScreen.new()
	layer.add_child(screen)
	await _settle()
	await _save("pick_" + tag)
	screen.queue_free()
	await get_tree().process_frame
	var guard: int = 0
	while Session.draft != null and Session.draft.phase == DraftState.PHASE_PICK and guard < 100:
		Session.draft_pick(guard % 3)
		guard += 1
	DraftEngine.make_dungeon_offer(Session.content, Session.draft, 2, false)
	var dungeon: DraftScreen = DraftScreen.new()
	dungeon.dungeon_mode = true
	layer.add_child(dungeon)
	await _settle()
	await _save("dungeon_" + tag)
	print("draft_table_shots: OK %s" % tag)
	get_tree().quit(0)


func _settle() -> void:
	for i: int in range(20):
		await get_tree().process_frame


func _save(shot: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUT_DIR + shot + ".png")
