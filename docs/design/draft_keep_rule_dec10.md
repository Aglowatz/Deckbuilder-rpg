# The draft keep rule (Dec 10, Part D2)

After a full win at any draft, one drafted card is kept. Which cards can be kept:

| Card | Can it be kept? | What the keep screen says |
|---|---|---|
| A card that packs or Auntie Alembic can give (every card not listed below), of one or two Paths | **Yes**, whether or not you own a copy | - |
| A card of three or four Paths, before Primm is defeated | No | "Sealed: cards of three or four Paths are sealed until Primm is defeated." (tag: Sealed) |
| A card of three or four Paths, after Primm is defeated | Yes (unless it is in the list below and not earned) | - |
| A reward-locked card you have not earned yet (the list below) | No | "Not unlocked yet: earn your first copy to keep it." and where it is earned (tag: Not unlocked yet) |
| A reward-locked card you have earned once | Yes | - |
| A foe's own card (the second list below) | Never | "A foe's own card: it can't be kept." (tag: A foe's card) |

One function decides for every draft mode: `Session.draft_keep_block(card_id)` (`app/game_session.gd`). Tests: `tests/test_dec09n_draft_keep.gd`.

## Reward-locked cards (26): "Not unlocked yet" until earned

| Id | Card | Earned from |
|---|---|---|
| B-28 | Portal-Ripping Titan | A hidden chest in the Gainlands |
| B-30 | Barbell of the Ancients | Mount Swolympus (the Ancient Spotter) or the Capital quest The Wheel Never Stops |
| B-32 | The Big Unit | The House of Gains, first clear (Chancellor Clench) |
| B-37 | Baron Quadzilla, Lord of Leg Day | The Iron Cave (signature card; then the Gainlands shop) |
| C-21 | Old Kingdom Banner | The Forgotten Vault under Crosspath |
| C-29 | The Wanderer | The Old Service Tunnels (Enforcer Sergeant Scuff) or a hidden chest in Crosspath |
| C-34 | The Harmony Engine | Primm's card pick (Primm's Castle) |
| C-36 | Announcer Grand Bellows | The Arena's Diamond tier (then the Crosspath card vendor) |
| C-40 | Trey Pickett | Trey Pickett's quest Last Pick, Best Pick (win all four zone drafts) |
| G-27 | Toro Toro | The Raw Deal (the Itamae Supreme) |
| G-28 | Chef de Golem | The Doppelganger's card pick (the Test Kitchen) |
| G-30 | The Infinite Pantry | The Paste Works (Colonel Crumb) |
| G-31 | Recipe for Wonder | The Capital quest The Recipe Box |
| G-33 | Grand Chef Escoffina | The Test Kitchen, first clear (the Doppelganger) |
| N-19 | Resting In Peace Clause | Mortimer Grimsby's card pick (the Hall of Final Approvals) |
| N-28 | Lich of Accounts Payable | The Capital quest Form 27-B/6: A Burial Permit |
| N-29 | Mass Layoffs | The Hall of Final Approvals, first clear (Mortimer Grimsby) |
| N-30 | Betty Bones, Surly Secretary | The Waiting Room of Eternity (signature card; then its zone's shop) |
| NB-17 | Iron Filing Clerk | Chancellor Clench's card pick (the House of Gains) |
| P4-01 | Champion of the Four Paths | The Path-ology Lab (Dr. Siphon) |
| P4-02 | Reunion of the Paths | Primm's Castle, first clear (Primm) |
| P4-04 | Octavia Eightfold | The Shuffle House quest Lost in the Halls (clear the Shuffled Halls) |
| R-27 | Raccoon | The Trash Panda Throne (His Majesty the Raccoon) |
| R-29 | Mount Trashmore | Compostella's card pick (the Rotheart) |
| R-30 | The Mother Heap | The Capital quest Untidy |
| R-33 | Archdruid Compostella | The Rotheart, first clear (Compostella) |

## Foes' own cards (3): never kept

| Id | Card | Whose |
|---|---|---|
| N-33 | Mortimer Grimsby, CE-No | Mortimer Grimsby, CE-No / Echo of Mortimer Grimsby |
| NB-16 | Chancellor Clench, Iron Regent | Chancellor Clench, Iron Regent / Echo of Chancellor Clench |
| P4-03 | Mr. Tiggle, Rules Lawyer | Primm |
