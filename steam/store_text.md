# Store page text for The Wayward Path

Everything here is a draft for you to edit and paste. Nothing has been sent to Steam. Each block says which Steamworks field it goes in. The page preview is `preview/store_preview.html`.

Facts used, and where they come from:

| Claim | Source |
|---|---|
| 330+ cards | 335 collectible cards counted; `tests/test_trailer_v2.gd` fails if the count drops below 330 |
| 15 to 20 hour story | the campaign timeline model says 16.5 hours |
| Four Paths and their resources | Beefcake (Iron), Gourmand (Ingredients), Necrocrat (Red Tape), Refusemancer (Garbage) |
| No microtransactions, no paid packs | the game has no store, no network code and no real-money currency (checked: `content_survey_draft.md`, "How it was checked") |
| Controller | the gamepad smoke plays the opening, shops, a duel and the menus with a pad alone; see "Controller" under Tags |

The word "roguelite" is not used anywhere, on purpose.

---

## 1. Short description

Field: Store Page > Basic Info > Short Description. Plain text. 271 characters (the limit is about 300).

```
Build a deck, walk four absurd lands and out-duel the rulers who ruined them. A cozy, funny single-player card RPG with a 15 to 20 hour story, 330+ cards to collect and keep, drafts, puzzles and bosses who announce their dirty tricks. No microtransactions. No paid packs.
```

Two alternatives, if you want a different opening:

```
Steal their best card. Then throw it at them. The Wayward Path is a cozy, funny single-player card RPG: a 15 to 20 hour story across four absurd lands, 330+ cards to collect and keep, drafts and puzzles. No microtransactions.
```

```
You wake in a forest with no memory, a deck of cards and soldiers looking for you. Walk four absurd lands, build your deck from 330+ cards, and win a kingdom back one card duel at a time. Single-player. No microtransactions.
```

---

## 2. About This Game

Field: Store Page > Description > About This Game. Paste the block below. Where a line says `[img]...[/img]`, upload the named file from `description_media/` in the editor's "Upload Custom Image" section and put it at that spot (the editor inserts its own address for the file). Each clip is under 12 seconds and under 5 MB, as Steam asks.

```
[h2]Win back a kingdom, one card duel at a time[/h2]
You wake in a forest with no memory, a deck of cards, and soldiers looking for you.

The kingdom of Pathordia once ran on four Paths that argued constantly and needed each other anyway. Then Primm, the Royal Minister of Improvements, took the throne and "perfected" them all. Now each land is its own worst habit turned into law.

Walk the four lands, beat their rulers at cards, and find out who you were before the forest.

[img]01_steal_and_throw.webm[/img]

[h2]A card battler you walk around in[/h2]
[list]
[*][b]A 15 to 20 hour story campaign,[/b] single-player, with a postgame after the ending.
[*][b]A town, four lands and a capital to explore on foot,[/b] each with its own people, shops, side quests, minigames and dungeons.
[*][b]Duels on a real board.[/b] Units, spells, traps, tools and wonders. You choose your blockers. Bosses have special rules, shown before the fight, and their big moves are announced a turn ahead.
[*][b]Keep what you win.[/b] Your collection is yours for the whole game. Beat a boss and pick one of its cards.
[/list]

[img]02_walk_the_buffet.webm[/img]

[h2]Four Paths, four ways to win[/h2]
[list]
[*][b]Beefcake.[/b] Monks of the gym who keep the lights on by running in giant hamster wheels. Spend Iron, get big, hit hard. Nobody skips leg day.
[*][b]Gourmand.[/b] Chefs at war. Cook Ingredients into golems, second helpings and very large main courses.
[*][b]Necrocrat.[/b] The undead civil service of the Department of Necrotic Affairs. Tie your opponent up in Red Tape, then file the paperwork.
[*][b]Refusemancer.[/b] Junkyard druids with raccoons. Turn Garbage into growth. Nothing is wasted, including your opponent.
[/list]
Start on one Path. Free a land and you earn a second. Mix them into two-Path decks, and later three and four.

[img]03_mass_layoffs.webm[/img]

[h2]330+ cards to collect[/h2]
[list]
[*]Open packs, buy singles, win cards from bosses, and brew two-Path cards at Auntie Alembic's from the spares.
[*]Build and save decks at the Deck Station, with filters, a search and hints about what your deck is missing.
[*]A Collection Book tracks every card you have found.
[*]Gear, single-use items, card sleeves, hats and cloaks.
[/list]

[img]04_open_a_pack.webm[/img]

[h2]Drafts, puzzles and an arena[/h2]
[list]
[*][b]Drafts.[/b] Pick a deck three cards at a time at Trey Pickett's cart and the Shuffle House, then win with what you picked. Four draft modes, and a Draft of the Day.
[*][b]Puzzles.[/b] "Win this turn" boards at Octavia's Puzzle Tables and in the arena.
[*][b]The Grand Clashatorium.[/b] Set-piece fights under the town, each with its own rules.
[*][b]Side dungeons and trials[/b] for decks that want a harder fight.
[/list]

[img]05_draft_table.webm[/img]

[h2]No microtransactions[/h2]
You buy the game once. There are no paid packs, no premium currency, no online account and no ads. Every card is earned by playing.

[h2]Made to be comfortable[/h2]
[list]
[*]Keyboard and mouse or a controller, with every key rebindable.
[*]Three text sizes, a UI scale, colour-blind symbols for the Paths, and options to reduce motion, screen shake and flashing.
[*]Autosave, five save slots and three separate campaigns.
[*]Battle speed settings, and a Concede button when you know it's over.
[*]Family friendly.
[/list]

[h2]How this game was made[/h2]
The Wayward Path was made by one person with AI tools. The illustrations were generated from my own descriptions and then chosen, edited and fitted into the game by me. The music was written as code with AI help. The story, rules and cards are mine, and the dialogue was drafted and edited with AI help. The game itself never uses AI while you play. The full note is in the AI disclosure on this page.
```

