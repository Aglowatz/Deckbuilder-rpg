# Card, token and rule-text changes, Dec 13 (for the Google Sheet)

## Card sheet

No card's text, cost, stats or rarity changed today.

## Token sheet

No token's row changed. For your notes only: the Warden's guardians in each trial are existing units, sent as tokens.

| Trial | Guardians, in the order the seal sends them |
|---|---|
| Beefcake | Gym Bro (`B-01`, a real card, sent as a token) x6, then Late-ish Courier (`B-07`) each turn |
| Gourmand | Sashimi Weenie (`T-03`) x2, Meatloaf Golem (`T-05`) x2, Cake Golem (`T-06`) x2, Chef's Masterpiece Golem (`T-18`) x2, then Wedding Cake Colossus (`T-07`) |
| Refusemancer | Rat (`T-02`), Goat (`T-04`), Poo Golem (`T-01`) x2, Compost Golem (`T-17`) x2, then Chef's Masterpiece Golem (`T-18`) |
| Necrocrat | Zombie Temp (`T-10`) x2, Zombie Rat (`T-11`) x2, Patchwork Body (`T-21`) x2, then Failed Experiment (`T-25`) |

Beefcake has no plain unit token, so its guardians are two real Beefcake cards. Chef's Masterpiece Golem stands in the
Refusemancer ladder because that Path has no plain token above 3/3.

## Rule texts (if the sheet has a rules or encounters tab)

| Where | Old | New |
|---|---|---|
| The Warden, new rule (one per trial) | (none) | **Beefcake Trial**: Only Beefcake cards may be played. (and Gourmand Trial, Refusemancer Trial, Necrocrat Trial, each in its Path's colour with its icon; it binds you and the Warden) |
| The Warden, guardians | The Seals Send Guardians: At the start of each of the Warden's turns a seal sends a guardian, each stronger than the last: from a 2/2 Zombie Rat up to a 8/8 Wedding Cake Colossus. | **Guardians Protect the Seals**: Each turn, the seal sends a guardian. |
| The Warden, Four Seals | Four Seals: The Warden's units get +1/+1. Only one may pass, and he is long dead. | **dropped** |
| The Warden, Setting Up | Its units do not attack in turns 1-2. | kept as it is (every boss has it) |
| The Warden, at half health | The Seal of Iron Breaks: At half health the first seal breaks and the Warden gathers the pieces: the next 3 damage to it is absorbed. | **The Seal Cracks**: At half health the seal cracks and the Warden gathers the pieces: the next 3 damage to him is absorbed. |
| The Warden, at a quarter health | The Last Seal: Near the end the last seal opens: the Warden's units get -1/-0 for the rest of the fight. (rule shown: Seals Spent) | **The Seal Gives Way**: Near the end the seal gives way: the Warden's units get -1/-0 for the rest of the fight. (rule shown: Seal Spent) |
| Hover on a card you can't play in a trial | (none) | Only Beefcake cards may be played in this trial. (the trial's Path) |
| Feat, The Hardest Duel | Beat the Warden of the Four Seals. | Pass all four of the Warden's trials. |
| Quest, The Four Seals, step 2 | Open the cellar of the Four Seals | Pass the Warden's four trials in the cellar of the Four Seals |

## The Warden's numbers (in code, not on the sheet)

| | Before | Beefcake Trial | Gourmand Trial | Refusemancer Trial | Necrocrat Trial |
|---|---:|---:|---:|---:|---:|
| HP | 30 | 14 | 18 | 22 | 22 |
| Deck | 47 cards, all four Paths | 22, Beefcake | 30, Gourmand | 30, Refusemancer | 30, Necrocrat |

Every line the Warden says, old and new: `docs/dialogue/dec13_lines.csv`.
