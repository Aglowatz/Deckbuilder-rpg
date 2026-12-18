# Game improvements that would give better trailer footage (Dec 18)

Found while making trailer v2. Each item says whether an edit can cover it or the game has to change. None of the "needs a game change" items was made, apart from the three bug fixes listed at the end, which the brief allowed.

## Needs a game change

| # | What | Why it matters on film | Size |
|---|---|---|---|
| 1 | **The hero's walk cycle has four frames.** | At 60 fps the feet change four times a second while the body glides. It is the last source of "choppy" in a walking shot that the capture cannot fix. Eight to twelve frames, or a small bob between frames, would cure it. | Art |
| 2 | **Resource counters are small.** Ingredients, Iron, Garbage and Red Tape are a row of small coins under the player's plate, and energy is a row of small orbs. | The infrastructure story (22.4 to 28.8 s) depends on the viewer seeing "2 becomes 3". At 640x360 the coins cannot be counted. A number beside each coin row, or a brief pulse and "+1" when one is gained, would read at any size. | UI |
| 3 | **A played Infrastructure has no arrival effect.** | The card slides into a small row; nothing shows that it just gave energy. A short glow on the new orb would make the cause and the effect visible. | UI, small |
| 4 | **The Collection Book counts 197 cards, not 335.** Its pages leave out every card of two or more Paths. | A trailer cannot scroll "the whole collection" in the game's own book; the on-screen number would contradict the "330+" claim. Listed since Dec 17. | UI |
| 5 | **Boss entrance lines are set in small type.** | The lines are the funniest writing in the game ("Nobody. Skips. Leg day."), and they are not readable at trailer size. The cut repeats one as a caption. | UI, small |
| 6 | **The Opening Forest is dark.** | A walk there is nearly black at small sizes, so v2 shows the game's storybook picture instead of a forest walk. | Art, lighting |
| 7 | **The Capital's outskirts are grey and empty.** | The road to the gate reads as unfinished next to the four lands. v2 uses the wheel plaza inside the wall instead. | Art |
| 8 | **Zone roamer fights carry a rule that changes every number** (+1 attack in the Gainlands, +2/+2 in the Dump). | A card that says 1/1 shows 2/1 on the table. It is correct, but the viewer cannot check the card against the board. A neutral practice table (no rules) would give cleaner demonstrations. | Small |
| 9 | **"Become Useful at Work" could not be staged**: after the card is clicked, the click on the unit to destroy did nothing in the trailer run. | Not checked whether a player can hit this; worth one look. The candidate shot was dropped. | Check |
| 10 | **Twelve Ingredients arrive as twelve small coins at once.** | The Cullinator's pay-off is a number the viewer has to count. A "+12" would land it. | UI, small |

## Edit only

| # | What | How the edit covers it |
|---|---|---|
| 11 | The Path resources are hard to see. | The infrastructure clip pushes in towards the hand and the counters, and three short captions name the steps. |
| 12 | Boss lines are small. | Opening C repeats Baron Quadzilla's line as a caption. |
| 13 | A long wait between a play and its result. | Cuts go from the decision straight to the result; shot scripts no longer wait for the board to idle. |
| 14 | The game has no "collect 330+ cards" screen. | A caption over the Collection Book. |

## Game files changed in this pass (bug fixes the brief allowed)

| File | Change | Test |
|---|---|---|
| `ui/town/dialogue_box.gd`, `ui/town/portrait_view.gd` | At each change of speaker both portraits were shown again from nothing on swapped sides, so for a third of a second two portraits ghosted through each other. Speakers now keep their sides; the one who spoke stays as the listener. The exchange is timed on game time, not the wall clock. | `tests/ui/test_dialogue_presentation.gd` (three new tests) |
| `world/town_player.gd` | The hero could walk to 0.6 m from a person's middle and cover them from the camera, and a talk began from there. He now keeps 0.85 m from people he can talk to, and when a talk starts he steps to the side of them, turns to face them, and they turn to face him. | `tests/world/test_dec18_talk_stance.gd` (six tests), `tests/world/talk_stance_scene.gd` |