Notes on that text:
- The last section is optional. Steam shows your AI disclosure in its own box on the page, so you may prefer to leave it there only. The disclosure text is in `content_survey_draft.md`.
- "Family friendly" is your own rule for the game. Keep it only if the content survey answers stay as drafted.
- Steam allows no links to other websites in the description.

### The clips (`description_media/`)

| File | What it shows | Cut from |
|---|---|---|
| `01_steal_and_throw` | Unconscionable Contract takes the foe's 12/12; Yeet throws it back for the win | trailer shot `v2_hook_steal_yeet` |
| `02_walk_the_buffet` | walking over the bridge into the Endless Buffet | `v2_walk_buffet` |
| `03_mass_layoffs` | Mass Layoffs clears a full table | `v2_necro_layoffs` |
| `04_open_a_pack` | opening a Beefcake pack | `pack_open` |
| `05_draft_table` | picking cards at the Draft Table | `draft_pick` |

Each is there as `.webm` and `.mp4` (use either; Steam takes both), 1170 pixels wide, silent, real gameplay with the HUD on.

---

## 3. Features list, names, franchise

**Features (for a press kit or the top of the description, if you want a plain list):**

- Single-player card-battle RPG with a 15 to 20 hour story campaign and a postgame
- 330+ cards across four Paths, with two-Path, three-Path and four-Path cards
- A town, four lands and a capital to explore, with shops, side quests, minigames and dungeons
- Bosses with their own rules, shown before the fight
- A persistent collection: packs, singles, boss card picks and card brewing
- Draft modes, a Draft of the Day, "win this turn" puzzles and an arena
- Gear, items, sleeves and cosmetics
- Keyboard and mouse or controller; rebindable keys; text size, UI scale and accessibility options
- No microtransactions, no paid packs, no online account

**Developer:** Alex Glowatz (placeholder: tell me the name you want; see the question in `docs/overnight_inbox.md`, "Steam")

**Publisher:** Alex Glowatz (the same placeholder)

**Franchise:** none (leave empty)

---

## 4. Tags, genres and categories

Field: Store Page > Basic Info > Tags (the Tag Wizard). Up to 20, in this order. The first five carry the most weight.

