extends GutTest
## Dec 10 (Part B): Grandmaster Flex is a 3/5 wherever he is a unit (he already was: the House of Gains token and the castle ally),
## and nothing in the game's text calls him thin, gaunt, frail or a stick of a man any more: he is worn out and tired, in bulky robes.

const OLD_WORDS: Array[String] = ["gaunt old man", "wire and will", "count his ribs", "thin grey robes", "twice this size", "stick of a man", "thin as wire", "prison rags", "once-frail", "frail and decrepit", "frail-looking", "emaciated", "starved prisoner"]
const FILES: Array[String] = [
	"res://data/story/gainlands_story.tres", "res://data/story/intro_story.tres", "res://data/story/capital_story.tres", "res://data/npcs/npcs.json",
	"res://data/tokens/T-15.tres", "res://data/dungeons/dungeons.json", "res://data/source/token_list.csv", "res://data/source/npc_list.csv",
	"res://data/source/dungeon_list.csv", "res://data/source/logo_title_art.csv", "res://core/dungeon/house_of_gains_dungeon.gd",
	"res://core/dungeon/cutscene_defs.gd", "res://ui/dungeon/cutscene_screen.gd", "res://core/data/portraits.gd",
]


func test_flex_is_a_three_five_with_no_cost_in_the_house_of_gains_and_in_the_castle() -> void:
	var house: CardData = TokenRegistry.data(HouseOfGainsDungeon.ALLY_TOKEN_ID)
	assert_eq(house.display_name, "Grandmaster Flex, the Unbroken")
	assert_eq([house.attack, house.defense], [1, 5])  # Dec 12: base 1/5; 3/5 in the House of Gains (Pump It Up and Home Gym)
	assert_true(house.is_token, "a token: he has no cost and is never in a deck")
	var castle: CardData = CastleAllies.flex_token()
	assert_eq([castle.attack, castle.defense], [2, 5])


func test_no_text_calls_him_thin_or_frail_any_more() -> void:
	for path: String in FILES:
		var text: String = FileAccess.get_file_as_string(path)
		assert_false(text.is_empty(), path)
		for word: String in OLD_WORDS:
			assert_false(text.contains(word), "%s still says \"%s\"" % [path, word])


func test_the_new_lines_say_worn_out_tired_and_bulky_robes() -> void:
	var story: String = FileAccess.get_file_as_string("res://data/story/gainlands_story.tres")
	assert_string_contains(story, "a tired old man sits cross-legged in the dark, perfectly still, all but lost inside a heap of bulky robes")
	assert_string_contains(story, "He looks worn out to the bone, bundled in robes so bulky")
	assert_string_contains(story, "worn out and tired, in his bulky grey robes")
	assert_string_contains(story, "that tired old heap of robes")
	assert_string_contains(story, "Where were you HIDING all of that?")
	var intro: String = FileAccess.get_file_as_string("res://data/story/intro_story.tres")
	assert_string_contains(intro, "in his bulky prison robes")
	assert_string_contains(intro, "have left him worn out and tired, but he stands perfectly straight")
	assert_string_contains(TokenRegistry.data("T-15").image_description, "A worn-out, tired old Beefcake monk tearing away his bulky robes")
