# The story and quest check (Dec 5 night, Part D2)

The brief: read every quest (title, steps, descriptions, rewards) and every line of dialogue for old names, steps that point at places or
people that have moved, quests with no marker, no completion or no reward, contradictions and typos; check automatically that every quest
can start and finish, every step has a target that exists and every quest giver shows the right marker; fix only what is wrong, in your
wording, and list every change.

## What was read, and how

| What | How many | How |
|---|---:|---|
| Dialogue lines (story files, scenes, barks, boss intros, fight scripts, dungeon text, quest text) | 4,951 | `node tools/export_dialogue.js` (the same export as the dialogue workbooks), then searched and read |
| Every player-facing string of the game (the lines above, cards, equipment, items, feats, bestiary, loading tips, glossary, and every sentence in the UI and world code) | 27,061 | `python tools/story_quest_check.py <export.csv>` (new tonight; read-only) |
| The quest text in full, read by eye | 363 lines, 56 quests | titles, summaries, every step and every "where to go" hint |

Searched for: the old names you named (Patchwork as the kingdom, Colorless, Ratatouille), every name on the canon file's banned list,
leftover words (TODO, PLACEHOLDER, lorem, TBD), doubled words, space before punctuation, common misspellings, and every rare word one
letter away from a common one (the usual shape of a typo).

## Findings

**No typo was found in any player-facing text.** Every one-letter near-miss (437 of them) is a real word ("chalky", "gloat", "fudge"),
and the only lower-case "i" lines are Kyle's, written that way on purpose. The only "???" are on purpose too (the Gourmand flavour joke and
the locked-vendor tip).

**Old names in player text: none.**
- **Colorless**: once, in the Glossary's Pathless entry, on purpose ("it used to be called Colorless"). Everywhere else it is an internal id
  (`colorless_regime`, the palette key), never shown.
- **Ratatouille**: nowhere.
- **Patchwork**: never as the kingdom. It is left in two places as an ordinary word: the Verdant Dump's sign "THE PATCHWORK FIELDS" (a
  patchwork of plots: "Every patch grows something different") and the Patchwork Body token that Body-builder (N-04) makes ("create
  a 2/2 Patchwork Body token", text your Google Sheet holds). Your Nov 21 rule was about the kingdom; both are kept (decision below if you
  want them gone).

**Quests: none without a marker, an ending or a reward.** All 56 quests have a title, a summary, steps that each say what to do, a giver
with a marker spot (or start by themselves), a hand-in or an "on completion" ending, and a reward. By design, four start from a
discovery rather than an NPC (Under the Capital, The Oldest Trick in the Book, The Four Seals, The Water Under the Well), and two of
those pay through their last fight rather than a quest reward (Shiro Swindle's hoard; the Warden of the Four Seals' cellar); the test names them. The places the hints name match the
game's current layout as far as the automated checks reach (the quest audit checks every giver, hand-in and step target exists and is
declared by a world script; the marker and hand-in probes walk to them).

**Two stale entries in the canon quick reference (`docs/design/canon.md`), fixed there** (it is the reference the tests and future
passes read; nothing in the game changed):
1. It still said the kingdom is **Patchwork** and "Pathwork appears only in the Pathwork Throne". You made it **Pathwork** on Nov 21, and
   the game says Pathwork everywhere. The table now says Pathwork.
2. **"Grand Clashatorium"** was on its banned-names list (from Oct 19). It is the arena's name again in your own Dec 3 and Dec 4 briefs, the
   Batch 23 sleeve and the release notes; it came off the list.

**Contradictions between story beats:** none found in the quest text or the lines read for this check. (The story bots play every main
beat in order each night and are part of the checks.)

## Changes made

| Where | Was | Now | Why |
|---|---|---|---|
| `docs/design/canon.md`, the names table | Kingdom: Patchwork; "Pathwork" only in the throne's name | Kingdom: Pathwork (your Nov 21 rule) | the reference was stale |
| `docs/design/canon.md`, banned names | "Grand Clashatorium" banned | allowed (the arena's name) | it is in use again by your choice |

**No line of dialogue, quest text, card or UI text was changed by this check**, so there is nothing to revert. (The night's other new or
changed lines - the new hints, the bug report form, the backup screen and Farm-to-Table Chef's text - are in `docs/dialogue/dec05n_lines.csv`.)

## The automated checks

| Check | Where | Result |
|---|---|---|
| Every quest can start and finish; every step's target, giver and hand-in exists; no prerequisite cycle; no step waits on a flag nothing sets | `tests/core/quests/test_quest_audit.gd` (`bash tools/quest_audit.sh` writes `docs/quests/quest_audit.md`) | in the night's test run (see the report) |
| Every quest has words, steps, an ending and a reward; every giver and hand-in has a marker spot; no old name in quest text; the canon file names the kingdom the game uses | `tests/core/quests/test_dec05n_quest_check.gd` (new, 4 tests) | in the night's test run |
| No banned old name in any player text | `tests/test_dialogue_quality.gd` | in the night's test run |
| Every quest giver shows the right marker over their head | `bash tools/run_marker_probe.sh` | in the night's probes |
| Every quest hands in where its marker says | `bash tools/run_quest_handin_probe.sh` | in the night's probes |
| The text sweep | `python tools/story_quest_check.py <export.csv> --md=<out>` | 0 typos, 0 old names in player text |
