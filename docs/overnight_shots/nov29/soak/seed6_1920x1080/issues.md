# Soak bot, seed 6, window (1920, 1061), 1500 s, 2013 steps

Segments: { "title": 1, "fight": 2, "newgame": 1, "town": 3, "save": 2, "zone": 1, "zone_draft": 1, "shuffle": 1, "dungeon": 3 }

| # | Kind | Segment | Step | Seen | Problem | Frame |
|---|---|---|---:|---:|---|---|
| 1 | error | newgame | 64 | 6 | Invalid access to property or key 'item_slots' on a base object of type 'Nil'. (character_screen.gd:691 in CharacterScreen._on_item_slot_pressed) <- character_screen.gd:691 _on_item_slot_pressed <- character_screen.gd:337 <anonymous lambda> | error_01_newgame.jpg |
| 2 | error | newgame | 67 | 13 | Invalid call. Nonexistent function 'has_equipment_slot' in base 'Nil'. (character_screen.gd:768 in CharacterScreen._on_equipment_slot_pressed) <- character_screen.gd:768 _on_equipment_slot_pressed <- character_screen.gd:200 <anonymous lambda> | error_02_newgame.jpg |
| 3 | softlock | zone_draft | 986 | 1 | DraftHubScreen: 75 steps with nothing changing (13 buttons, Escape and every close button tried) | softlock_03_zone_draft.jpg |
