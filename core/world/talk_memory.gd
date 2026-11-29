class_name TalkMemory
extends RefCounted
## Nov 28 (Part A.2, the owner's request): which NPCs have something new to say. Pure rules over the saved record (`Session.talk_heard`):
## npc key -> {"lines": [hash of each line heard], "stamp": the story progress when last talked to}.
##
## An NPC the player can talk to who has no quest wears a small "..." bubble when the player is near (`TalkBubbles`). It is bright and bobs
## while the NPC has something NEW: a line the player has not heard yet (when the scene can preview what they would say), or - when it
## cannot - never talked to, or not since the story moved on (a zone freed, Primm beaten). Once everything has been heard it is dimmed.
## Priority over one NPC: a quest to hand in, then a quest to offer (`QuestMarkers`), then the bubble - one marker per NPC.

enum State { NONE, NEW, HEARD }

## What the bubble shows for one NPC, from the quest markers first.
enum Marker { NONE, TURN_IN, OFFER, TALK_NEW, TALK_HEARD }


## The story progress a talk is remembered against: it moves when a zone is freed and when Primm falls (the times most lines change).
static func stamp(zones_freed: int, primm_defeated: bool) -> int:
	return zones_freed * 2 + (1 if primm_defeated else 0)


static func line_hash(line: String) -> int:
	return line.strip_edges().hash()


## Records that `key` said `lines` at progress `now` (the lines join what was heard before).
static func record(heard: Dictionary, key: String, lines: Array[String], now: int) -> void:
	if key == "":
		return
	var entry: Dictionary = heard.get(key, {}) as Dictionary
	var known: Array = (entry.get("lines", []) as Array).duplicate()
	for line: String in lines:
		var hashed: int = line_hash(line)
		if line.strip_edges() != "" and not known.has(hashed):
			known.append(hashed)
	heard[key] = {"lines": known, "stamp": now}


## NEW or HEARD for `key`. `preview` is what the NPC would say now (empty when the scene cannot tell): any line not heard yet is new. With
## no preview, an NPC never talked to, or not since the story moved on (`now` past the stamp), is new.
static func state(heard: Dictionary, key: String, preview: Array[String], now: int) -> State:
	if not heard.has(key):
		return State.NEW
	var entry: Dictionary = heard[key] as Dictionary
	if not preview.is_empty():
		var known: Array = entry.get("lines", []) as Array
		for line: String in preview:
			if line.strip_edges() != "" and not known.has(line_hash(line)):
				return State.NEW
		return State.HEARD
	return State.NEW if int(entry.get("stamp", -1)) < now else State.HEARD


## The one marker over an NPC: a quest to hand in, then one to offer, then the talk bubble (none for shops and services, `talkable` false).
static func marker(quest_mark: String, talkable: bool, talk_state: State) -> Marker:
	if quest_mark == QuestMarkers.MARK_TURN_IN:
		return Marker.TURN_IN
	if quest_mark == QuestMarkers.MARK_OFFER:
		return Marker.OFFER
	if quest_mark != "" or not talkable:
		return Marker.NONE
	return Marker.TALK_NEW if talk_state == State.NEW else Marker.TALK_HEARD


## A saved record read back (JSON turns the hashes into floats).
static func from_save(raw: Variant) -> Dictionary:
	var result: Dictionary = {}
	if not (raw is Dictionary):
		return result
	for key: Variant in (raw as Dictionary).keys():
		var entry: Variant = (raw as Dictionary)[key]
		if not (entry is Dictionary):
			continue
		var lines: Array = []
		for value: Variant in (entry as Dictionary).get("lines", []) as Array:
			lines.append(int(value))
		result[str(key)] = {"lines": lines, "stamp": int((entry as Dictionary).get("stamp", 0))}
	return result
