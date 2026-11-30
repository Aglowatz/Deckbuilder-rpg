# Card rewards by where you are (Nov 29 night)

The owner's decision: players should collect cards for other decks and explore other Paths. **The Path chosen at the start decides the starting deck and nothing else.** Code: `core/dungeon/reward_paths.gd` (`RewardPaths`), tests: `tests/test_nov29_night.gd`.

## The weights

Every card of a choice after a fight (outside a draft) is drawn in two steps.

1. **A group**, by these shares:

| Share | Group |
|---:|---|
| **70 %** | a card of the fight's Paths (see "Which Paths" below) |
| **20 %** | a Pathless card |
| **10 %** | a card of any other Path |

   A group that has no card left to give drops out and the others keep their proportions. Against a Pathless enemy outside a Path zone there are no "fight's Paths", so the offer is two Pathless cards for every card of a Path.

2. **A card of that group**, by the offer's own rarity weights, which did not change (an ordinary fight: Common 6, Uncommon 3, Epic 1, Legendary 0.25; a dungeon boss: 2 / 4 / 3 / 0.5; an elite's pick of three: 5 / 3 / 0.6, no Legendary, no Epic before level 8; a boss's pick: 2 / 4 / 2; a repeat win: two cards, 8 / 2).

A card of two or more Paths is offered only when **all** its Paths are the fight's (a Beefcake-Gourmand foe can offer Beefcake-Gourmand cards; inside the fight's group such a card weighs half again). Nothing else about the offers changed: the copy caps, the reward-locked and enemy-only cards, the gatekeepers' own-Path picks, the dungeon's chase card, the castle's Uncommon floor and the reroll all work as before.

## Which Paths

| Where | The fight's Paths |
|---|---|
| A Path zone (the Gainlands, the D.N.A., the Endless Buffet, the Verdant Dump): its roads, its main dungeon, its side caves | **the zone's Path**; and the enemy's own Path too when a one-Path enemy of another Path is fought there |
| A mixed-Path enemy (two Paths or more), anywhere | **the enemy deck's Paths** (every Path with at least a fifth of its cards) |
| The Capital and Primm's Castle | the enemy deck's Paths |
| The postgame dungeons (the Lab, the Shattered Gallery, Swolympus) | the enemy deck's Paths, also where the dungeon stands inside a Path zone |
| Crosspath (the town bosses, the Arena, the Forgotten Vault, the Old Well) | the enemy deck's Paths |
| A zone gatekeeper | only cards of that gatekeeper's Path, as since Oct 25 |

Measured over 400 offers each in the tests: an ordinary fight and an elite's pick in the Gainlands, a fight and a boss's pick in the Capital, a postgame boss's pick: each within a few points of 70 / 20 / 10.

## Drafts

No draft offer uses the shares. **Every draft offer comes only from the Paths of the draft deck, plus Pathless:**

- the draft table's picks: the draft's own Paths, as before (`DraftEngine.card_pool`);
- the pick after a dungeon draft's fight, the Chained Vault's "take one of three" and the Trade Counter: the Paths the deck actually holds (`DraftEngine.deck_paths`; a four-Path draft whose deck is Gourmand and Refusemancer is offered only those two and Pathless). Benched picks do not count; a deck with no Path card yet keeps the draft's Paths;
- the card to keep after a win is one of the deck's own cards;
- a draft played at Trey's cart inside a Path zone takes no lean from that zone.

## Where the starting Path was removed

| Place | Before | Now |
|---|---|---|
| The three cards after an ordinary dungeon fight (`RewardGenerator.card_choices`) | the hero's own Path x3, Pathless x2 | the weights above |
| The castle's "at least one Uncommon" replacement card (`with_rarity_floor`) | the same lean | the weights above |
| The pick of three after an elite or boss, in dungeons and in the world (`RewardPicks.choose`) | the enemy's Paths x3, the hero's own Path +2, Pathless x1, others x0.25 | the weights above |
| "Two of the three fit your own Path or are Pathless" (Nov 1) | forced on every pick of three | removed |
| A two-Path card in a pick | allowed when its Paths were the enemy's or the hero's own | only when all its Paths are the enemy's |
| Sable's stall | six Commons of the hero's own Path, five of each other | six of every Path (nobody loses a card) |
| The Path lit when the draft menu opens | the hero's own Path | turns with every draft run finished (Beefcake, Gourmand, Refusemancer, Necrocrat, ...) |

Removed on Nov 29 (the day pass) already: the Arena's "your Path's Pack" and essence, the level track's Path Packs, the Bestiary and Collection milestones, the Puzzle Tables' pack.

## Where the starting Path is still read (and why it was left)

| Place | What it does | Why it stays |
|---|---|---|
| The starting deck (`CampaignStart`) and its basic Infrastructure | the deck itself | the owner's rule |
| The Forgotten Cave's first run: its three card picks are of the hero's Path; the secret tunnel gives three such cards instead | they complete the starting deck (the hero walks in with a Pathless deck and walks out with a Path) | part of the starting deck; a new hero has nothing else to play another Path's cards with. **A decision for the owner if these should change too** |
| The Deck Station's "fill with basic Infrastructure" | on a deck with no Path card at all, the free basics added are the hero's Path's | free basics, not a reward; the player can swap them |
| Elder Maren's directions, the map's tinted marker, the rival-zone warning | story and signposting: which zone is "yours" | no cards, gold or packs follow from it |
| The card frame's "your Path" highlight, the tutorial's resource names, the feedback report, the save file | display only | nothing is given |

Nothing else in `core/`, `app/`, `ui/` or `world/` reads `primary_affinity`.
