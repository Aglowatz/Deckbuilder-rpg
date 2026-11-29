# Soak bot, seed 5, window (1920, 1061), 1500 s, 2202 steps

Segments: { "dungeon": 3, "shuffle": 1, "save": 2, "town": 3, "zone_draft": 1, "zone": 1, "fight": 2, "title": 1, "newgame": 1 }

| # | Kind | Segment | Step | Seen | Problem | Frame |
|---|---|---|---:|---:|---|---|
| 1 | offscreen | dungeon | 45 | 1 | FancyButton 'Fast travel...' (MapFastTravel) runs off the screen ([P: (1579.9, 1050.7), S: (270.9, 39.2)]) | offscreen_01_dungeon.jpg |
| 2 | error | shuffle | 437 | 1 | Invalid access to property or key 'hp' on a base object of type 'Nil'. (zone_scene.gd:2557 in BuffetScene._close_overlay) <- zone_scene.gd:2557 _close_overlay <- zone_scene.gd:2543 _open_overlay <- zone_scene.gd:1269 _process | error_02_shuffle.jpg |
| 3 | error | zone_draft | 1000 | 1 | Invalid type in function '_text_of' in base 'Node (soak_bot.gd)'. The Object-derived class of argument 1 (previously freed) is not a subclass of the expected argument class. (soak_bot.gd:726 in _try_close) <- soak_bot.gd:726 _try_close <- ui_driver.gd:22 seconds | error_03_zone_draft.jpg |
| 4 | error | fight | 1590 | 1 | Invalid access to property or key 'hp' on a base object of type 'Nil'. (zone_scene.gd:2557 in GainlandsScene._close_overlay) <- zone_scene.gd:2557 _close_overlay <- zone_scene.gd:2543 _open_overlay <- zone_scene.gd:1269 _process | error_04_fight.jpg |
| 5 | error | title | 1633 | 9 | Error calling deferred method: 'GDScript::_apply_later': Cannot convert argument 1 from Object to Object. (message_queue.cpp:220 in _call_function) | error_05_title.jpg |
