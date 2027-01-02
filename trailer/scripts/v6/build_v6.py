"""Trailer V6, "longer shots": writes the edit files from one table of cuts.

    python trailer/scripts/v6/build_v6.py   -> trailer/edits/v6_master_60s.json, v6_master_60s_altmusic.json, v6_teaser_30s.json

The brief is docs/trailer/v6_brief.md. Every cut is given in BEATS of the score (trailer/music/v6/trailer_v6.py: 132 BPM, a beat =
300/11 frames = 0.4545 s; beat 0 is the first frame) and in FRAMES of the take it shows (counted from the first frame of the take's
film in trailer/_capture/shots; the takes' own `mark`s are used where a play has one, so a take filmed again keeps its cut).

Master: 143 beats, 3,900 frames, 65.0 s, 23 clips.   Teaser: 66 beats, 1,800 frames, 30.0 s, 10 clips.

The two masters differ only in the score (A: orchestra, B: chamber arrangement): the cut and every sound but the music are the same.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
FPS = 60
BPM = 132.0

END_CARD = {'tagline': 'A single-player deckbuilding RPG adventure', 'cta': 'Wishlist now on Steam', 'note': 'Coming soon to Steam'}
CARDS = '330+ cards'      # tools/trailer/v6/v6_facts.gd counts 335 collectible cards (Jan 2): never more than the real count

SFX = 'assets/audio/sfx'
WORLD = {'stem': 'ambience', 'gain_db': 0.0}
ICONS = {'beefcake': 'ICON-B.png', 'gourmand': 'ICON-G.png', 'refusemancer': 'ICON-R.png', 'necrocrat': 'ICON-N.png'}
PATHS = [{'name': 'Beefcakes', 'icon': ICONS['beefcake'], 'color': 'beefcake'}, {'name': 'Gourmands', 'icon': ICONS['gourmand'], 'color': 'gourmand'},
         {'name': 'Refusemancers', 'icon': ICONS['refusemancer'], 'color': 'refusemancer'}, {'name': 'Necrocrats', 'icon': ICONS['necrocrat'], 'color': 'necrocrat'}]


def F(beat):
    """The frame a beat of the score falls on."""
    return int(round(beat * 60.0 / BPM * FPS))


def clip(shot, start, end, src, **more):
    """Frames [start, end) of the trailer show the take from its frame `src` on (at `speed`)."""
    speed = more.pop('speed', 1.0)
    frames = end - start
    entry = {'shot': shot, 'in': round(src / FPS, 4), 'out': round((src + frames * speed) / FPS, 4)}
    if speed != 1.0:
        entry['speed'] = speed
    entry.update(more)
    entry['_start'] = start
    entry['_end'] = end
    return entry


def card(kind, start, end, **more):
    entry = {'card': kind, 'duration': round((end - start) / FPS, 4), '_start': start, '_end': end}
    entry.update(more)
    return entry


def cap(start, end, text, sub=None, kind='line', position='bottom', color=None, **more):
    entry = {'at': round(start / FPS, 4), 'for': round((end - start) / FPS, 4), 'text': text, 'kind': kind, 'position': position}
    if sub:
        entry['sub'] = sub
    if color:
        entry['color'] = color
    entry.update(more)
    return entry


def path_cap(start, end, path, name, parts):
    """A Path's name (large, its colour, its icon) with its tagline in parts: (text, frame of the trailer it appears on)."""
    return cap(start, end, name, kind='path', position='top', color=path, icon=ICONS[path],
               parts=[{'text': text, 'at': round((at - start) / FPS, 4)} for text, at in parts])


def marks(shot):
    with open(os.path.join(REPO, 'trailer', '_capture', 'shots', f'{shot}.json'), encoding='utf8') as handle:
        return {name: round(value * FPS) for name, value in json.load(handle).get('marks', {}).items()}


def sound(at_frame, file, onset=0.0, gain_db=0.0, stem='hits'):
    return {'file': f'{SFX}/{file}', 'at': round(at_frame / FPS, 4), 'onset': onset, 'gain_db': gain_db, 'stem': stem}


DISSOLVE = {'transition': 'crossfade', 'fade': 0.3}


