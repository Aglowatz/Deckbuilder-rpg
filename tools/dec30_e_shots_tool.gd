extends RefCounted
## Dec 30 (Part E shots): the "You haven't picked a card" warning on the gatekeeper's pick and on the fight's rewards, after one
## press of E with no card picked. JPGs in docs/critic/after/ (e_*). Loaded by tools/dec30_e_shots.gd.

const OUT: String = "res://docs/critic/after/"

var root: Window
var tree: SceneTree


func _settle(frames: int) -> void:
	for i: int in frames:
		await tree.process_frame


func _save(name: String) -> void:
	var image: Image = root.get_texture().get_image()
	image.save_jpg(OUT + name + ".jpg", 0.9)
	print("dec30_e_shots: %s.jpg" % name)


func _press_e() -> void:
	for down: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_E
		key.physical_keycode = KEY_E
		key.pressed = down
		root.push_input(key)
	await _settle(20)


func run(scene_tree: SceneTree) -> void:
	tree = scene_tree
	root = scene_tree.root
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.BEEFCAKE)
	Session.toasts.visible = false
	SceneManager.busy = true
	# 1. the gatekeeper's pick (the critic's lost card: one more E after Brick's last line)
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.09, 0.08, 0.12)
	back.size = Vector2(root.size)
	root.add_child(back)
	var context: BattleContext = Session.make_npc_challenge_battle("beefcake")
	context.won = true
	Session.queue_world_pick(context)
	var popup: RewardPopup = RewardPopup.make(Session.pending_popups.pop_front() as RewardSummary)
	root.add_child(popup)
	await _settle(150)
	await _press_e()
	await _press_e()
	print("dec30_e_shots: gatekeeper pick after E: warning %s, answered %s, text '%s'" % [str(popup.no_pick.visible), str(popup.answered), popup.no_pick.text])
	_save("e_gatekeeper_pick_e_without_a_card")
	popup.queue_free()
	back.queue_free()
	await _settle(6)
	# 2. the fight's rewards (the critic's post-Primm screen that ignored E)
	var offer: RewardOffer = RewardOffer.new()
	offer.gold = 140
	offer.enemy_name = "Primm"
	offer.is_boss = false
	var won: BattleContext = Session.make_npc_challenge_battle("necrocrat")
	won.won = true
	won.town_npc_id = ""
	won.enemy_name = offer.enemy_name
	offer.cards = Session.reward_pick(won, true)
	Session.pending_reward = offer
	var screen: RewardsScreen = (load("res://scenes/rewards.tscn") as PackedScene).instantiate() as RewardsScreen
	root.add_child(screen)
	await _settle(150)
	await _press_e()
	print("dec30_e_shots: fight rewards after E: warning %s, confirmed %s" % [str(screen.no_pick.visible), str(screen._confirmed)])
	_save("e_fight_rewards_e_without_a_card")
	screen.queue_free()
	await _settle(6)
	print("dec30_e_shots: done")
