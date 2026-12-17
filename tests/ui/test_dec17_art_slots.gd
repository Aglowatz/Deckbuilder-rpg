extends GutTest
## Dec 17, Part E: every Batch 24 picture has its place in the game before it is painted. Nothing is imported here: each slot
## is checked both ways, "not imported" (today's look stays) and "imported" (the picture takes over, and the stand-in in code
## goes: Agnes Overdue's ghost tint and her see-through sprite).

const BATCH: String = "res://docs/art_requests/batch24.csv"


func _yes(_id: String) -> bool:
	return true


func _no(_id: String) -> bool:
	return false


func test_agnes_ghost_portrait_takes_over_and_the_tint_goes() -> void:
	assert_eq(Portraits.shown_id("NPC-AGNES", _no), "NPC-AGNES", "not imported: her portrait as it is")
	assert_true(PortraitView.is_ghost_with("NPC-AGNES", Portraits.has_ghost_art("NPC-AGNES", _no)), "with the ghost tint in code")
	assert_eq(Portraits.shown_id("NPC-AGNES", _yes), "NPC-AGNES-GHOST", "imported: the ghost portrait")
	assert_false(PortraitView.is_ghost_with("NPC-AGNES", Portraits.has_ghost_art("NPC-AGNES", _yes)), "and the tint is off")
	assert_eq(Portraits.shown_id("NPC-ELDER", _yes), "NPC-ELDER", "nobody else changes")
	# today (nothing imported yet) the real check agrees with whether the file is there
	assert_eq(PortraitView.is_ghost("NPC-AGNES"), not Portraits.has_portrait("NPC-AGNES-GHOST"))


func test_agnes_ghost_sprite_set_takes_over_and_she_is_no_longer_see_through() -> void:
	assert_eq(NpcSprites.painted_ghost("AGNES", _no), "AGNES")
	assert_eq(float(NpcSprites.ghost_style("AGNES")["alpha"]), 0.72, "not imported: 72 % in code")
	assert_eq(NpcSprites.painted_ghost("AGNES", _yes), "AGNES_GHOST")
	var style: Dictionary = NpcSprites.ghost_style("AGNES_GHOST")
	assert_eq(float(style["alpha"]), 1.0, "imported: the painting is the ghost, no see-through in code")
	assert_eq(float(style["bob"]), float(NpcSprites.ghost_style("AGNES")["bob"]), "she still floats and bobs")
	assert_eq(NpcSprites.painted_ghost("KYLE", _yes), "KYLE", "the other ghosts keep their look")
	assert_eq(float(NpcSprites.ghost_style("KYLE")["alpha"]), 0.7)
	assert_eq(NpcSprites.character_for("NPC-AGNES"), "AGNES_GHOST" if SpriteLibrary.has_character("AGNES_GHOST") else "AGNES")


func test_the_graveside_still_replaces_the_funeral_still() -> void:
	assert_eq(StoryStills.scene_backdrop("royal_funeral"), StoryStills.FUNERAL)
	assert_eq(StoryStills.newest(StoryStills.FUNERAL, _no), "STORY-FUNERAL")
	assert_eq(StoryStills.newest(StoryStills.FUNERAL, _yes), "STORY-GRAVESIDE")
	assert_eq(StoryStills.newest(StoryStills.HOME, _yes), StoryStills.HOME)
	assert_true(FileAccess.get_file_as_string("res://ui/widgets/still_backdrop.gd").contains("StoryStills.newest(id, KeyArt.has)"))
	var backdrop: StillBackdrop = StillBackdrop.make(StoryStills.FUNERAL, false)
	assert_not_null(backdrop, "the scene has a picture either way")
	if backdrop != null:
		assert_eq(backdrop.still_id, "STORY-GRAVESIDE" if KeyArt.has("STORY-GRAVESIDE") else "STORY-FUNERAL")
		backdrop.free()


