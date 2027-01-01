"""Trailer V5, "Welcome to Pathordia": writes the edit files from one table of cuts.

    python trailer/scripts/v5/build_v5.py     -> trailer/edits/v5_steam.json, v5_steam_wishlist.json, v5_social.json, v5_social_wishlist.json

The brief is docs/trailer/v5_brief.md. Every cut is given in FRAMES (60 a second): where it sits in the trailer and which frames of
which take it shows (counted from the first frame of the take's film in trailer/_capture/shots; the takes' own `mark`s are used where
a play has one, so a take that is filmed again keeps its cut). The grid is the score's: 150 BPM, a beat = 24 frames, a bar = 96.

Steam: 56 bars, 5,376 frames, 89.6 s.   Social: 19 bars, 1,824 frames, 30.4 s.

The one-line swap for the store page going live: CTA below ("Coming soon to Steam" -> "Wishlist on Steam"); both are written.
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
FPS = 60
BAR = 96

CTA = 'Coming soon to Steam'
CTA_LIVE = 'Wishlist on Steam'
END_CARD = {'tagline': 'A single-player deckbuilding adventure', 'promise': 'Build your deck. Remember the past. Save the kingdom.'}

# where the game draws your Path resources: the medallions under the turn panel
MEDAL_ORDER = ['Iron', 'Red Tape', 'Ingredients', 'Garbage']   # left to right, 55 px apart, the first centred on x 1671
SFX = 'assets/audio/sfx'
WORLD = {'stem': 'ambience', 'gain_db': 0.0}
ICONS = {'beefcake': 'ICON-B.png', 'gourmand': 'ICON-G.png', 'refusemancer': 'ICON-R.png', 'necrocrat': 'ICON-N.png'}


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


def card(start, end):
    return {'card': 'end', 'duration': round((end - start) / FPS, 4), '_start': start, '_end': end}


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


def medals(label, color, at=0, frames=None, hold=False):
    """The Path's own resource medallion of the same frame, magnified, at the right edge (Steam); lower right on the narrow formats."""
    cx = 1671 + MEDAL_ORDER.index(label) * 55
    src = [cx - 30, 634, 60, 70]

    def one(dst):
        inset = {'src': src, 'dst': dst, 'at': round(at / FPS, 4), 'label': label, 'color': color}
        if frames is not None:
            inset['for'] = round(frames / FPS, 4)
        if hold:
            inset['hold'] = True
        return inset
    return {'insets': [one([1676, 372, 210, 245])], 'formats': {'square': {'insets': [one([850, 700, 180, 210])]}, 'vertical': {'insets': [one([850, 1290, 180, 210])]}}}


def marks(shot):
    with open(os.path.join(REPO, 'trailer', '_capture', 'shots', f'{shot}.json'), encoding='utf8') as handle:
        return {name: round(value * FPS) for name, value in json.load(handle).get('marks', {}).items()}


def sound(at_frame, file, onset=0.0, gain_db=0.0, stem='hits'):
    return {'file': f'{SFX}/{file}', 'at': round(at_frame / FPS, 4), 'onset': onset, 'gain_db': gain_db, 'stem': stem}


def duck(at_frame, db=-4.0, hold=0.3):
    return {'at': round(at_frame / FPS, 4), 'db': db, 'hold': hold}


def merge(*parts):
    out = {}
    for part in parts:
        for key, value in part.items():
            if key == 'formats' and 'formats' in out:
                for name, framing in value.items():
                    out['formats'].setdefault(name, {}).update(framing)
            else:
                out[key] = value if key != 'formats' else {name: dict(framing) for name, framing in value.items()}
    return out


