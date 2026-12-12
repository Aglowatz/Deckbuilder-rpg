extends GutTest
## Dec 10 (Part G): a Path's jar holds 35 essence (was 18) and a brew takes 5 of each Path (was 6). Every place that shows the
## numbers reads them from `Alchemy`; Auntie Alembic's lines and the quest summary say five and thirty-five.

const A := Affinity.Type.BEEFCAKE
const D := Affinity.Type.NECROCRAT


func before_each() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game()


func test_the_numbers() -> void:
	assert_eq(Alchemy.ESSENCE_CAP_PER_PATH, 35)
	assert_eq(Alchemy.MIN_ESSENCE_PER_PATH, 5)
	assert_eq(Alchemy.ESSENCE_CAP_PER_PATH / Alchemy.MIN_ESSENCE_PER_PATH, 7, "a full jar is seven brews (three before)")


func test_a_jar_fills_to_35_and_seven_brews_empty_it() -> void:
	Session.profile.set_essence(A, 0)
	Session.profile.add_essence(A, 100)
	assert_eq(Session.profile.essence_of(A), 35)
	Session.profile.set_essence(D, 35)
	Session.gold = 5000
	var brews: int = 0
	while Alchemy.problem(Session.profile, Session.gold, A, D).is_empty() and brews < 20:
		assert_true(Session.craft_dual_card(A, D).ok)
		brews += 1
	assert_eq(brews, 7)
	assert_eq(Session.profile.essence_of(A), 0)


func test_every_text_says_the_new_numbers() -> void:
	var story: StoryText = StoryText.shared()
	assert_string_contains(story.get_lines("town.alchemist.intro")[2], "five essence each of two Paths")
	assert_string_contains(story.get_lines("town.alchemist.intro")[3], "Your jars hold thirty-five of a Path.")
	assert_string_contains(story.get_lines("town.alchemist.return")[0], "Five essence each of two Paths")
	assert_string_contains(story.get_lines("town.alchemist.quest_gift")[0], "five of each. That's two brews")
	assert_string_contains(QuestCatalog.find(QuestDefinitions.ALEMBIC).summary, "five essence of every Path")
	assert_string_contains(AlchemistScreen.instructions(), "A brew takes 5 essence of each of two Paths")
	assert_string_contains(AlchemistScreen.instructions(), "Each Path holds at most 35 essence")
	# no line anywhere still says the old numbers about essence
	for path: String in ["res://data/story/intro_story.tres", "res://core/quests/quest_definitions.gd", "res://ui/town/alchemist_screen.gd", "res://ui/screens/glossary_panel.gd"]:
		var text: String = FileAccess.get_file_as_string(path).to_lower()
		for old: String in ["six essence", "six of each", "jars hold eighteen", "18 essence", "6 essence"]:
			assert_false(text.contains(old), "%s still says '%s'" % [path, old])


func test_the_starter_jar_is_two_brews() -> void:
	Session.quest_log.active.append(QuestDefinitions.ALEMBIC)
	for path: Affinity.Type in [Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND, Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER]:
		Session.profile.set_essence(path, 0)
	assert_true(Session.visit_alchemist())
	Session.gold = 500
	assert_true(Session.craft_dual_card(Affinity.Type.BEEFCAKE, Affinity.Type.GOURMAND).ok)
	assert_true(Session.craft_dual_card(Affinity.Type.NECROCRAT, Affinity.Type.REFUSEMANCER).ok)


func test_the_vault_reward_is_unchanged() -> void:
	assert_eq(VaultGuardian.REWARD_ESSENCE_PER_PATH, 20, "Dec 12, the owner's answer: 20 (it stayed 18 on Dec 10)")
