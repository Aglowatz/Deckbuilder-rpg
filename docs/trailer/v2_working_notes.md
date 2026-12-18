# Trailer v2: working notes (Dec 18)

Facts and plans gathered while making v2, kept here so the work can be picked up from the file.

## Checked facts
- **Card count: 335 collectible** (342 card files, less 4 basic Infrastructure, less 3 foe-only: N-33, NB-16, P4-03). On screen: "330+ CARDS". The brief's "340+" is higher than the truth and is not used. (Without the 11 special Infrastructure cards it is 324.)
- **Beefcake resource is "Iron"** in every card text and in the battle screen (`core/data/resource_kind.gd`). The brief says "Weights"; the game never does. On screen: Iron.
- Other resources as the game spells them: Ingredient / Ingredients, Garbage, Red Tape. Contracts are a Necrocrat token, not a resource.
- Paths: Beefcake, Gourmand, Refusemancer, Necrocrat (plural with s for the people). Zones: The Gainlands, The Endless Buffet, The Verdant Dump, The Department of Necrotic Affairs ("The D.N.A." as the short name).
- Single-player only: no network code at all (`tests/test_dec06_size.gd` asserts it). No store, no real-money anything; packs cost in-game gold only and the game calls them "packs" (never "booster").
- Campaign length: the timeline model says about 16.5 h; the store text says "about 12 to 20 hours". No in-game text states hours.
- "roguelite/roguelike" appears nowhere player-facing.
- The Collection Book counts 197 (no multi-Path cards in its pages); the `collect` dev command has the same limit.

## Rules that matter for staging
- One Infrastructure a turn, free, enters ready; each gives 1 energy a turn. A basic one (Powerhouse BAS-B, Feastforge BAS-G, Wasteworks BAS-R, Ghost Town BAS-N) creates its Path's resource once, on entering.
- `dev energy` lays 11 special Infrastructure (any Path). `put` fires no enter triggers; `res` fires real triggers (run it before `put`-ting listeners).
- Encounter rules: D-HOG your Beefcakes +1 attack; D-TTK first unit entering each side gains a random keyword, heals 1 less; D-HFA both sides start with 1 Red Tape (D-HFA:11 Vellum 26 HP, otherwise clean); D-ROT units with 1 defense die at end of turn; D-PC (Hall of Mirrors) one card of each type a turn and the first card is copied to the foe: `late_big_turn` must not run there.
- Flavor text shows on a card only when its rules text is under 40 characters.
- Victory: gold "Victory!" banner about 1.4 s, the foe's plate knocked out, then a panel.
- Sounds: `redtape_gain` is a stamp then a rip (`assets/audio/sfx/necro/stamp_01..05.wav`).

## Music (trailer/music/out, both 150 BPM, beat 0.4 s = 24 frames)
First hit 0.0; accents 3.2, 6.4; Adventure 9.6; Build 22.4 (lift 28.8); Paths 35.2, 38.4, 41.6, 44.8; stop 46.4, silence 46.55-48.0, stamp 47.2; finale 48.0 (accents 51.2, 54.4, lift 57.6, 60.8, 64.0, run-up 67.2); final hit 70.4; end 75.2.
Teaser: hook 0.0 (3.2), Paths 6.4/9.6/12.8/16.0, stop 17.6, stamp 18.4, finale 19.2, hit 25.6, end 30.4.

## Game fixes made (allowed by the brief)
- `ui/town/dialogue_box.gd`, `ui/town/portrait_view.gd`: speakers keep their sides; exchange timed on game time.
- `world/town_player.gd`: 0.85 m personal space round talk-spot figures; talk stance.
