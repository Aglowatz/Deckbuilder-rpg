# Wordings to copy into the Google Sheet (Dec 3)

The sheet's CSV in the repository (`data/source/card_list.csv`) already carries the three card wordings of Nov 29 night; **your
Google Sheet does not**, and the next export of the sheet will undo them unless it gets them too. Everything else changed today
lives outside the card sheet (the list is below so you know what a player now reads).

## 1. Card sheet: three cells to change

| ID | Card | Column "Card Text/Effect": old | New |
|---|---|---|---|
| N-18 | Requisition Form | As an additional cost to play this, use a Red Tape or Contract.<br><br>Draw 2 cards. | As an additional cost to play this, use a Red Tape or Contract.<br><br>**Draw two cards.** |
| NB-06 | Membership Cancellation | Destroy target tool or wonder. | **Destroy target Tool or Wonder.** |
| GB-09 | Recipe for Disaster | Use two Ingredients, destroy this Tool: deal 4 damage divided as you choose among any number of target units. | Use two Ingredients, destroy this Tool: **deal 4 damage divided among up to four target units. It finishes off what it can first.** |

Check: `python tools/card_audit/text_fixes.py` prints "changed 0 card texts" when the CSV has all three (it does).

## 2. Changed today, and not in the card sheet

| What | Where it lives | Old | New |
|---|---|---|---|
| **Heap of Rubbish** (the junk card of the Capital's Clutter rule; not in the sheets) | `core/data/card_importer.gd` | You lose 1 HP. Somebody has to take it out. | **Pay 1 to throw it away.** Somebody has to take it out. |
| Glossary and card tooltip: **Trap** | `ui/card/keyword_info.gd`, `ui/screens/glossary_panel.gd` | ...It springs automatically on your opponent's turn when its condition is met... | ...It springs by itself **whenever its condition is met, on either player's turn**... (the Glossary page adds: a trap that watches your own units can spring on your own turn) |
| Glossary: **Token** | `ui/screens/glossary_panel.gd` | A unit or object made by an effect instead of drawn from a deck... | **Everything on the table that is not a card and not a Resource:** a unit made by an effect (a Rat, a Golem, a token copy) and a Contract. A card that says "token" means any of these, and never a Resource. When a token leaves the table it is gone for good. |
| Glossary: **Resource** | `ui/screens/glossary_panel.gd` | A token in its own tray (Iron, Red Tape, Contract, Ingredient, Garbage)... | Iron, Red Tape, Ingredients and Garbage, in their own tray... **Resources are not tokens and not cards.** (A Contract sits in the same tray but is a token.) |
| Glossary and card tooltip: **Any number** (new) | `ui/card/keyword_info.gd` | - | You choose how many, from none to all you have: a pop-up asks when the card is played, and shows what each amount does. "Use X" works the same and needs at least one. A card that says "use all your..." takes every one, with no choice. |
| Equipment: **Dealer's Visor** | `core/draft/draft_gear.gd` | Max hand size +2. Start every duel with 2 extra HP. | Start every duel with 2 extra HP. |
| Equipment: **Fair-Play Badge** | `core/draft/draft_gear.gd` | Max HP +2. Max hand size +1. | Max HP +2. |
| Equipment: **Pantry Apron** | `core/data/progression_content.gd` | Start every duel with 2 Ingredients, and whenever you create Ingredients, create 1 extra. | ...create 1 extra **(so you start with 3)**. |

## 3. Checked today, and no wording changed

- **The trap cards.** None of the 42 says "on your opponent's turn" in its own text; only the Glossary did.
- **The token cards.** Waste Manager ("use a token"), Final Meal Request ("destroy a token you control"), Littering Citation
  ("when your opponent creates a token"), Something Out of Nothing, Staff Appreciation Dinner, The Eternal Kitchen, Madame
  Mortadella and the "whenever a token you control dies" cards keep their texts: the game now does what they say (a token is
  never a resource).
- **The "any amount" cards.** Sir Loin, Prime Cut ("use any number of Ingredients"), Mount Trashmore ("use any number of
  Garbage") and Grand Chef Escoffina ("use X Ingredients") keep their texts: the game now asks how many.

## 4. Dec 3 evening: six equipment texts (the owner's answers; brief `fable_dec03_sleeves_v2.md`)

| Piece | Where | Old text | New text |
|---|---|---|---|
| Equipment: **Dealer's Visor** | `core/draft/draft_gear.gd` | Start every duel with 2 extra HP. | You can see the top card of your deck. |
| Equipment: **Fair-Play Badge** | `core/draft/draft_gear.gd` | Max HP +2. | Draw an extra card on your third turn. |
| Equipment: **Lucky Sock** | `core/data/expansion_gear.gd` | Start every duel with 2 extra HP. | Max HP +2. |
| Equipment: **Lucky Dice** | `core/data/expansion_gear.gd` | Start every duel with 1 extra HP, and draw an extra card on your first turn. | Max HP +1, and draw an extra card on your first turn. |
| Equipment: **Lucky Pack Wrapper** | `core/data/expansion_gear.gd` | Start every duel with 1 extra HP. Gain 10% more XP from everything. | Max HP +1. Gain 10% more XP from everything. |
| Equipment: **Steady Sandals** | `core/draft/draft_gear.gd` | Max HP +1. Start every duel with 2 extra HP. | Max HP +2. Restore 1 HP at the start of each duel. |

No piece says "Start every duel with N extra HP" any more (a test). The Pantry Apron keeps its 3 Ingredients.
