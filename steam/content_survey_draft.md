# Content Survey draft for The Wayward Path

Field: Steamworks > your app > Store Page Admin > Content Survey. Three parts: general content, mature content, generative AI.

**You review and decide every answer.** I have not seen the live form (it is behind your Steamworks login), so the questions below are by topic, not word for word. Match each to the form's wording. Steam's note: some answers can only be changed through Steam Support once the page is approved, so take your time on this one.

---

## Part 1 and 2: what is in the game, and the answers I recommend

I went through the cards, the dialogue and story files, the cutscenes and the zone art, and searched all game text for swearing, alcohol, drugs, gambling, blood and bodily humour.

| Topic | What the game has | Where | Recommended answer |
|---|---|---|---|
| Violence | Cartoon fantasy violence. Cards attack cards: units flash, shake and fade out with a puff. No wounds, no gore, no blood drawn. People are never shown being hurt in the walking parts of the game. | every card duel | **Yes to mild cartoon or fantasy violence. No to realistic violence, gore, dismemberment or blood.** |
| Death and dark themes | The story has a coup: the old king and queen were killed before the game begins (told, not shown), and there is a royal funeral scene and a graveside picture. The villain's fall is played as sad, not gory. | story stills (STORY-FUNERAL, STORY-GRAVESIDE), the ending | Mention under general mature themes only if the form asks about "death" or "loss"; otherwise no. |
| Undead, ghosts, skeletons | The Necrocrats are office workers who happen to be dead: zombies in ties, ghosts in a queue, a skull on the Path icon. Played for laughs about paperwork. Not frightening. | the Department of Necrotic Affairs, Necrocrat cards | **No horror.** If the form asks about "fear" or "frightening scenes": no. |
| Blood | The word appears in jokes and titles only: a contract to be signed "in blood" ("the blood is optional"), the "royal bloodline", an item called Bloodsand Boots. None is drawn. | one Necrocrat dialogue, story text | **No blood or gore.** |
| Language | No swearing. The text search found no profanity at all. | all dialogue and card text | **No strong language. No mild language either.** |
| Crude humour | Gross-out and rubbish jokes from the Refusemancers: garbage, compost, rot, raccoons eating bins, a "Mount Trashmore". | the Verdant Dump, Refusemancer cards | **Yes to mild crude humour**, if the form has it. |
| Food and body humour | Gym culture jokes (protein shakes, "pre-workout", "bulking", leg day), and giant food. The gym items are comic stand-ins and are never called drugs or steroids. | the Gainlands, Beefcake cards and items | No drug reference. See the note below. |
| Alcohol, tobacco, drugs | One background ghoul holds a glass of glowing wine on a card; a "Wine Bottle" is one of the rubbish items in a sorting minigame; a chef "can't taste his wine". Nobody drinks, smokes or gets drunk. "Tonics" are potions. | one card picture, one minigame item, one dialogue line | **No use of alcohol, tobacco or drugs.** If the form asks about "references": a passing alcohol reference, at most. |
| Sexual content, nudity | None. The Beefcakes are muscular and some are shirtless, in a comic-strongman way. | Beefcake cards | **No nudity or sexual content.** |
| Gambling | No real-money gambling and nothing bought with real money. Card packs are bought with in-game gold earned by playing, and their contents are random. The Shuffle House is dressed as a carnival card hall ("High Rollers" is the name of a harder draft with an in-game gold entry fee); you win by playing duels, not by chance games. No slot machines, dice or betting games. | Foil Fenwick's packs, the Shuffle House | **No gambling.** If the form asks separately about **simulated gambling** or **random paid items**: the packs are random but cost only in-game gold. Say so in the free-text box. |
| Online, user content | None. No multiplayer, chat, accounts or user-made content. | | **No.** |
| In-app purchases | None. | | **No.** |

**Note on the gym jokes.** "GLP-100", "Pre-Workout Canister" and "Protein Shake" parody supplement culture. A strict reader could call that a drug reference. I recommend "no" and a sentence in the free-text box if there is one: "Comic references to gym supplements (protein shakes, pre-workout). No real drugs are named or used."

**The mature content description (free text, shown on the store page only if you tick something mature).** If you answer as above, no mature-content box should be needed. If the form still asks for a description, use:

```
The Wayward Path contains mild cartoon fantasy violence in card battles (no blood or gore), comic undead characters, and mild crude humour about rubbish and compost. It has no strong language, no sexual content, no drug or alcohol use and no gambling.
```

**Screenshots:** Steam asks you to mark at least four as suitable for all ages. All eight are.

---

## Part 3: generative AI

