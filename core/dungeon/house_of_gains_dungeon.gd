class_name HouseOfGainsDungeon
extends RefCounted
## THE HOUSE OF GAINS (Beefcakes): the regime's stronghold. A major section is the IRON-LESS PRISON:
## the player descends, rescues the original leader (Grandmaster Flex: worn out and tired, in bulky robes), who then joins as a
## dungeon-wide boon for the rest of the run, and continues through the House. At the final
## confrontation a short scene (cutscene "flex"): he throws off his outer clothing, still incredibly
## muscular, and explains that true strength comes from the heart and the mind. Boss: Chancellor Clench.
## 13 nodes: two routes that split and rejoin, and the optional Iron-less Prison branch (skipping nodes 8-9 skips the rescue). The map, nodes, foes and rewards come
## from `data/source/dungeon_list.csv` through `DungeonBuilder`.
## Text: data/story/gainlands_story.tres (`dungeon.hg_*`, `event.hg_*`, `cutscene.rescue.*`, `cutscene.flex.*`).

const ZONE_ID: String = "beefcake"
const DUNGEON_ID: String = "D-HOG"
const REWARD_CARD_ID: String = "B-32"
const RESCUE_NODE_KEY: String = "hg_rescue"
const BOON_NAME: String = "Flex's Promise"  # Overnight Nov 4-5: was "Grandmaster Flex Fights Beside You", which its own description repeated
const LEGACY_BOON_NAME: String = "Grandmaster Flex Fights Beside You"  # a run saved before Nov 5 still has its ally
## The rescued leader as a card-game ally (the token sheet's T-15): he starts on your field in the boss fight.
const ALLY_TOKEN_ID: String = "T-15"
## The Descent's prices (Fix pass Nov 4 (B), Part 2.2).
const DESCENT_BRIBE: int = 40
const DESCENT_DAMAGE: int = 3


## True when the player rescued the leader in this run (the rescue event grants the boon).
static func rescued(run: DungeonRun) -> bool:
	if run == null:
		return false
	for source: ModifierSource in run.dungeon_sources:
		if source.source_name == BOON_NAME or source.source_name == LEGACY_BOON_NAME:
			return true
	return false


## The boss node's story key for this run: when Flex was not rescued Clench faces the Wanderer alone (`_alone`) and after the duel Flex walks out of the prison on his own.
static func boss_story_key(key: String, run: DungeonRun) -> String:
	if (key == "dungeon.hg_boss.before" or key == "dungeon.hg_boss.after") and run != null and not rescued(run):
		return key + "_alone"
	return key


## Puts Grandmaster Flex, the Unbroken on the player's field (ready) at the start of the boss duel.
static func place_ally(game: GameState) -> CardInstance:
	var data: CardData = TokenRegistry.data(ALLY_TOKEN_ID)
	if data == null:
		return null
	var ally: CardInstance = game.create_token(0, data)
	ally.just_arrived = false
	return ally

## Grandmaster Flex's boon: he fights beside you in the final battle (his T-15 ally: 1/5, which is 3/5 in this fight with the Gainlands' Pump It Up and the House's Home Gym, +1 attack each; Dec 12), and that is all it does. Fix pass Nov 4 (B), Part 2.3: the
## +1/+1 to all your units and +3 max HP are gone.
static func heartlift_boon() -> ModifierSource:
	return MainDungeonDef.boon_source(BOON_NAME, [] as Array[Modifier])


static func build_def() -> MainDungeonDef:
	var def: MainDungeonDef = DungeonBuilder.build_def(DungeonCatalog.find(DUNGEON_ID))
	def.backdrop = "house"
	def.reward_gold = 220
	def.reward_xp = DungeonClearBonus.main_xp(DUNGEON_ID)  # Fable pass Nov 1: scaled with the tier (was a flat 160)
	def.boon = heartlift_boon()
	# The Stairs to the Iron-less Prison (node 7). Fix pass Nov 4 (B), Part 2.2: every way past the guard costs something - a 40-gold bribe (greyed out
	# below 40 gold), 3 HP, or a random card from your deck for the rest of this run (back after it).
	var descent: DungeonEvent = DungeonEvent.make("hg_descent")
	descent.choice([DungeonEvent.pay_gold(DESCENT_BRIBE)] as Array[DungeonEvent.Outcome])
	descent.choice([DungeonEvent.damage(DESCENT_DAMAGE)] as Array[DungeonEvent.Outcome])
	descent.choice([DungeonEvent.lose_card()] as Array[DungeonEvent.Outcome])
	def.add_event(descent)
	# The Iron-less Prison (node 9): the rescue. The BOON outcome IS the rescue: Grandmaster Flex joins and fights beside you in the boss duel.
	var rescue: DungeonEvent = DungeonEvent.make("hg_rescue")
	rescue.choice([DungeonEvent.boon(def.boon)] as Array[DungeonEvent.Outcome])
	def.add_event(rescue)
	return def