def finish(name, total, timeline, v5, notes, music_file):
    at = 0
    for entry in timeline:
        assert entry['_start'] == at, f"{name}: a gap or overlap at frame {at} (the next cut starts at {entry['_start']})"
        at = entry['_end']
        del entry['_start'], entry['_end']
    assert at == total, f'{name}: {at} frames, not {total}'
    v5['frames'] = total
    edit = {
        'name': name,
        'notes': notes,
        'fps': FPS,
        'shots': 'trailer/shots/shots_v5.json',
        'music': {'file': music_file, 'start': 0, 'bpm': 150, 'beat_offset': 0, 'volume': 1.0,
                  'why': 'the V5 score (trailer/music/trailer_v5.py). The V5 render lays the mix of trailer/scripts/v5/mix.py under the picture; this entry names the score for the record.'},
        'snap': False,
        'loudness': -14,
        'out': f'builds/trailers/v5/{name}',
        'timeline': timeline,
        'v5': v5,
    }
    path = os.path.join(REPO, 'trailer', 'edits', f'{name}.json')
    with open(path, 'w', encoding='utf8', newline='\n') as handle:
        json.dump(edit, handle, indent=2, ensure_ascii=False)
        handle.write('\n')
    print(f'{path}: {len(timeline)} cuts, {total} frames')


# ---- the takes: the frames that matter in each (from the takes' own marks, and from reading their frames) --------------------------

def keys():
    pump, bake, rec, kit = marks('v5_pump'), marks('v5_bake'), marks('v5_recycle'), marks('v5_kitchen')
    giant, lay = marks('v4_giant'), marks('v4_layoffs')
    return {
        'pump': pump, 'bake': bake, 'rec': rec, 'kit': kit, 'giant': giant, 'lay': lay,
        'recb': marks('v5_recycle_b'), 'choice': marks('v5_pathchoice'), 'pack': marks('v5_pack'), 'char': marks('v5_character'),
        'map': marks('v5_map'), 'quest': marks('v5_quest'), 'deck': marks('v4_deck_add'), 'puzzle': marks('v4_puzzle'),
    }


RED, BLUE, GREEN, VIOLET = '#E0321F', '#5AAAF2', '#58933B', '#9A5FC7'
BATTLE_V = {'formats': {'vertical': {'zoom': 1.0}}}