def finish(name, total, timeline, v6, notes, music_file):
    at = 0
    for entry in timeline:
        assert entry['_start'] == at, f"{name}: a gap or overlap at frame {at} (the next cut starts at {entry['_start']})"
        at = entry['_end']
        del entry['_start'], entry['_end']
    assert at == total, f'{name}: {at} frames, not {total}'
    v6['frames'] = total
    edit = {
        'name': name,
        'notes': notes,
        'fps': FPS,
        'shots': 'trailer/shots/shots_v6.json',
        'music': {'file': music_file, 'start': 0, 'bpm': 132, 'beat_offset': 0, 'volume': 1.0,
                  'why': 'the V6 score (trailer/music/v6/trailer_v6.py). The render lays the mix of trailer/scripts/v5/mix.py under the picture; this entry names the score for the record.'},
        'snap': False,
        'loudness': -14,
        'out': f'builds/trailers/v6/{name}',
        'timeline': timeline,
        'v6': v6,
    }
    path = os.path.join(REPO, 'trailer', 'edits', f'{name}.json')
    with open(path, 'w', encoding='utf8', newline='\n') as handle:
        json.dump(edit, handle, indent=2, ensure_ascii=False)
        handle.write('\n')
    cuts = len(timeline) - 1
    soft = sum(1 for entry in timeline if entry.get('transition') == 'crossfade')
    print(f'{path}: {len(timeline)} clips ({cuts - soft} cuts and {soft} dissolves), {total} frames, {total / FPS:.2f} s, {total / FPS / len(timeline):.2f} s a clip')


# ---- the takes: the frames that matter in each (from the takes' own marks, and from reading their frames) --------------------------
TUNE = {
    'town': 14,                      # the hero walks through the town square (a cone-shaped prop comes into view near frame 120)
    'giant_land': 276, 'giant_victory': 1020,
    'gain': 150, 'dump': 120, 'dna': 120,
    'buffet': 14,                    # the Buffet: the hero walks in before any speech bubble opens
    'lay_slam': 165,                 # Mass Layoffs lands in the middle of the board
    'pump_lead': -100, 'pump_tail': 100,   # the board clip: from the Iron being picked up (frames before the `iron1` mark) to the hit (after `attack`)
    'bake': 85, 'bake_teaser': 215,
    'rec': 215, 'rec_speed': 1.27, 'rec_teaser': 380, 'rec_teaser_speed': 1.1,   # the board for a second, the Recycling Center, the card back in hand and played
    'pack': 255, 'pack_speed': 1.25, 'pack_teaser': 300, 'pack_teaser_speed': 1.2,
    'quest': 59, 'map': 198, 'dwin': 395, 'dwin_speed': 1.3, 'draft': 152, 'book': 30,
    'levelup': 392, 'char': 340, 'kitchen': 112, 'kitchen_speed': 1.5,
    'stamp_gain': 2.0, 'game_gain': 4.0,     # the game's own sounds sat 13 to 15 dB under the score at 1.0; 4.0 lets the cards and hits be heard
}


def beef_board(k, frames):
    """The Beefcake board clip: from the Iron being picked up to the hit that wins, fitted to `frames` by speed."""
    src = k['pump']['iron1'] + TUNE['pump_lead']
    last = k['pump']['attack'] + TUNE['pump_tail']
    speed = round(max(1.0, (last - src) / frames), 3)
    return src, speed


