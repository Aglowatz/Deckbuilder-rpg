| Seed | Games | Of which | Ended | Over a cap | Chains cut | Actions over 20 s | Most turns | Longest game | Took |
|---:|---:|---|---:|---:|---:|---:|---:|---|---:|
| 9000 | 45 | 15 deck against deck, 15 Pantry Mimic (two copies), 15 castle and House of Gains rooms | 45 | 0 | 0 | 0 | 18 | 163.3 s (deck against deck, seed 9000 game 6) | 326 s |
| 9001 | 45 | 15 deck against deck, 18 Pantry Mimic (two copies), 12 castle and House of Gains rooms | 45 | 0 | 0 | 0 | 30 | 284.4 s (the Pantry Mimic, seed 9001 game 4) | 724 s |
| 9002 | 45 | 15 deck against deck, 15 Pantry Mimic (two copies), 15 castle and House of Gains rooms | 45 | 0 | 0 | 0 | 23 | 93.0 s (the Pantry Mimic, seed 9002 game 40) | 239 s |
| 9003 | 45 | 15 deck against deck, 16 Pantry Mimic (two copies), 14 castle and House of Gains rooms | 45 | 1 | 0 | 5 | 30 | 490.7 s (the Pantry Mimic, seed 9003 game 22) | 688 s |

The slow fight, alone (seed 9003, game 22: the Pantry Mimic with two copies against a Refusemancer token deck, 30 units against 19 by turn 49):

| When | Took | Actions over 20 s | One score of the board | One decision counted by nodes (skill 0 / 1 / 2) | One live attack decision (500 ms clock) |
|---|---:|---:|---:|---|---:|
| Before the fix | 490 s | 5 (23 to 28 s each) | 133 to 155 ms | 9 s / 23 s / 43 s | 3.9 to 4.4 s |
| After the fix | 187 s | 0 | about 15 ms (test board) | under 8 s at skill 2 (test) | not measured again |
