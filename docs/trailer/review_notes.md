## Taglines: options for each Path

The first of each is in the cuts. To change one, edit the `sub` of that Path's caption in the edit file.

| Path | In the cut | Other options |
|---|---|---|
| **Beefcake** | Get big. Hit hard. | Never skip attack day. · Raise the bar. Flatten the rest. · Strength in numbers. Big numbers. |
| **Gourmand** | Cook up an army. | Every ingredient counts. · Prep. Simmer. Serve. · Good things come to those who bake. |
| **Refusemancer** | Nothing goes to waste. | One foe's trash is your army. · Waste not. Want everything. · What's thrown away comes back. |
| **Necrocrat** | Death is just paperwork. | Bury them in red tape. · Sign here. And here. Forever. · Always read the fine print. |

Each is drawn in the Path's own text colour from the game (Beefcake `#F26A54`, Gourmand `#96C8F7`, Refusemancer `#86BE64`,
Necrocrat `#C39BE6`), in Cinzel for the name and Alegreya Sans for the tagline: the game's two fonts.

## Music

All three are the game's own soundtrack (`assets/audio/music/`).

| | Track | Why |
|---|---|---|
| **In the cuts** | `MUS-TOWN-BATTLE` from 7.27 s, 132 BPM | Bright and driving without being grim; a clean downbeat at 7.27 s to start on and a strong downbeat 72.7 s later for the end card. The teaser starts at 65.45 s of the same track, so its last bars are the same ones. |
| Alternate 1 | `MUS-ARENA-BATTLE` | Bigger and more heroic; suits a cut that leans on the fights. |
| Alternate 2 | `MUS-REF-BATTLE` | The most playful of the battle themes; suits a cut that leans on the humour. |

To try one, change `music.track` (and `start`, `bpm`) in the edit; every cut moves to the new beat by itself.

## The claims on screen, checked

- **"330+ CARDS"**: the card data has 335 cards a player can collect (tokens and foe-only cards not counted).
  A finding on the way: the Collection Book counts 197, because cards of two or more Paths are not in its pages. The
  trailer's figure is the true one; the Book is worth a look (see the report).
- **"A 15-20 HOUR STORY-DRIVEN CAMPAIGN"**: the timeline model puts a first run at about 16.5 hours, and the store text says
  12-20. The line is the brief's; it is one of the decisions in the report.
- **"DRAFT AND PUZZLE MODES"**: both are in the game today (Trey Pickett's drafts at the Shuffle House, Octavia's Puzzle
  Tables). The trailer never says "draft your way through dungeons".
- **"PvE"**: there is no player-versus-player mode; every fight is against the game.

## Storybook pictures and the spoiler check

| Picture | In a cut? | Where the game shows it | Spoiler check |
|---|---|---|---|
| `STORY-WAKE-NIGHT` | yes | The first screen of a new game | Safe: it is the opening. |
| Memory 1, "Warmth" | yes | The first memory, in the first hour | Safe: says nothing of who or where; the later memories (3 and 4) are the reveals and are not used. |
| Cutscene `flex` (Grandmaster Flex walks in, the chains break) | yes | The end of the Gainlands, one of the four zones | A mid-game beat, any Path can reach it first. It shows a zone's hero return, not the story's end. |
| Cutscene `primm_intro` (Primm at his model of the kingdom) | candidate only | The castle, late in the game | **Your call** (see the report): it shows the villain's face and room. It is not an ending picture, and Primm is on the store page as the villain, but it is late-game. Not in the cuts as they stand. |

Never used, and guarded by a test (`tests/test_trailer_files.gd`): the graveside and funeral pictures, the epilogue pictures,
the reunion and home pictures, cell 4, memories 3 and 4, the capture picture, Primm's fall and the credits panorama.
The Rescuer's name plate reads "The Rescuer" in the cave-mouth talk, as it does for a new player.
