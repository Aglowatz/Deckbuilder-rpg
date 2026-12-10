extends GutTest
## Dec 9 night (Part E, the polish audit against docs/design/ui_style_guide.md): goods a shop does not sell yet say so in words and say
## when they arrive (never "???"), and a rule the player must read is not written in the caption grey.


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)


func _labels(screen: Node) -> Array[String]:
	var texts: Array[String] = []
	for label: Node in screen.find_children("*", "Label", true, false):
		if (label as Label).is_visible_in_tree():
			texts.append((label as Label).text)
	return texts


func test_tillys_locked_supplies_say_not_in_stock_and_when() -> void:
	var screen: ItemVendorScreen = ItemVendorScreen.new()
	add_child_autofree(screen)
	await wait_frames(3)
	var texts: Array[String] = _labels(screen)
	assert_does_not_have(texts, "???", "no mystery tile at Tilly's")
	assert_has(texts, ItemVendorScreen.LOCKED_TITLE, "a new player's stall has supplies not in stock yet")
	var said_when: int = 0
	for tile: Node in screen.find_children("*", "PanelContainer", true, false):
		if not tile.has_meta("teaser"):
			continue
		var text: Label = tile.find_child("ItemText", true, false) as Label
		assert_not_null(text)
		if text != null and text.text == str(tile.get_meta("teaser")) and not text.text.is_empty():
			said_when += 1
	assert_gt(said_when, 0, "the tile itself says when the supply arrives (it was only in the hover)")


func test_threadwells_locked_hats_say_not_for_sale_yet() -> void:
	var screen: TailorScreen = TailorScreen.new()
	add_child_autofree(screen)
	await wait_frames(3)
	var texts: Array[String] = _labels(screen)
	assert_does_not_have(texts, "???", "no mystery tile at Threadwell's")
	assert_has(texts, TailorScreen.LOCKED_TITLE)


func test_the_travel_map_names_what_is_missing_and_shows_its_rule() -> void:
	var story: StoryText = StoryText.shared()
	assert_ne(story.text("travel.locked.name"), "???")
	assert_false(story.text("travel.locked.blurb").begins_with(story.text("travel.locked.name")), "the row does not say it twice")
	var screen: FastTravelScreen = FastTravelScreen.new()
	screen.here = FastTravel.TOWN
	add_child_autofree(screen)
	await wait_frames(3)
	assert_does_not_have(_labels(screen), "???")
	var warning: Label = screen.find_child("TravelWarning", true, false) as Label
	assert_not_null(warning, "the rule under the list")
	if warning != null:
		assert_ne(warning.theme_type_variation, &"MutedLabel", "a rule is not in the caption grey")
		assert_gte(warning.get_theme_font_size("font_size"), 18, "nor under the smallest body size")
