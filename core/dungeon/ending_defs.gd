class_name EndingDefs
extends RefCounted
## The ending sequence after Primm falls (Brief 10, Part E): the facade crumbles, the rifts close and the four Paths reunite; the theme
## is that Primm demanded ONE way for everyone and his fall frees the Paths to MIX again (different Paths working together is what made the
## kingdom strong). Then placeholder credits, the postgame announcement and a return to the (changed) Capital. All text is in the Capital's
## story file under `ending.*`; `fx` names a visual the `EndingScreen` plays on that beat.

## [{n, fx}] in order (the numbers are story keys, not positions: beats 8-10 were added by Story v2). The text of beat N is the story key `ending.beat.N` and its heading `ending.beat.N.title`.
const BEATS: Array[Dictionary] = [
	{"n": 1, "fx": "crumble"},
	{"n": 8, "fx": "throne"},
	{"n": 2, "fx": "facade"},
	{"n": 3, "fx": "rifts"},
	{"n": 9, "fx": "primm_sees"},
	{"n": 4, "fx": "wrinkles"},
	# Dec 16 (Part C4, the owner): beat 5 "The Paths Meet" and the full-screen picture that opened it are gone (they told File Complete's
	# news before it); its one unique line (the leaders meet again) opens File Complete, which also took its music and its four icons.
	{"n": 10, "fx": "stamp"},
	{"n": 6, "fx": "unite"},
	{"n": 7, "fx": "dove"},
]

## The postgame announcement's story keys (`ending.postgame.title`, `.body`, `.line.1`, `.line.2`, `.line.3`).
const POSTGAME_LINES: int = 3
## How many credits lines the story file has (`ending.credits.1` ...).
const CREDITS_LINES: int = 12
## The Path icons shown in the reunion: [icon, tint] for Beefcake, Gourmand, Refusemancer, Necrocrat.
## The official colour of PATH_ICONS[index]'s Path (PathPalette; Fable Nov 19, Part 3).
static func path_color(index: int) -> Color:
	return PathPalette.of_id(str(PATH_ICONS[clampi(index, 0, PATH_ICONS.size() - 1)].get("path", "colorless")))


const PATH_ICONS: Array[Dictionary] = [
	# Fable Nov 14 (Part 4): "art" is the canonical Path icon (PathIcons), drawn in its own colours wherever it exists; "icon" (the old
	# silhouettes: a viking head, a tree face, a stamp) is only the fallback when the icon art is missing. "color" tints glows and gems.
	{"icon": "delapouite/biceps", "art": "ICON-ENERGY-B", "path": "beefcake"},
	{"icon": "delapouite/chef-toque", "art": "ICON-ENERGY-G", "path": "gourmand"},
	{"icon": "lorc/recycle", "art": "ICON-ENERGY-R", "path": "refusemancer"},
	{"icon": "lorc/skull-crack", "art": "ICON-ENERGY-N", "path": "necrocrat"},
]


## Dec 31 (Part A5, the owner): a beat whose words are longer than the narration box is read in pages. Beat number -> how many of
## its lines each page holds, in order (the lines keep their story keys). File Complete: the leaders meet and Agnes stamps the file
## (the picture's moment), then Maren's welcome and the look for Elowen.
const PAGE_LINES: Dictionary = {10: [2, 3]}


## The lines of beat `n` as pages (one page holding every line when the beat is not split; lines past the listed counts join the last page).
static func pages(n: int, lines: Array[String]) -> Array[PackedStringArray]:
	var result: Array[PackedStringArray] = []
	var counts: Array = PAGE_LINES.get(n, []) as Array
	var at: int = 0
	for count: Variant in counts:
		if at >= lines.size():
			break
		result.append(PackedStringArray(lines.slice(at, at + int(count))))
		at += int(count)
	if at < lines.size():
		if result.is_empty() or counts.is_empty():
			result.append(PackedStringArray(lines.slice(at)))
		else:
			var last: PackedStringArray = result[result.size() - 1]
			last.append_array(PackedStringArray(lines.slice(at)))
			result[result.size() - 1] = last
	if result.is_empty():
		result.append(PackedStringArray())
	return result


static func beat_key(n: int) -> String:
	return "ending.beat.%d" % n


static func beat_title_key(n: int) -> String:
	return "ending.beat.%d.title" % n