def steam(cta):
    k = keys()
    t = []
    # 1 Welcome (0 - 8.0 s): the hero in Crosspath, a hard cut to a full board attacking, the world again
    t.append(clip('v4_walk_town', 0, 96, TUNE['town_a'], v5=merge(WORLD, {'push': 0.04})))
    t.append(clip('v5_recycle_b', 96, 336, TUNE['recb_attack'], v5={'flash': True}))
    t.append(clip('v4_walk_town', 336, 480, TUNE['town_b'], v5=merge(WORLD, {'push': 0.03})))
    # 2 The story (8.0 - 17.6 s)
    for index, zone in enumerate(('gain', 'buffet', 'dump', 'dna')):   # the four lands, a beat each
        t.append(clip(f'v4_walk_{zone}', 480 + index * 48, 528 + index * 48, TUNE['glimpse'], v5=merge(WORLD, {'flash': index == 0})))
    t.append(clip('v5_primm', 672, 864, TUNE['primm'], v5={'zoom': 1.5, 'focus': TUNE['primm_focus'], 'push': 0.05}))
    t.append(clip('v5_wake', 864, 960, TUNE['wake'], v5={'zoom': 1.3, 'focus': [0.45, 0.36], 'push': 0.05}))
    t.append(clip('v5_capital', 960, 1056, TUNE['capital_a'], v5=merge(WORLD, {'zoom': 1.25, 'focus': [0.5, 0.5], 'push': 0.06})))
    # 3 Choose your Path (17.6 - 20.8 s): the pick lands on 19.6 s
    t.append(clip('v5_pathchoice', 1056, 1248, k['choice']['pick'] - 120 + TUNE['pick_lag'], v5={'zoom': 1.3, 'focus': [0.5, 0.5], 'flash': True}))
    # 4 The four Paths (20.8 - 48.0 s)
    # BEEFCAKES: the Gainlands, Powerhouse makes Iron, three Iron on one unit, the hit on 26.0 s
    t.append(clip('v4_walk_gain', 1248, 1344, TUNE['gain'], v5=merge(WORLD, {'flash': True})))
    t.append(clip('v5_pump', 1344, 1416, k['pump']['power'] + TUNE['pump_power'], v5=medals('Iron', RED)))
    span = k['pump']['iron3'] + TUNE['pump_iron_tail'] - (k['pump']['iron1'] + TUNE['pump_iron_lead'])
    t.append(clip('v5_pump', 1416, 1536, k['pump']['iron1'] + TUNE['pump_iron_lead'], speed=round(span / 120, 4), v5=medals('Iron', RED)))
    t.append(clip('v5_pump', 1536, 1632, TUNE['pump_hit'] - 24))
    # GOURMANDS: the Buffet, Feastforge makes an Ingredient, the Mold bakes a Golem that lands on 32.0 s
    t.append(clip('v4_walk_buffet', 1632, 1728, TUNE['buffet'], v5=merge(WORLD, {'flash': True})))
    t.append(clip('v5_bake', 1728, 1872, k['bake']['forge'] + TUNE['bake_forge'], v5=medals('Ingredients', BLUE)))
    t.append(clip('v5_bake', 1872, 2016, TUNE['bake_land'] - 48, v5=medals('Ingredients', BLUE)))
    # REFUSEMANCERS: the Dump, Wasteworks makes Garbage, The Recycling Center returns a unit, the payoff on 38.4 s
    t.append(clip('v4_walk_dump', 2016, 2112, TUNE['dump'], v5=merge(WORLD, {'flash': True})))
    t.append(clip('v5_recycle', 2112, 2208, k['rec']['works'] + TUNE['rec_works'], v5=medals('Garbage', GREEN)))
    t.append(clip('v5_recycle', 2208, 2304, k['rec']['returned'] + TUNE['rec_center'], v5=medals('Garbage', GREEN)))
    t.append(clip('v5_recycle', 2304, 2400, k['rec']['grow'] + TUNE['rec_returned'], v5=medals('Garbage', GREEN)))
    # NECROCRATS: D.N.A., the board, "File..." (the score stops at 43.2 s), the stamp with Mass Layoffs on 44.8 s
    t.append(clip('v4_walk_dna', 2400, 2496, TUNE['dna'], v5=merge(WORLD, {'flash': True})))
    t.append(clip('v4_layoffs', 2496, 2688, 0, speed=round(TUNE['lay_slam'] / 192, 4)))
    t.append(clip('v4_layoffs', 2688, 2880, TUNE['lay_slam'], speed=1.25, v5=merge({'flash': True}, medals('Red Tape', VIOLET, at=72))))
    # 5 Mix the Paths (48.0 - 52.8 s): Compost Kitchen (two icons), the Golem on 50.4 s
    t.append(clip('v5_kitchen', 2880, 3024, k['kit']['kitchen'] + TUNE['kit_kitchen'], v5={'flash': True, 'zoom': 1.4, 'focus': [0.47, 0.5]}))
    t.append(clip('v5_kitchen', 3024, 3096, TUNE['kit_land'] - 12))
    t.append(clip('v5_kitchen', 3096, 3168, TUNE['kit_hit'] - 30))
    # 6 Your collection (52.8 - 64.0 s)
    t.append(clip('v5_book', 3168, 3312, TUNE['book'], v5={'flash': True}))
    t.append(clip('v5_pack', 3312, 3504, k['pack']['tear'] + TUNE['pack_tear'], speed=TUNE['pack_speed']))
    t.append(clip('v4_deck_add', 3504, 3600, k['deck']['add'] - 30))
    t.append(clip('v4_draft', 3600, 3696, TUNE['draft']))
    t.append(clip('v4_puzzle', 3696, 3768, TUNE['puzzle']))
    t.append(clip('v5_book', 3768, 3840, TUNE['book_b'], speed=1.5))
    # 7 Your adventure (64.0 - 73.6 s)
    t.append(clip('v5_map', 3840, 3936, k['map']['step'] + TUNE['map'], v5={'flash': True}))
    t.append(clip('v5_character', 3936, 4032, k['char']['slot'] - 60))
    t.append(clip('v5_character', 4032, 4128, k['char']['piece'] + TUNE['char_piece'], speed=TUNE['char_speed']))
    t.append(clip('v5_levelup', 4128, 4224, TUNE['levelup'], v5={'flash': True}))
    t.append(clip('v5_questlog', 4224, 4272, TUNE['questlog']))
    t.append(clip('v5_quest', 4272, 4320, k['quest']['done'] + TUNE['quest']))
    t.append(clip('v5_talk_bertram', 4320, 4416, TUNE['bertram']))
    # 8 What it is (73.6 - 78.4 s): the Big Unit lands on a full board
    t.append(clip('v4_giant', 4416, 4704, k['giant']['land'] - 40, v5={'flash': True}))
    # 9 The call (78.4 - 83.2 s)
    for index, zone in enumerate('bgrn'):
        t.append(clip(f'v5_freed_{zone}', 4704 + index * 24, 4728 + index * 24, TUNE['freed'], v5={'zoom': 1.5, 'focus': [0.5, 0.40]}))
    t.append(clip('v5_primm', 4800, 4896, TUNE['primm_b'], v5={'zoom': 1.9, 'focus': [0.5, 0.22], 'push': 0.08, 'flash': True}))
    t.append(clip('v4_giant', 4896, 4992, TUNE['giant_hit'] - 24, v5={'flash': True}))
    # 10 The end card (83.2 - 89.6 s)
    t.append(card(4992, 5376))

    c = [
        cap(20, 318, 'Welcome to Pathordia.', kind='call', position='center'),
        cap(344, 474, 'A new deckbuilding RPG.'),
        cap(486, 666, 'Four Paths once governed together.'),
        cap(678, 858, 'Then Primm took them, one at a time.'),
        cap(870, 1050, 'Bring the Paths together.', sub='Save the kingdom.'),
        cap(1062, 1242, 'Choose your starting Path wisely.'),
        path_cap(1252, 1628, 'beefcake', 'BEEFCAKES', [('Pump Iron.', 1344), ('Get stronger.', 1440)]),
        path_cap(1636, 2012, 'gourmand', 'GOURMANDS', [('Cook up Ingredients.', 1728), ('Bake Golems.', 1872)]),
        path_cap(2020, 2396, 'refusemancer', 'REFUSEMANCERS', [('Recycle Garbage.', 2112), ('Turn rubbish into harvests.', 2256)]),
        path_cap(2404, 2876, 'necrocrat', 'NECROCRATS', [('File...', 2592)]),
        cap(2688, 2872, 'paperwork?', kind='stamp', position='center', color='necrocrat'),
        cap(2886, 3018, 'Combine Paths.'),
        cap(3030, 3162, 'Master the cards.'),
        cap(3174, 3306, 'Build your collection.'),
        cap(3318, 3500, 'Open packs.'),
        cap(3606, 3690, 'Win drafts.'),
        cap(3700, 3764, 'Solve puzzles.'),
        cap(3770, 3836, '330+', sub='cards', kind='count', position='center'),
        cap(3846, 4218, 'Level up. Gear up.'),
        cap(4230, 4410, 'Help the people of Pathordia.'),
        cap(4422, 4554, 'A single-player adventure.'),
        cap(4566, 4698, 'Not a roguelike. No multiplayer.\nNo microtransactions.'),
        cap(4708, 4796, 'Free the four lands.', kind='call', position='bottom'),
        cap(4804, 4892, 'Defeat Primm.', kind='call', position='center'),
        cap(4900, 4988, 'Save Pathordia.', kind='call', position='top'),
    ]
    sounds = [
        sound(2688, 'necro/stamp_04.wav', onset=TUNE['stamp_onset'], gain_db=TUNE['stamp_gain'], stem='stamp'),
        sound(2688, 'hit/heavy_02.wav', gain_db=-7.0, stem='stamp'),
        sound(4992, TUNE['end_sfx'], gain_db=-5.0),
    ]
    v5 = {
        'score': 'trailer/music/out/v5/V5-STEAM-score.wav',
        'captions': c,
        'end_card': dict(END_CARD, cta=cta),
        'sounds': sounds,
        'ducks': [duck(1560, -3.0, 0.5), duck(1920, -2.5, 0.4), duck(2304, -2.5, 0.4), duck(3024, -2.5, 0.4), duck(4128, -3.0, 0.6), duck(4896, -3.0, 0.8)],
        'silences': [{'from': 43.245, 'to': 44.78}, {'from': 44.8, 'to': 45.58, 'stems': ['score', 'ambience', 'ui', 'hits']}],
        'game_gain_db': TUNE['game_gain'],
        'score_gain_db': 0.0,
        'ceiling_db': -2.2,
    }
    return t, v5