def master(score):
    k = {'pump': marks('v6_pump'), 'rec': marks('v6_recycle'), 'bake': marks('v5_bake'), 'choice': marks('v5_pathchoice')}
    t = []
    # 1. WELCOME (0 - 6.8 s): the hero in the town, then a battle held until a big play lands
    t.append(clip('v4_walk_town', 0, F(3), TUNE['town'], v6=dict(WORLD, push=0.03)))
    t.append(clip('v4_giant', F(3), F(15), TUNE['giant_land'] - (F(8.5) - F(3))))
    # 2. THE SET-UP (6.8 - 12.3 s): the broken land before the Capital, then the four Paths together
    t.append(card('title', F(15), F(27), **DISSOLVE))
    # 3. CHOOSE (12.3 - 15.9 s): the Path choice screen; the pick falls on beat 32
    t.append(clip('v5_pathchoice', F(27), F(35), k['choice']['pick'] - (F(32) - F(27))))
    # 4. THE FOUR FACTIONS (15.9 - 37.7 s), twelve beats each: the zone for two beats, then one unbroken stretch of the board
    pump_src, pump_speed = beef_board(k, F(47) - F(37))
    t.append(clip('v4_walk_gain', F(35), F(37), TUNE['gain'], v6=WORLD))
    t.append(clip('v6_pump', F(37), F(47), pump_src, speed=pump_speed, **DISSOLVE))
    t.append(clip('v4_walk_buffet', F(47), F(49), TUNE['buffet'], v6=WORLD))
    t.append(clip('v5_bake', F(49), F(59), TUNE['bake'], **DISSOLVE))
    t.append(clip('v4_walk_dump', F(59), F(61), TUNE['dump'], v6=WORLD))
    t.append(clip('v6_recycle', F(61), F(71), TUNE['rec'], speed=TUNE['rec_speed'], **DISSOLVE))
    t.append(clip('v4_walk_dna', F(71), F(73), TUNE['dna'], v6=WORLD))
    t.append(clip('v4_layoffs', F(73), F(83), TUNE['lay_slam'] - (F(78) - F(73)), **DISSOLVE))
    # 5. BUILD YOUR COLLECTION (37.7 - 48.6 s)
    t.append(clip('v5_pack', F(83), F(88), TUNE['pack'], speed=TUNE['pack_speed']))
    t.append(clip('v5_quest', F(88), F(92), TUNE['quest']))
    t.append(clip('v5_map', F(92), F(95), TUNE['map']))
    t.append(clip('v6_dwin', F(95), F(99), TUNE['dwin'], speed=TUNE['dwin_speed']))
    t.append(clip('v4_draft', F(99), F(102), TUNE['draft']))
    t.append(clip('v5_book', F(102), F(107), TUNE['book']))
    # 6. MASTER IT (48.6 - 59.5 s)
    t.append(clip('v5_levelup', F(107), F(111), TUNE['levelup']))
    t.append(clip('v5_character', F(111), F(115), TUNE['char']))
    t.append(clip('v5_kitchen_b', F(115), F(120), TUNE['kitchen'], speed=TUNE['kitchen_speed']))
    t.append(clip('v4_giant', F(120), F(131), TUNE['giant_victory'] - (F(128) - F(120))))
    # 7. THE END CARD (59.5 - 65.0 s)
    t.append(card('end', F(131), F(143)))

    iron = F(37) + round((k['pump']['iron1'] - pump_src) / pump_speed)
    bake = F(49) + (k['bake']['bake'] - TUNE['bake'])
    back = F(61) + round((k['rec']['returned'] - TUNE['rec']) / TUNE['rec_speed'])
    c = [
        cap(F(0.5), F(15) - 4, 'The Wayward Path', kind='title', position='top', over='Welcome to', sub='A single-player deckbuilding RPG adventure', sub_at=round((F(7) - F(0.5)) / FPS, 4)),
        cap(F(15) + 8, F(19.5) - 4, 'Pathordia has been divided.'),
        cap(F(19.5) + 4, F(27) - 4, 'Only you can bring the Paths together\nand save the kingdom.'),
        cap(F(27) + 6, F(35) - 4, 'Choose your starting Path.', sub='Unite the factions that govern Pathordia.', sub_at=1.3),
        path_cap(F(35) + 2, F(47) - 4, 'beefcake', 'Beefcakes', [('Pump iron.', F(35) + 20), ('Get stronger.', iron)]),
        path_cap(F(47) + 2, F(59) - 4, 'gourmand', 'Gourmands', [('Create Ingredients.', F(47) + 20), ('Cook up Golems.', bake)]),
        path_cap(F(59) + 2, F(71) - 4, 'refusemancer', 'Refusemancers', [('Recycle Garbage.', F(59) + 20), ('Keep the kingdom running.', back)]),
        path_cap(F(71) + 2, F(83) - 4, 'necrocrat', 'Necrocrats', [('File...', F(71) + 20), ('paperwork?', F(78))]),
        cap(F(83) + 4, F(88) - 3, 'Open packs.'),
        cap(F(88) + 3, F(92) - 3, 'Help the people of Pathordia.'),
        cap(F(92) + 3, F(99) - 3, 'Defeat dungeons.'),
        cap(F(99) + 3, F(102) - 3, 'Win drafts.'),
        cap(F(102) + 3, F(107) - 3, 'Build your collection:', sub=CARDS, sub_at=0.45),
        cap(F(107) + 3, F(111) - 3, 'Level up.'),
        cap(F(111) + 3, F(115) - 3, 'Gear up.'),
        cap(F(115) + 3, F(120) - 3, 'Combine Paths.'),
        cap(F(120) + 8, F(131) - 6, 'Master the cards\nand save the kingdom.'),
    ]
    stop = F(76.45) / FPS
    v6 = {
        'score': score,
        'setup': {'image': 'LOAD-CAPITAL.jpg', 'icons_at': round((F(19.5) - F(15)) / FPS, 4), 'paths': PATHS},
        'captions': c,
        'end_card': END_CARD,
        'sounds': [sound(F(78), 'necro/stamp_04.wav', gain_db=TUNE['stamp_gain'], stem='stamp'), sound(F(78), 'hit/heavy_02.wav', gain_db=-7.0, stem='stamp')],
        'ducks': [],
        # the pause before "paperwork?": the score stops itself on beat 76; the game's own sound is closed until the stamp
        'silences': [{'from': round(stop, 4), 'to': round(F(78) / FPS - 0.02, 4), 'stems': ['ambience', 'ui', 'hits']}],
        'game_gain_db': TUNE['game_gain'],
        'score_gain_db': 0.0,
        'ceiling_db': -2.2,
    }
    return t, v6


