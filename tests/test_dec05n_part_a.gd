extends GutTest
## Dec 5 night, Part A: the owner's answers to "Dec 5". Farm-to-Table Chef eats its Garbage like Gym Rat (what the ability DOES is
## in the card audit, tools/card_audit/expected/two_path_b.json); the two stale smokes are retired and the pad smoke is kept.

var content: ContentSet


func before_all() -> void:
	content = ContentLibrary.load_all()


func test_farm_to_table_chef_eats_its_garbage() -> void:
	var chef: CardData = content.card("GR-01")
	assert_eq(chef.rules_text, "Exhaust, eat garbage: create an Ingredient.")
	assert_true(KeywordInfo.mentions(chef.rules_text, "Eat Garbage"), "the card's tooltip explains Eat Garbage")
	var found: bool = false
	for ability: CardAbility in chef.abilities():
		for cost: CardAbility.Cost in ability.costs:
			if cost.kind == "eat":
				found = true
			assert_ne(cost.kind, "use", "no plain 'use a Garbage' left on it")
	assert_true(found, "its ability's cost is the game's Eat (1 energy and a Garbage; the Raccoon makes the energy free)")
	assert_eq(chef.energy_value(), content.card("BR-01").energy_value(), "Gym Rat's twin costs what it cost")


func test_the_two_stale_smokes_are_retired_and_the_pad_smoke_stays() -> void:
	for gone: String in ["res://tools/town_interact_smoke.gd", "res://tools/town_interact_smoke.tscn", "res://tools/run_town_interact_smoke.sh",
			"res://tools/e2e_demo.gd", "res://tools/e2e_launcher.gd", "res://tools/e2e_launcher.tscn", "res://tools/run_e2e.sh"]:
		assert_false(FileAccess.file_exists(gone), "%s is retired" % gone)
	assert_true(FileAccess.file_exists("res://tools/run_gamepad_smoke.sh"), "the pad smoke is kept")
	var readme: String = FileAccess.get_file_as_string("res://README.md")
	assert_false(readme.contains("run_e2e") or readme.contains("town_interact"), "the read-me no longer lists them")
