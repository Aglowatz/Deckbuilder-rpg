extends RefCounted
## Dec 31 (Part E): which rules do the early fights use, and is each one taught? For every fight of the cave, of Crosspath (the
## errand fights, the gatekeepers) and of the four Path zones' roads, the enemy deck's keywords, card kinds and glossary words are
## listed with the number of fights that field them and the tip (or tooltip) that explains them. Headless:
##   bash tools/run_dec31_untaught_check.sh   (launcher: tools/dec31_untaught_check.gd)
## Output: docs/design/first_zone_rules_dec31.md and "untaught:" lines.

const OUT: String = "res://docs/design/first_zone_rules_dec31.md"
## Glossary words a card's text can use, and the battle tip that explains each the first time it comes up ("" = only the tooltip).
const WORD_TIPS: Dictionary = {
	"Trap": "enemy_traps_set / enemy_trap", "Sacrifice": "sacrifice", "Exhaust": "exhaust", "Reinstate": "reinstate", "Plate": "plate",
	"Eat Garbage": "eat_garbage", "Any number": "amount", "Just Arrived": "attack",
	"Shred": "shred", "Send back": "send_back", "Brawl": "brawl", "Peek": "peek", "Processing": "processing", "Buff": "buff",
	"Bury": "", "Overexert": "", "Look at a hand": "", "Activate": "",
}


func run() -> bool:
	var content: ContentSet = ContentLibrary.load_all()
	var specs: Array[EncounterSpec] = []
	for spec: EncounterSpec in EncounterCatalog.all(content):
		if spec.group == "tutorial" or spec.group == "town" or spec.group.begins_with("zone:"):
			specs.append(spec)
	var uses: Dictionary = {}  # term -> {"fights": [titles], "kind": keyword|word|card kind|resource}
	var starter: Deck = CampaignStart.starter_deck(content, Affinity.Type.BEEFCAKE)
	for spec: EncounterSpec in specs:
		var setup: PlayerSetup = spec.build_enemy(content, starter)
		if setup == null or setup.deck == null:
			continue
		var seen: Dictionary = {}
		for card: CardData in setup.deck.cards:
			if card == null or seen.has(card.id):
				continue
			seen[card.id] = true
			for keyword: Variant in card.keywords:
				_note(uses, KeywordInfo.keyword_name(int(keyword) as CardEnums.Keyword), "keyword", spec, card)
			if card.type == CardEnums.CardType.TRAP:
				_note(uses, "Trap", "card kind", spec, card)
			if card.is_tool():
				_note(uses, "Tool", "card kind", spec, card)
			if card.is_wonder():
				_note(uses, "Wonder", "card kind", spec, card)
			for word: Variant in KeywordInfo.GLOSSARY.keys():
				if str(word) in ["Turn", "Energy", "Trap"]:
					continue
				if KeywordInfo.mentions(card.rules_text, str(word)):
					_note(uses, str(word), "word", spec, card)
			for resource: String in ["Iron", "Red Tape", "Ingredient", "Garbage"]:
				if KeywordInfo.mentions(card.rules_text, resource):
					_note(uses, resource, "resource", spec, card)
			if card.rules_text.to_lower().contains("token"):
				_note(uses, "Token", "word", spec, card)
		if not spec.enemy_sources.is_empty() or not spec.player_sources.is_empty():
			_note(uses, "Rules of this fight", "rule", spec, null)
	var lines: PackedStringArray = ["# Dec 31: the rules the early fights use, and where each is taught", "",
		"Fights looked at: %d (the cave, Crosspath's fights and gatekeepers, the four zones' roads). A keyword is explained by the Keywords tip (\"hover one on a card\") and by the card's tooltip; a word with a tip is explained by that tip the first time it comes up." % specs.size(), "",
		"| Rule | Kind | Fights that field it | First fight | Example card | Taught by |", "|---|---|---:|---|---|---|"]
	var terms: Array = uses.keys()
	terms.sort_custom(func(a: Variant, b: Variant) -> bool: return (uses[a]["fights"] as Array).size() > (uses[b]["fights"] as Array).size())
	var untaught: PackedStringArray = []
	for term: Variant in terms:
		var entry: Dictionary = uses[term] as Dictionary
		var taught: String = ""
		match str(entry["kind"]):
			"keyword":
				taught = "tips: keywords (yours), enemy_keyword (their first) + tooltip"
			"resource":
				taught = "tips: resource_made, resource_use, resource_why (all four named)"
			"rule":
				taught = "tip: rules"
			"card kind":
				taught = {"Trap": "tips: trap, trap_set, enemy_traps_set, enemy_trap", "Tool": "tip: tool", "Wonder": "tip: wonder"}.get(str(term), "")
			_:
				if str(term) == "Token":
					taught = "tip: token"
				elif not str(WORD_TIPS.get(str(term), "")).is_empty():
					taught = "tip: %s" % str(WORD_TIPS[str(term)])
				else:
					taught = "tooltip only (glossary line on the card)"
					untaught.append(str(term))
		lines.append("| %s | %s | %d | %s | %s | %s |" % [str(term), str(entry["kind"]), (entry["fights"] as Array).size(), str((entry["fights"] as Array)[0]), str(entry["card"]), taught])
	var ids: Array[String] = []
	for step: Dictionary in TutorialLayer.STEPS:
		ids.append(str(step["id"]))
	for tip: Variant in WORD_TIPS.values():
		for part: String in str(tip).split(" / ", false):
			if not ids.has(part):
				untaught.append("(no tip called %s)" % part)
	lines.append("")
	lines.append("Words with only a tooltip: %s." % (", ".join(untaught) if not untaught.is_empty() else "none"))
	var file: FileAccess = FileAccess.open(OUT, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	for line: String in lines:
		print(line)
	print("untaught: %s" % ", ".join(untaught))
	return true


func _note(uses: Dictionary, term: String, kind: String, spec: EncounterSpec, card: CardData) -> void:
	if term.is_empty():
		return
	var entry: Dictionary = uses.get(term, {"fights": [], "kind": kind, "card": card.display_name if card != null else "-"}) as Dictionary
	if not (entry["fights"] as Array).has(spec.title):
		(entry["fights"] as Array).append(spec.title)
	uses[term] = entry