func test_the_clench_throne_redo_keeps_its_id() -> void:
	assert_eq(StoryStills.CLENCH_THRONE, "STORY-CLENCH-THRONE")
	assert_true(KeyArt.has(StoryStills.CLENCH_THRONE), "the current picture is in; the redo is imported over it")


func test_the_locked_prismatic_pack_has_its_slot() -> void:
	var prismatic: PackData = null
	var path_pack: PackData = null
	for pack: PackData in PackDefinitions.all():
		if pack.kind == PackData.Kind.PRISMATIC and prismatic == null:
			prismatic = pack
		if pack.kind == PackData.Kind.PATH and path_pack == null:
			path_pack = pack
	assert_not_null(prismatic, "there is a Prismatic Pack")
	if prismatic == null:
		return
	assert_eq(PackArt.locked_id(prismatic), "UI-PACK-LOCKED-P")
	assert_true(str(PackArt.locked_id(path_pack)).begins_with("UI-PACK-LOCKED-"))
	assert_eq(PackArt.locked_id(null), "")
	var picture: TextureRect = PackArt.locked_picture(prismatic, PackArt.SIZE)
	assert_eq(picture != null, UiArt.has("UI-PACK-LOCKED-P"), "shown exactly when the art is imported")
	if picture != null:
		picture.free()


func test_old_meatloafs_painted_pair_stands_in_for_the_model_once_both_are_in() -> void:
	var kit_list: String = FileAccess.get_file_as_string("res://data/source/buffet_kit.csv")
	assert_true(kit_list.contains(BuffetProps.PAINTED_BROKEN + ","), "the Buffet kit list has the broken picture's row (import zone kit buffet reads it)")
	assert_true(kit_list.contains(BuffetProps.PAINTED_MENDED + ","), "and the mended one's")
	var golem: Node3D = BuffetProps.broken_golem(null)
	add_child_autofree(golem)
	assert_eq(bool(golem.get_meta(&"painted", false)), BuffetProps.has_painted_golem(), "the model until both pictures are imported")
	# as if both were imported: the model's parts hide, the sparks and the quest sign stay, and both looks still switch
	assert_true(BuffetProps.paint_golem(golem, true))
	assert_false((golem.get_node("Body") as Node3D).visible)
	var broken: Node3D = golem.get_node(BuffetProps.LOOK_BROKEN) as Node3D
	assert_not_null(broken.get_node_or_null("Sparks"))
	assert_true((broken.get_node("Sparks") as Node3D).visible)
	assert_not_null(golem.get_node_or_null("QuestSign"))
	BuffetProps.set_mended(golem, true)
	assert_false(broken.visible)
	assert_true((golem.get_node(BuffetProps.LOOK_MENDED) as Node3D).visible)
	BuffetProps.set_mended(golem, false)
	assert_true(broken.visible)


func test_the_wheel_crew_runner_takes_the_wheels_once_it_is_in() -> void:
	assert_eq(CapitalBuilder.wheel_runner_set("CITIZEN", _no), "CITIZEN")
	assert_eq(CapitalBuilder.wheel_runner_set("CITIZEN", _yes), "WHEEL_RUNNER")


func test_the_batch_list_has_every_row_of_the_morning() -> void:
	var text: String = FileAccess.get_file_as_string(BATCH)
	for id: String in ["NPC-AGNES-GHOST", "AGNES-SPRITE-GHOST", "STORY-GRAVESIDE", "STORY-CLENCH-THRONE", "UI-PACK-LOCKED-P", "BUFF-NPC-OLD-MEATLOAF-BROKEN",
			"BUFF-NPC-OLD-MEATLOAF-MENDED", "CAP-WHEEL-RUNNER"]:
		assert_true(text.contains("\"%s\"," % id), "%s is a row" % id)
	assert_false(text.contains("\"BUFF-NPC-OLD-MEATLOAF\","), "the Meatloaf row is two IDs now")
	assert_true(text.contains("not a giant"), "the throne redo says what changes")
	assert_true(text.contains("tight uniform"), "and how the soldiers look")
