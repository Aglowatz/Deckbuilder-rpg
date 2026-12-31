# Soak bot, seed 6, window (1920, 1061), 1500 s, 1961 steps

Segments: { "title": 1, "fight": 2, "shuffle": 1, "zone_draft": 2, "save": 2, "town": 2, "zone": 1, "dungeon": 2, "newgame": 1 }

| # | Kind | Segment | Step | Seen | Problem | Frame |
|---|---|---|---:|---:|---|---|
| 1 | error | zone_draft | 1882 | 1 | Invalid call. Nonexistent function 'set_location' in base 'Nil'. (town_scene.gd:3604 in TownScene._refresh_objective) <- town_scene.gd:3604 _refresh_objective <- town_scene.gd:3595 _close_overlay <- town_scene.gd:3582 _open_overlay <- town_scene.gd:3706 _open_draft <- dev_actions.gd:751 draft <- soak_bot.gd:234 _segment_zone_draft | error_01_zone_draft.jpg |
| 2 | error | zone_draft | 1882 | 1 | Invalid call. Nonexistent function 'set_gold' in base 'Nil'. (town_scene.gd:3596 in TownScene._close_overlay) <- town_scene.gd:3596 _close_overlay <- town_scene.gd:3582 _open_overlay <- town_scene.gd:3706 _open_draft <- dev_actions.gd:751 draft <- soak_bot.gd:234 _segment_zone_draft <- soak_bot.gd:453 _explore | error_02_zone_draft.jpg |
| 3 | error | zone_draft | 1882 | 1 | Cannot call method 'add_child' on a null value. (town_scene.gd:3585 in TownScene._open_overlay) <- town_scene.gd:3585 _open_overlay <- town_scene.gd:3706 _open_draft <- dev_actions.gd:751 draft <- soak_bot.gd:234 _segment_zone_draft <- soak_bot.gd:453 _explore <- ui_driver.gd:22 seconds | error_03_zone_draft.jpg |
