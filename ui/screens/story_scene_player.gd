class_name StoryScenePlayer
extends RefCounted
## Plays a `StoryScenes` scene in a dialogue box, one speaker after another, then calls `then`. Sets the scene's flags (`once_flag`,
## `sets`) when the last box closes, and saves.
## Overnight Oct 30-31 (mid-game critic #8): a scene seen before (`scene_seen_<id>`) can be skipped with Esc; the rest of its boxes are
## passed over but every flag it sets is still set.
## Overnight Oct 31 - Nov 1 (the designer's answer 9): a FIRST viewing can be skipped too, after a confirm (`DialogueBox.ask_skip`).

static var _skipping: bool = false
## Dec 17 (Part B): set on the dialogue box from a scene's first box to its last (between two boxes too), so a screen that must
## wait for the scene (the dungeon map's prize) can ask.
const PLAYING: StringName = &"scene_playing"


static func play(dialogue: DialogueBox, id: String, then: Callable = Callable()) -> void:
	var steps: Array[Dictionary] = StoryScenes.steps(id)
	if dialogue == null or steps.is_empty():
		_finish(id, then)
		return
	GameLog.info("story", "scene %s" % id)
	_skipping = false
	dialogue.set_meta(PLAYING, id)
	dialogue.skip_needs_confirm = not Session.flag(seen_flag(id))
	dialogue.skip_callback = func() -> void:
		_skipping = true
		dialogue.close_now()
	_show_backdrop(dialogue, id)
	_play_step(dialogue, id, steps, 0, then)


## Art import Oct 29: a scene with a painted still (`StoryStills.scene_backdrop`) plays its boxes over the picture, which sits just under
## the dialogue box and fades out when the scene ends.
static func _show_backdrop(dialogue: DialogueBox, id: String) -> void:
	var still: StillBackdrop = StillBackdrop.make(StoryStills.scene_backdrop(id), false)
	var parent: Node = dialogue.get_parent()
	if still == null or parent == null:
		return
	parent.add_child(still)
	parent.move_child(still, dialogue.get_index())
	still.z_index = dialogue.z_index
	still.fade_in()
	dialogue.set_meta("still_backdrop", still)


static func _hide_backdrop(dialogue: DialogueBox) -> void:
	if dialogue == null or not is_instance_valid(dialogue) or not dialogue.has_meta("still_backdrop"):
		return
	var still: Variant = dialogue.get_meta("still_backdrop")
	dialogue.remove_meta("still_backdrop")
	if is_instance_valid(still):
		(still as StillBackdrop).fade_out_and_free()


static func _play_step(dialogue: DialogueBox, id: String, steps: Array[Dictionary], index: int, then: Callable) -> void:
	if index >= steps.size() or not is_instance_valid(dialogue):
		if is_instance_valid(dialogue):
			dialogue.skip_callback = Callable()
			dialogue.skip_needs_confirm = false
			dialogue.remove_meta(PLAYING)
		_hide_backdrop(dialogue)
		_finish(id, then)
		return
	var step: Dictionary = steps[index]
	var speaker_id: String = str(step["speaker_id"])
	if _skipping and speaker_id != StoryScenes.SET_FLAGS:
		_play_step(dialogue, id, steps, index + 1, then)
		return
	if speaker_id == StoryScenes.SET_FLAGS:
		for flag: String in step["lines"] as Array[String]:
			Session.set_flag(StringName(flag))
		_play_step(dialogue, id, steps, index + 1, then)
		return
	dialogue.start(label_for(speaker_id), step["lines"] as Array[String], speaker_id)
	dialogue.finished.connect(func() -> void: _play_step(dialogue, id, steps, index + 1, then), CONNECT_ONE_SHOT)


## The name plate: the Rescuer goes by `{rescuer}` (her name only once Plume has said it); everyone else by their list name.
static func label_for(speaker_id: String) -> String:
	if speaker_id == StoryScenes.RESCUER_ID:
		return RoyalFamily.fill("{rescuer}")
	return ""


static func seen_flag(id: String) -> StringName:
	return StringName("scene_seen_%s" % id)


static func _finish(id: String, then: Callable) -> void:
	_skipping = false
	Session.set_flag(seen_flag(id))
	for flag: String in StoryScenes.flags_set(id):
		Session.set_flag(StringName(flag))
	if not StoryScenes.flags_set(id).is_empty():
		Session.save_game()
	if then.is_valid():
		then.call()