def social(cta):
    k = keys()
    t = []
    # Welcome (0 - 4.8 s)
    t.append(clip('v4_walk_town', 0, 72, TUNE['town_a'], v5=merge(WORLD, {'push': 0.04})))
    t.append(clip('v5_recycle_b', 72, 216, TUNE['recb_attack'] + 30, v5={'flash': True}))
    t.append(clip('v4_walk_town', 216, 288, TUNE['town_b'], v5=WORLD))
    # the four Paths, 3.2 s each: the resource made, then the payoff
    t.append(clip('v5_pump', 288, 384, k['pump']['iron2'] + TUNE['pump_iron_lead'], speed=1.5, v5=merge({'flash': True}, medals('Iron', RED))))
    t.append(clip('v5_pump', 384, 480, TUNE['pump_hit'] - 24))
    t.append(clip('v5_bake', 480, 576, k['bake']['forge'] + TUNE['bake_forge'], v5=merge({'flash': True}, medals('Ingredients', BLUE))))
    t.append(clip('v5_bake', 576, 672, TUNE['bake_land'] - 36, v5=medals('Ingredients', BLUE)))
    t.append(clip('v5_recycle', 672, 768, k['rec']['returned'] + TUNE['rec_center'], v5=merge({'flash': True}, medals('Garbage', GREEN))))
    t.append(clip('v5_recycle', 768, 864, k['rec']['grow'] + TUNE['rec_returned'], v5=medals('Garbage', GREEN)))
    # Necrocrats (14.4 - 19.2 s): stop at 16.0, stamp at 17.6
    t.append(clip('v4_layoffs', 864, 1056, 0, speed=round(TUNE['lay_slam'] / 192, 4), v5={'flash': True}))
    t.append(clip('v4_layoffs', 1056, 1152, TUNE['lay_slam'], speed=1.25, v5={'flash': True}))
    # the collection and the adventure (19.2 - 24.0 s)
    t.append(clip('v5_pack', 1152, 1248, k['pack']['tear'] + TUNE['pack_tear'] + 100, speed=TUNE['pack_speed'], v5={'flash': True}))
    t.append(clip('v5_book', 1248, 1344, TUNE['book'], speed=1.5, v5={'formats': {'square': {'focus': [0.62, 0.5]}, 'vertical': {'focus': [0.62, 0.5]}}}))
    t.append(clip('v5_levelup', 1344, 1440, TUNE['levelup'], v5={'flash': True}))
    # the call (24.0 - 25.6 s)
    t.append(clip('v5_freed_b', 1440, 1464, TUNE['freed'], v5={'zoom': 1.4, 'focus': [0.5, 0.40], 'flash': True}))
    t.append(clip('v5_freed_n', 1464, 1488, TUNE['freed'], v5={'zoom': 1.4, 'focus': [0.5, 0.40]}))
    t.append(clip('v4_giant', 1488, 1536, TUNE['giant_hit'] - 10))
    t.append(card(1536, 1824))

    c = [
        cap(12, 210, 'Welcome to Pathordia.', kind='call', position='center'),
        cap(220, 284, 'A new deckbuilding RPG.'),
        path_cap(292, 476, 'beefcake', 'BEEFCAKES', [('Pump Iron.', 300), ('Get stronger.', 384)]),
        path_cap(484, 668, 'gourmand', 'GOURMANDS', [('Cook up Ingredients.', 492), ('Bake Golems.', 576)]),
        path_cap(676, 860, 'refusemancer', 'REFUSEMANCERS', [('Recycle Garbage.', 684), ('Turn rubbish into harvests.', 768)]),
        path_cap(868, 1148, 'necrocrat', 'NECROCRATS', [('File...', 960)]),
        cap(1056, 1146, 'paperwork?', kind='stamp', position='center', color='necrocrat'),
        cap(1158, 1244, 'Open packs.'),
        cap(1252, 1340, '330+', sub='cards', kind='count', position='center'),
        cap(1350, 1436, 'Level up. Gear up.'),
        cap(1444, 1532, 'Save Pathordia.', kind='call', position='bottom'),
    ]
    v5 = {
        'score': 'trailer/music/out/v5/V5-SOCIAL-score.wav',
        'captions': c,
        'end_card': dict(END_CARD, cta=cta),
        'sounds': [
            sound(1056, 'necro/stamp_04.wav', onset=TUNE['stamp_onset'], gain_db=TUNE['stamp_gain'], stem='stamp'),
            sound(1056, 'hit/heavy_02.wav', gain_db=-7.0, stem='stamp'),
            sound(1536, TUNE['end_sfx'], gain_db=-5.0),
        ],
        'ducks': [duck(384, -3.0, 0.5), duck(1344, -3.0, 0.5)],
        'silences': [{'from': 16.045, 'to': 17.58}, {'from': 17.6, 'to': 18.38, 'stems': ['score', 'ambience', 'ui', 'hits']}],
        'game_gain_db': TUNE['game_gain'],
        'score_gain_db': 0.0,
        'ceiling_db': -2.2,
    }
    return t, v5


