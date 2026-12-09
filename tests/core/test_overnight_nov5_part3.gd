extends GutTest
## Overnight Nov 4-5, Part 3 (docs/balance/early_game_nov5.md), as reworked on Dec 8 (Part A): until the first zone is freed every zone's
## gatekeeper and main dungeon is Caught Unprepared (ZoneOrderEase), each zone by its own step. See tests/core/test_dec08_part_a.gd.


func test_each_zone_has_its_ease_step() -> void:
	assert_eq(ZoneOrderEase.ease_step("beefcake"), 0, "the Gainlands are eased least")
	assert_eq(ZoneOrderEase.ease_step("refusemancer"), 3, "the Dump most")
	assert_false(ZoneOrderEase.applies("refusemancer", 1), "nothing once a zone is freed")
	assert_true(ZoneOrderEase.applies("necrocrat", 0))


func test_the_first_zone_is_eased_and_a_freed_zone_never() -> void:
	assert_almost_eq(ZoneOrderEase.hp_factor("beefcake", 0), ZoneOrderEase.FIRST_ZONE_FACTOR, 0.001)
	assert_lt(ZoneOrderEase.hp_factor("refusemancer", 0), ZoneOrderEase.hp_factor("gourmand", 0))
	assert_lt(ZoneOrderEase.hp_factor("gourmand", 0), ZoneOrderEase.hp_factor("necrocrat", 0))
	assert_eq(ZoneOrderEase.hp_factor("refusemancer", 3), 1.0, "after the first freed zone: full strength")
	assert_eq(ZoneOrderEase.hp_factor("refusemancer", 0, true), 1.0, "a freed zone's fights are never eased")
	assert_eq(ZoneOrderEase.hp_factor("final", 0), 1.0, "the Capital keeps its own difficulty")


func test_a_first_zone_main_dungeon_foe_has_less_hp_in_a_real_battle() -> void:
	Session.save_enabled = false
	Session.new_game()
	Session.ensure_game(Affinity.Type.REFUSEMANCER)
	Session.zone_run = ZoneRun.enter("refusemancer", Session.profile, Session.deck)
	Session.dungeon_key = "refusemancer"
	Session.dungeon_map = MainDungeons.build_map("refusemancer")
	Session.run = DungeonRun.enter(Session.profile, Session.deck, Session.zone_run.run.dungeon_sources)
	Session.main_dungeon_active = true
	var boss: DungeonMap.MapNode = Session.dungeon_map.boss()
	var context: BattleContext = Session.make_dungeon_battle(boss)
	var expected: int = maxi(4, roundi(float(boss.enemy_hp) * ZoneOrderEase.hp_factor("refusemancer", 0)))
	assert_eq(context.game.players[1].hp, expected, "the Rotheart met first is eased")
	assert_lt(expected, boss.enemy_hp)