Steam's current wording (changed in January 2026, read Dec 23):
- **Pre-generated:** "Any kind of content that ships with your game and is consumed by players" made "with the help of AI tools during development". Its examples: artwork, sound, narrative, localization. Marketing materials on the store page count too.
- **Live-generated:** content made with AI "while the game is running".
- **Code and tools:** "Efficiency gains through the use of these tools is not the focus of this section." Code is not among the examples.

### Answers

| Question | Answer |
|---|---|
| Does the game use pre-generated AI content? | **Yes** |
| Does the game use live-generated AI content? | **No** |

### The pre-generated disclosure (paste into the form's text box; Steam shows it on the store page)

```
The Wayward Path was made by one developer using AI tools, and I want to be plain about where.

Art: The illustrations (card art, character portraits, world and building art, story pictures, maps, interface art, the logo and the store images) were generated with ChatGPT image generation from my own written descriptions. I reviewed every image, rejected and redid many, and edited, cut out and fitted the approved ones into the game myself.

Music: The soundtrack is original. Each piece was written as a musical score in code with the help of an AI coding assistant, to my direction, then rendered with FluidSynth and the FluidR3_GM soundfont. No AI audio generator was used. The trailer music was made the same way.

Sound effects: Not AI. They come from CC0 libraries (Kenney and Freesound contributors, credited in the game), plus a few simple tones synthesised with ffmpeg.

Writing: The story, the world, the characters and every card's rules are mine. The dialogue was drafted and revised with AI help and edited by me.

3D models, fonts and icons: Not AI. They are CC0 and openly licensed assets by Kay Lousberg (KayKit), Kenney and game-icons.net artists, and open fonts, all credited in the game.

Nothing is generated while you play. The game makes no AI calls and does not connect to the internet.
```

Character count of that box: see `preview/checks.md`.

### Code

The game's code was written with an AI coding assistant under your direction. **Steam's form does not ask for this** as it is worded today: the section is about content players see or hear, and it sets efficiency tools aside. I recommend leaving code out of the Steam box. It is already stated in the game's Credits ("The game's code was written with an AI coding assistant under the creator's direction"), and the public note below mentions it, so nothing is hidden.

### No live-generated AI: how it was checked

1. Searched every script, scene and resource that ships (`app/`, `core/`, `ui/`, `world/`, `scenes/`, `data/`) for the engine's network classes: `HTTPRequest`, `HTTPClient`, `WebSocket`, `StreamPeerTCP`, `StreamPeerTLS`, `PacketPeerUDP`, `TCPServer`, `UDPServer`, ENet, WebRTC and the multiplayer API. **No use found.**
2. Searched the same files for "openai", "anthropic", "api key", "llm" and for any web address in code. **None** (the only matches are comments about how art was made).
3. The game opens something outside itself in three places, none of them a network call by the game: the bug-report folder and the log folder open in File Explorer when the player asks, and a "Support the game" button would open a web page in the player's browser, but it is hidden because its address is empty (`data/credits/credits.cfg`). Keep it empty for Steam.
4. Two functions can start `ffmpeg` on the player's own PC (`core/audio/music_drop_in.gd`, `core/data/audio_registry.gd`). They belong to the developer's music import tools (called from the import command, not during play) and work only on local files.
5. The only add-on in the project is GUT (testing), which is left out of the export.

The export has no AI model, no model file and no key in it.

---

## A short public note (for the store page or a pinned discussion post), in your voice

Edit freely. This is the friendly version of the disclosure above.

```
A note on how I made this

I'm one person. I've wanted to make this game for a long time, and I couldn't have made it at this size alone, so I used AI tools and I'd rather tell you than have you wonder.

The pictures were generated with an AI image tool from descriptions I wrote. I went through every one, threw a lot away, and cut, fixed and fitted the ones I kept. The music is original: it was written as code with an AI assistant's help and played through a free soundfont. The story, the world, the rules and every card are mine; the dialogue was drafted with AI help and edited by me. The code was written with an AI coding assistant, with me deciding what the game should be and playing it over and over until it was.

The sound effects, 3D models, fonts and icons are by real people who shared their work freely, and they're credited in the game.

The game doesn't use AI while you play, and it doesn't go online at all.

If AI-made art isn't for you, I understand, and thank you for reading this far. If you do play, I hope it makes you laugh.
```

---

## Decisions for you in this file

1. Whether to answer "mild crude humour" and "cartoon violence" as yes (recommended), which is what makes the page honest for parents.
2. Whether the gym-supplement jokes need a line (recommended: a sentence in the free text, not a "drugs" tick).
3. Whether to mention code in the Steam box (recommended: no, as the form does not ask; yes in the public note).
4. The wording of both texts. They are yours.
