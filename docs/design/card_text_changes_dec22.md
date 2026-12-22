# Card changes, Dec 22 (for the Google Sheet)

## Card sheet

| Card ID | Column | Was | Now |
|---|---|---|---|
| GB-07 | Card Text/Effect | Whenever you use an Ingredient, put a buff on target unit you control. Do this only once per turn. | Whenever you use an Ingredient, put a buff on target unit you control. |
| GRB-03 | Card Text/Effect | At the start of your turn, create an Ingredient, a Garbage, or an Iron. | At the start of your turn, create an Ingredient, a Garbage, and an Iron. |
| NBR-06 | Name | Zombie Apocalypse Drill | Apocalypse Drill |
| NBR-03 | Card Text/Effect | Destroy target unit. Its controller creates a Garbage. You create an Iron and a Red Tape. | Destroy target unit, Wonder or Tool. Its controller creates a Garbage. You create an Iron and a Red Tape. |
| GRN-05 | Cost | 2(G)(R)(N) | 1(G)(R)(N) |

Everything else on these five rows is unchanged: the IDs, types, rarities, flavour text and art notes; Bulking Program still costs 2(G)(B), County Fairgrounds 1(G)(R)(B), Demolition Permit and the Drill 2(N)(B)(R); the Drill's effect and the Compost Cycle's text are as they were.

The game's own copy of the sheet (`data/source/card_list.csv`) already has these five edits.

## Notes on each

- **Bulking Program (GB-07).** Every Ingredient used gives a buff, also when several are used for one cost (the Meatloaf Mold's two give two buffs). You choose the unit for each buff. Nothing can loop: no card uses an Ingredient by itself, so it stops when you have no Ingredients left.
- **County Fairgrounds (GRB-03).** One of each, every turn, with no choice to make.
- **Apocalypse Drill (NBR-06).** Name only. The card keeps its ID, so saves, decks and loadouts that hold it need no change (tested).
- **Demolition Permit (NBR-03).** It can now be aimed at any unit, Wonder or Tool on either side; not at Infrastructure, set Traps or resources. The destroyed card goes to its owner's Refuse Pile (a token leaves the game); a Tool's unit stays and loses the Tool's bonus. Whoever controlled the destroyed card creates the Garbage.
- **The Great Compost Cycle (GRN-05).** Four energy in all instead of five.

Nothing on the token, item or equipment sheets changed on Dec 22.