def teaser(score):
    k = {'pump': marks('v6_pump'), 'rec': marks('v6_recycle'), 'bake': marks('v5_bake')}
    t = []
    board = {'formats': {'vertical': {'zoom': 1.0}}}
    t.append(clip('v4_walk_town', 0, F(2), TUNE['town'], v6=dict(WORLD, push=0.03)))
    t.append(clip('v4_giant', F(2), F(9), TUNE['giant_land'] - (F(5.5) - F(2)), v6=board))
    pump_src = k['pump']['iron1'] + 12
    pump_speed = round((k['pump']['attack'] + 92 - pump_src) / (F(15) - F(9)), 3)
    t.append(clip('v6_pump', F(9), F(15), pump_src, speed=pump_speed, v6=board))
    t.append(clip('v5_bake', F(15), F(21), TUNE['bake_teaser'], v6=board))
    t.append(clip('v6_recycle', F(21), F(27), TUNE['rec_teaser'], speed=TUNE['rec_teaser_speed'], v6=board))
    t.append(clip('v4_layoffs', F(27), F(36), TUNE['lay_slam'] - (F(31) - F(27)), v6=board))
    t.append(clip('v5_pack', F(36), F(40), TUNE['pack_teaser'], speed=TUNE['pack_teaser_speed']))
    t.append(clip('v5_book', F(40), F(44), TUNE['book'], v6={'formats': {'square': {'focus': [0.62, 0.5]}, 'vertical': {'focus': [0.62, 0.5]}}}))
    t.append(clip('v4_giant', F(44), F(55), TUNE['giant_victory'] - (F(52) - F(44)), v6=board))
    t.append(card('end', F(55), F(66)))

    iron = F(9) + round((k['pump']['iron1'] - pump_src) / pump_speed)
    c = [
        cap(F(0.5), F(9) - 4, 'The Wayward Path', kind='title', position='top', over='Welcome to', sub='A single-player deckbuilding RPG adventure', sub_at=round((F(4) - F(0.5)) / FPS, 4)),
        path_cap(F(9) + 2, F(15) - 4, 'beefcake', 'Beefcakes', [('Pump iron.', F(9) + 10), ('Get stronger.', F(9) + 50)]),
        path_cap(F(15) + 2, F(21) - 4, 'gourmand', 'Gourmands', [('Create Ingredients.', F(15) + 10), ('Cook up Golems.', F(15) + 50)]),
        path_cap(F(21) + 2, F(27) - 4, 'refusemancer', 'Refusemancers', [('Recycle Garbage.', F(21) + 10), ('Keep the kingdom running.', F(21) + 60)]),
        path_cap(F(27) + 2, F(36) - 4, 'necrocrat', 'Necrocrats', [('File...', F(27) + 14), ('paperwork?', F(31))]),
        cap(F(36) + 3, F(40) - 3, 'Open packs.'),
        cap(F(40) + 3, F(44) - 3, 'Build your collection:', sub=CARDS, sub_at=0.4),
        cap(F(44) + 8, F(55) - 6, 'Master the cards\nand save the kingdom.'),
    ]
    stop = F(29.95) / FPS
    v6 = {
        'score': score,
        'captions': c,
        'end_card': END_CARD,
        'sounds': [sound(F(31), 'necro/stamp_04.wav', gain_db=TUNE['stamp_gain'], stem='stamp'), sound(F(31), 'hit/heavy_02.wav', gain_db=-7.0, stem='stamp')],
        'ducks': [],
        'silences': [{'from': round(stop, 4), 'to': round(F(31) / FPS - 0.02, 4), 'stems': ['ambience', 'ui', 'hits']}],
        'game_gain_db': TUNE['game_gain'],
        'score_gain_db': 0.0,
        'ceiling_db': -2.2,
    }
    return t, v6


NOTES = ('Trailer V6, "longer shots" (docs/trailer/v6_brief.md). Written by trailer/scripts/v6/build_v6.py: change the table there, not this '
         "file. Every battle clip is a legal game played forward from a campaign fixture (trailer/shots/shots_v6.json gives each take's "
         'seed and what is staged). Captions were checked against the game (docs/overnight_report.md, Trailer V6): 335 collectible cards, so "330+".')

if __name__ == '__main__':
    out = 'trailer/music/out/v6'
    for name, make, total, music in (('v6_master_60s', master, F(143), 'V6-MASTER-A'), ('v6_master_60s_altmusic', master, F(143), 'V6-MASTER-B'), ('v6_teaser_30s', teaser, F(66), 'V6-TEASER-A')):
        timeline, v6 = make(f'{out}/{music}-score.wav')
        finish(name, total, timeline, v6, NOTES, f'{out}/{music}-score.ogg')