| # | Tag | Why |
|---|---|---|
| 1 | Card Battler | what a duel is |
| 2 | Deckbuilding | what you do between duels |
| 3 | RPG | story, levels, gear, a world to walk |
| 4 | Singleplayer | no multiplayer of any kind |
| 5 | Story Rich | a 15 to 20 hour written campaign |
| 6 | Card Game | |
| 7 | Turn-Based Strategy | |
| 8 | Funny | |
| 9 | Fantasy | |
| 10 | Adventure | |
| 11 | Turn-Based Combat | |
| 12 | Cozy | |
| 13 | Strategy | |
| 14 | Exploration | |
| 15 | Comedy | |
| 16 | Colorful | |
| 17 | Family Friendly | |
| 18 | Stylized | |
| 19 | Turn-Based Tactics | |
| 20 | Indie | |

Leave out: **Roguelike Deckbuilder, Roguelite, Roguelike** (untrue: the collection is permanent), **Trading Card Game** and **PvP** (suggest multiplayer), **Hand-drawn** (the art is AI-generated). If players add one of these later, you can remove it in the Tag Wizard.

**Genres** (Basic Info): RPG, Strategy, Indie, Adventure.

**Categories / supported features** (Basic Info). Tick only what is true today:

| Feature | Tick? | Why |
|---|---|---|
| Single-player | yes | |
| Partial Controller Support | yes | The whole game is playable with a controller. What is not: typing. The optional text boxes (a save's name, a deck's name, a gear loadout's name, the Deck Station's search, the bug report's note) need a keyboard, and Steam's rule for "Full" is that text entry works with the controller too. See `deck_readiness.md`. |
| Full Controller Support | no | as above |
| Steam Cloud | only after you set it up and test it | `steam_cloud.md` |
| Steam Achievements | no | not built; `achievements_draft.md` |
| Steam Trading Cards, Workshop, Leaderboards, Remote Play Together | no | not built |
| Family Sharing | yes (Steam's default) | |

---

## 5. Languages

| Language | Interface | Full Audio | Subtitles |
|---|---|---|---|
| English | yes | no | yes |

There is no voice acting. All dialogue is on-screen text, which is why Subtitles is ticked and Full Audio is not. If you would rather tick Interface only, that is also true.

---

## 6. System requirements

Field: Store Page > Basic Info > System Requirements (Windows). The numbers and how they were measured are in `system_requirements.md`.

**Minimum**

```
Requires a 64-bit processor and operating system
OS: Windows 10 or 11 (64-bit)
Processor: 4-core, 2.3 GHz (AMD Ryzen 5 4500U or similar)
Memory: 8 GB RAM
Graphics: Integrated graphics with DirectX 12 or Vulkan support (AMD Radeon Graphics of a Ryzen 4000 laptop, or similar)
DirectX: Version 12
Storage: 1.5 GB available space
Additional Notes: On weaker PCs the game chooses its Low-end graphics preset by itself.
```

**Recommended**

```
Requires a 64-bit processor and operating system
OS: Windows 10 or 11 (64-bit)
Processor: 6-core, 3.0 GHz or better
Memory: 16 GB RAM
Graphics: Dedicated graphics card with 4 GB of memory (GeForce GTX 1650, Radeon RX 570 or better)
DirectX: Version 12
Storage: 1.5 GB available space
```

The minimum is the PC the game was built and measured on. The recommended line is an estimate: no PC with a dedicated card was measured.

---

## 7. Price

The research and the recommendation are in `price_research.md`. Short version: **$19.99**, with a **10 % launch discount for 7 days**. You decide.

---

## 8. Other Basic Info fields

| Field | Use |
|---|---|
| App name | The Wayward Path |
| Release date | "Coming soon" until you choose a date (see `STEAM_CHECKLIST.md`, the timeline) |
| Website | yours, if you have one; optional |
| Support contact | an email address or a web page; Steam requires one of them |
| Legal lines | "The Wayward Path (c) 2026 Alex Glowatz. Made with Godot Engine. Third-party notices are in the game's Credits." (placeholder name) |
| Early Access | no |
| Controller support wording | Partial (above) |
