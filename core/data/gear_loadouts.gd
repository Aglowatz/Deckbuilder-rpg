class_name GearLoadouts
extends RefCounted
## Dec 10 (Part F): saved sets of equipment on the Character page. Up to `MAX` sets; each stores what is worn in all five
## equipment slots (an empty slot is stored as empty, so equipping the set empties it again) and has a name the player types.
## Items are not part of a set: they are single-use, so a saved item would mostly be gone by the time the set is put on.
## Pure data and rules: no scene tree. `GameSession` owns one, saves it ("gear_loadouts") and calls `save_game`.

const MAX: int = 5
const MAX_NAME_LENGTH: int = 12
const SLOTS: Array[EquipmentData.Slot] = [
	EquipmentData.Slot.HELM, EquipmentData.Slot.ARMOR, EquipmentData.Slot.WEAPON, EquipmentData.Slot.RELIC, EquipmentData.Slot.BOOTS,
]


class Loadout:
	extends RefCounted
	var name: String = ""
	## True once gear was saved here (a set saved with nothing worn is still a set).
	var filled: bool = false
	## Slot (int) -> equipment id; a slot without a row was empty when the set was saved.
	var pieces: Dictionary = {}

	func to_dict() -> Dictionary:
		var rows: Dictionary = {}
		for slot: Variant in pieces.keys():
			rows[str(int(slot))] = str(pieces[slot])
		return {"name": name, "filled": filled, "pieces": rows}


## What putting a set on did: the pieces now worn from it, and the names of saved pieces that could not be worn.
class Outcome:
	extends RefCounted
	var ok: bool = false
	var equipped: Array[EquipmentData] = []
	var missing: Array[String] = []

	## "Equipped "Boss kit"." or "Equipped "Boss kit". Missing: Iron Helm and Old Boots (those slots kept what they wore)."
	func line(set_name: String) -> String:
		if not ok:
			return "There is no gear saved in this slot yet."
		if missing.is_empty():
			return "Equipped \"%s\"." % set_name
		var names: String = missing[0] if missing.size() == 1 else "%s and %s" % [", ".join(missing.slice(0, missing.size() - 1)), missing[missing.size() - 1]]
		return "Equipped \"%s\". Missing: %s (%s)." % [set_name, names, "that slot kept what it wore" if missing.size() == 1 else "those slots kept what they wore"]


var sets: Array[Loadout] = []


func _init() -> void:
	for index: int in range(MAX):
		var loadout: Loadout = Loadout.new()
		loadout.name = default_name(index)
		sets.append(loadout)


static func default_name(index: int) -> String:
	return "Loadout %d" % (index + 1)


static func clean_name(raw: String, fallback: String) -> String:
	var trimmed: String = raw.strip_edges()
	if trimmed.is_empty():
		trimmed = fallback
	return trimmed.substr(0, MAX_NAME_LENGTH)


func is_valid_index(index: int) -> bool:
	return index >= 0 and index < sets.size()


func is_filled(index: int) -> bool:
	return is_valid_index(index) and sets[index].filled


func name_of(index: int) -> String:
	return sets[index].name if is_valid_index(index) else ""


## Stores what `profile` wears now in set `index` (overwriting it; the name stays).
func save_current(index: int, profile: PlayerProfile) -> bool:
	if not is_valid_index(index) or profile == null:
		return false
	var loadout: Loadout = sets[index]
	loadout.pieces.clear()
	for slot: EquipmentData.Slot in SLOTS:
		var worn: EquipmentData = profile.equipped_in(slot)
		if worn != null:
			loadout.pieces[int(slot)] = worn.id
	loadout.filled = true
	return true


func rename(index: int, new_name: String) -> bool:
	if not is_valid_index(index):
		return false
	sets[index].name = clean_name(new_name, default_name(index))
	return true


## Empties set `index` and gives it its default name back.
func clear(index: int) -> bool:
	if not is_valid_index(index):
		return false
	sets[index].pieces.clear()
	sets[index].filled = false
	sets[index].name = default_name(index)
	return true


## The saved pieces of set `index`, in slot order, as names ("Helm: Iron Helm"); an empty slot reads "Helm: empty".
## `lookup` turns an equipment id into its `EquipmentData` (null for a piece that no longer exists).
func describe(index: int, lookup: Callable) -> PackedStringArray:
	var lines: PackedStringArray = []
	if not is_filled(index):
		return lines
	for slot: EquipmentData.Slot in SLOTS:
		var id: String = str(sets[index].pieces.get(int(slot), ""))
		var piece: EquipmentData = lookup.call(id) as EquipmentData if not id.is_empty() else null
		lines.append("%s: %s" % [EquipmentData.slot_name(slot), "empty" if id.is_empty() else (piece.source_name if piece != null else id)])
	return lines


## Puts set `index` on `profile`: every saved piece the player still owns, in a slot that is open, is worn; a slot the set
## saved as empty is emptied; a saved piece that is gone or whose slot is closed is left out and named in `missing` (the
## slot then keeps what it wears now).
func apply(index: int, profile: PlayerProfile, lookup: Callable) -> Outcome:
	var outcome: Outcome = Outcome.new()
	if not is_filled(index) or profile == null:
		return outcome
	outcome.ok = true
	for slot: EquipmentData.Slot in SLOTS:
		var id: String = str(sets[index].pieces.get(int(slot), ""))
		if id.is_empty():
			profile.unequip(slot)
			continue
		var piece: EquipmentData = lookup.call(id) as EquipmentData
		if piece != null and profile.equip(piece):
			outcome.equipped.append(piece)
		else:
			outcome.missing.append(piece.source_name if piece != null else id)
	return outcome


func to_array() -> Array:
	var rows: Array = []
	for loadout: Loadout in sets:
		rows.append(loadout.to_dict())
	return rows


## A save without the key (every save before Dec 10) starts with five empty sets.
static func from_array(rows: Array) -> GearLoadouts:
	var result: GearLoadouts = GearLoadouts.new()
	for index: int in range(mini(rows.size(), MAX)):
		if not rows[index] is Dictionary:
			continue
		var row: Dictionary = rows[index] as Dictionary
		var loadout: Loadout = result.sets[index]
		loadout.name = clean_name(str(row.get("name", "")), default_name(index))
		loadout.filled = bool(row.get("filled", false))
		for key: Variant in (row.get("pieces", {}) as Dictionary).keys():
			loadout.pieces[int(str(key))] = str((row["pieces"] as Dictionary)[key])
	return result
