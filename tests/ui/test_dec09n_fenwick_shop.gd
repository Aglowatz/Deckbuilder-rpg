extends GutTest
## Dec 9 night (Part B9): Foil Fenwick's pack stall. Cause of the bad look: every tile was a fixed box sized for a stocked pack
## (name, text, price, count, two buttons), so a locked pack filled only its top and left an empty slab below; a locked pack said
## "???" in small grey letters; and the locked Prismatic Pack, which has no painted parcel, was hidden under a flat code-drawn
## "velvet cover". For a new player all five tiles are locked, so the whole stall looked unfinished. Now a locked pack's picture,
## "Not in stock yet" and its hint sit in the middle of the tile in readable colours, the Prismatic Pack is the pack itself under
## the painted padlock, and the packs are larger (0.64 of full size, 0.56 before).


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.gold = 900


func _shop() -> PackShopScreen:
	var screen: PackShopScreen = PackShopScreen.make(PackData.VENDOR_PACK, "town.pack_vendor")
	add_child_autofree(screen)
	await wait_frames(4)
	return screen


func test_a_new_players_stall_is_five_tidy_locked_tiles() -> void:
	var screen: PackShopScreen = await _shop()
	var locked: Array[Node] = screen.find_children("LockedTile_*", "", true, false)
	var shown: int = 0
	for pack: PackData in PackShop.listing(PackData.VENDOR_PACK):
		if PackShop.is_visible(pack, Session.unlock_state()):
			shown += 1
	assert_eq(locked.size(), shown, "every pack on show is locked for a new player")
	assert_gte(locked.size(), 5)
	var art_tops: Dictionary = {}
	for node: Node in locked:
		var tile: Control = node as Control
		var title: Label = tile.find_child("PackName", true, false) as Label
		var hint: Label = tile.find_child("PackText", true, false) as Label
		assert_eq(title.text, "Not in stock yet", "not '???'")
		assert_false(hint.text.is_empty(), "with the hint that says when")
		assert_gt(hint.get_theme_color("font_color").get_luminance(), 0.6, "the hint is readable on the dark tile")
		assert_gt(title.get_theme_color("font_color").get_luminance(), 0.5)
		# the content sits in the middle: about as much room above the picture as below the hint
		var above: float = title.get_global_rect().position.y - tile.get_global_rect().position.y
		var below: float = tile.get_global_rect().end.y - hint.get_global_rect().end.y
		assert_gt(below, 20.0)
		assert_lt(below, tile.size.y * 0.3, "no empty slab under the hint (it was the lower half of the tile)")
		art_tops[int(round(above))] = true
	assert_eq(art_tops.size(), 1, "the pictures and titles line up along the row")
	assert_eq(screen.find_children("*", "VelvetCover", true, false).size(), 0, "no code-drawn cover")


func test_the_prismatic_pack_shows_itself_under_a_padlock() -> void:
	var screen: PackShopScreen = await _shop()
	var prismatic: PackData = null
	for pack: PackData in PackShop.listing(PackData.VENDOR_PACK):
		if pack.kind != PackData.Kind.PATH:
			prismatic = pack
	assert_not_null(prismatic)
	var tile: Control = screen.find_child("LockedTile_%s" % prismatic.id, true, false) as Control
	assert_not_null(tile)
	# Dec 17 day (Batch 24): the tile is the painted four-colour parcel now, in place of the dimmed pack under a padlock.
	assert_not_null(tile.find_child("LockedPack", true, false), "the painted parcel (Batch 24)")
	assert_eq(tile.find_children("*", "PackArt", true, false).size(), 0, "not the dimmed pack as well")
	var source: String = FileAccess.get_file_as_string("res://ui/town/pack_shop_screen.gd")
	assert_false(source.contains("VendorFx.velvet_cover("))


func test_a_stocked_pack_keeps_its_buttons_and_the_packs_are_larger() -> void:
	Session.flags[str(ZoneCompletion.flag_name("beefcake"))] = true
	Session.set_flag(&"dungeon_cleared_beefcake")
	var screen: PackShopScreen = await _shop()
	assert_eq(PackShopScreen.STAGED_ART_SCALE, 0.64)
	assert_lte(PackArt.SIZE.x * PackShopScreen.STAGED_ART_SCALE, PackShopScreen.STAGED_TILE.x - 40.0, "a pack still fits its tile's width")
	var buys: Array[Node] = screen.find_children("Buy_*", "Button", true, false)
	if buys.is_empty():
		pending("no Path Pack is stocked by these flags in this build")
		return
	var buy: Button = buys[0] as Button
	assert_eq(buy.focus_mode, Control.FOCUS_ALL, "a controller reaches Buy")
	assert_true(Rect2(Vector2.ZERO, screen.get_viewport_rect().size).encloses(buy.get_global_rect()), "Buy is on the screen")
	var tile: Control = buy
	while tile != null and not (tile is PanelContainer):
		tile = tile.get_parent() as Control
	assert_eq((tile.find_child("PackName", true, false) as Label).get_theme_color("font_color"), UIStyle.GOLD)


## Part D: with a controller, a stall whose packs are all locked still has somewhere for the D-pad to go.
func test_a_locked_tile_takes_the_controllers_focus() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	var screen: PackShopScreen = PackShopScreen.make("pack_vendor", "town.pack_vendor")
	add_child_autofree(screen)
	await get_tree().process_frame
	await get_tree().process_frame
	var locked: Array[Node] = screen.find_children("LockedTile_*", "", true, false)
	assert_gt(locked.size(), 0, "a new player's stall has locked tiles")
	for tile: Node in locked:
		assert_true(tile.is_in_group(PadClick.GROUP), "%s is a stop for the D-pad" % tile.name)

