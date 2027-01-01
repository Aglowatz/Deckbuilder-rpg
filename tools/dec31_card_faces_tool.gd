extends RefCounted
## Dec 31 (Part B): the game's own card faces as pictures, for the store capsules' card fan. Each card named on the command line
## is drawn by CardView (the view every screen uses) at twice its size on a clear background and saved as
## steam/_work/cards/<id>.png (600x900, with transparency). Nothing is drawn by hand: what is saved is what the game shows.

const OUT: String = "res://steam/_work/cards"
const CARD_SCALE: float = 2.0


func run(tree: SceneTree) -> bool:
	Session.ensure_game()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var ok: bool = true
	for cards_name: String in OS.get_cmdline_user_args():
		var card: CardData = null
		for found: CardData in DevActions.find_cards(cards_name, 40):
			if found.display_name.to_lower() == cards_name.to_lower():
				card = found
				break
		if card == null:
			print("card_faces: no card named %s" % cards_name)
			ok = false
			continue
		var viewport: SubViewport = SubViewport.new()
		viewport.size = Vector2i(CardView.SIZE * CARD_SCALE)
		viewport.transparent_bg = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		tree.root.add_child(viewport)
		viewport.add_child(CardView.wrapped(card, CARD_SCALE, CardView.Mode.FULL))
		for i: int in range(12):
			await tree.process_frame
		var image: Image = viewport.get_texture().get_image()
		var path: String = "%s/%s.png" % [OUT, card.id]
		image.save_png(ProjectSettings.globalize_path(path))
		print("card_faces: %s -> %s (%dx%d)" % [card.display_name, path, image.get_width(), image.get_height()])
		viewport.queue_free()
	return ok