# Frames read off the takes (trailer/scripts/v4/sheet.py makes the contact sheets). Film a take again -> check these again.
TUNE = {
    'town_a': 14, 'town_b': 124, 'capital_a': 200, 'glimpse': 270, 'primm_b': 620, 'questlog': 120, 'primm': 400, 'primm_focus': [0.5, 0.33], 'wake': 150,
    'pick_lag': 0,
    'gain': 150, 'buffet': 120, 'dump': 120, 'dna': 120,
    'pump_power': -14, 'pump_iron_lead': -20, 'pump_iron_tail': 50, 'pump_hit': 955,
    'bake_forge': -14, 'bake_land': 290,
    'rec_works': -14, 'rec_center': -36, 'rec_returned': -70,
    'recb_attack': 930,
    'lay_slam': 165,
    'kit_kitchen': -94, 'kit_land': 490, 'kit_hit': 820,
    'book': 40, 'book_b': 200, 'pack_tear': -20, 'pack_speed': 1.6, 'draft': 120, 'puzzle': 1296,
    'map': -117, 'char_piece': 20, 'char_speed': 1.5, 'levelup': 374, 'quest': -69, 'bertram': 340,
    'freed': 110, 'giant_hit': 964,
    'stamp_onset': 0.0, 'stamp_gain': 2.0, 'end_sfx': 'wonder/gong_01.ogg', 'game_gain': 1.0,
}

NOTES = ('Trailer V5, "Welcome to Pathordia" (docs/trailer/v5_brief.md). Written by trailer/scripts/v5/build_v5.py: change the table there, '
         'not this file. Every battle clip is a legal game played forward from a campaign fixture (trailer/shots/shots_v5.json gives each '
         "take's seed and what is staged). Captions were checked against the game (docs/overnight_report.md, Trailer V5).")

if __name__ == '__main__':
    for name, make, total, music in (('v5_steam', steam, 5376, 'trailer/music/out/v5/V5-STEAM-score.ogg'), ('v5_social', social, 1824, 'trailer/music/out/v5/V5-SOCIAL-score.ogg')):
        for suffix, cta in (('', CTA), ('_wishlist', CTA_LIVE)):
            timeline, v5 = make(cta)
            finish(name + suffix, total, timeline, v5, NOTES, music)
