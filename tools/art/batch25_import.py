"""Batch 25 (Dec 27, Part A): the 25 approved pictures of Pending Review/Batch 25 go to their Approved folders on the Drive
(COPIES: the Pending Review files stay where they are; a different same-named file already in an Approved folder moves to
Superseded/Batch 25 replaced/ first), and the request sheet is marked. The importers then bring them into the game
(tools/art/batch25_import.sh runs all of it). STEAM-HERO-4K is store art: it is copied to Approved_KeyArt and never imported.

    python tools/art/batch25_import.py            copy to the Approved folders
    python tools/art/batch25_import.py --map      MAP-WORLD-DNA -> assets/art/maps/MAP-WORLD-DNA.webp (1536, the slot's size)
    python tools/art/batch25_import.py --flatten  the full-screen pictures are made fully opaque (see flatten())
    python tools/art/batch25_import.py --finish   after the importers: the CSV marks
    python tools/art/batch25_import.py --check    only report
"""
import csv
import filecmp
import io
import os
import shutil
import sys

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
DRIVE = 'G:/My Drive/Card Game Art'
SOURCE = DRIVE + '/Pending Review/Batch 25'
OLD = DRIVE + '/Superseded/Batch 25 replaced'
KEYART = ['LOAD-DUMP', 'ZONE-TITLE-DUMP', 'TITLE-KEYART', 'TITLE-KEYART-NIGHT', 'STORY-CLENCH-THRONE', 'STORY-PRIMM-FALL', 'LOAD-GAINLANDS',
          'STORY-WONDER', 'STORY-EPI-FILE-COMPLETE', 'STORY-VACANCY', 'STORY-EPI-TOGETHER', 'STORY-EPI-DECREE', 'STORY-WAKE-NIGHT',
          'STORY-CREDITS-PANORAMA', 'STORY-RESCUE', 'STORY-MEMORY-4', 'STORY-MEMORY-2', 'STORY-SEVER']
DUMP = ['DUMP-HERO-JUNK-MOUNTAIN', 'DUMP-HERO-THRONE-DUMPSTER', 'DUMP-PROP-TYRE', 'DUMP-TREE-BIRCH', 'DUMP-PROP-SCRAPPILE']
FOLDER = {'STEAM-HERO-4K': 'Approved_KeyArt', 'MAP-WORLD-DNA': 'Approved_Maps'}
IN_GAME = {'STEAM-HERO-4K': 'steam/assets/library_hero.png (not in the game)', 'MAP-WORLD-DNA': 'assets/art/maps/MAP-WORLD-DNA.webp'}
for _id in KEYART:
    FOLDER[_id] = 'Approved_KeyArt'
    IN_GAME[_id] = 'assets/art/keyart/%s.webp' % _id
for _id in DUMP:
    FOLDER[_id] = 'Approved_ZoneKits/VerdantDump'
    IN_GAME[_id] = 'assets/art/zone_kits/heap/%s.webp' % _id
REQUESTS = os.path.join(ROOT, 'docs', 'art_requests', 'batch25.csv')
STATUS = 'imported (Dec 27): in the game'
MAP_SIZE = 1536


def request_rows():
    text = io.open(REQUESTS, encoding='utf-8-sig', newline='').read()
    return [row for row in csv.reader(io.StringIO(text)) if row]


def mark_requests():
    rows = request_rows()
    status = rows[0].index('Status')
    done = 0
    for row in rows[1:]:
        if row[0] in FOLDER:
            row[status] = 'imported (Dec 27): Steam library hero made, not in the game' if row[0] == 'STEAM-HERO-4K' else STATUS
            done += 1
    out = io.StringIO()
    csv.writer(out, lineterminator='\n', quoting=csv.QUOTE_ALL).writerows(rows)
    io.open(REQUESTS, 'w', encoding='utf-8-sig', newline='').write(out.getvalue())
    print('docs/art_requests/batch25.csv: %d rows marked imported' % done)


def make_map():
    image = Image.open(SOURCE + '/MAP-WORLD-DNA.png').convert('RGB')
    image.resize((MAP_SIZE, MAP_SIZE), Image.LANCZOS).save(os.path.join(ROOT, 'assets', 'art', 'maps', 'MAP-WORLD-DNA.webp'), quality=88, method=6)
    print('MAP-WORLD-DNA.webp written at %d' % MAP_SIZE)


def flatten():
    """Thirteen of the full-screen pictures came with a one-pixel border that is slightly see-through (alpha 176 to 253), as the
    Batch 23 loading screen did: over the dark screen behind a still it shows as a faint darker frame. The game's copies are made
    fully opaque, straight from the approved PNGs (one encode, the colours as painted). The Dump banner is a cut-out and keeps its
    transparency. Run after the key-art importer. Idempotent."""
    for stem in KEYART:
        if stem == 'ZONE-TITLE-DUMP':
            continue
        path = os.path.join(ROOT, 'assets', 'art', 'keyart', stem + '.webp')
        now = Image.open(path)
        if now.mode == 'RGB':
            print('%s: already opaque' % stem)
            continue
        painted = Image.open('%s/%s.png' % (SOURCE, stem)).convert('RGB')
        if painted.size != now.size:
            painted = painted.resize(now.size, Image.LANCZOS)
        painted.save(path, 'WEBP', quality=93, method=6)
        print('%s: made opaque (%dx%d, %d KB)' % (stem, painted.size[0], painted.size[1], os.path.getsize(path) // 1024))


def check():
    bad = 0
    for stem, folder in sorted(FOLDER.items()):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s/%s.png' % (DRIVE, folder, stem)
        if not os.path.exists(source):
            print('NOT in Pending Review any more:', stem)
            bad += 1
        elif not os.path.exists(target) or not filecmp.cmp(source, target, shallow=False):
            print('NOT in its Approved folder:', stem)
            bad += 1
        place = os.path.join(ROOT, IN_GAME[stem].split(' ')[0])
        if not os.path.exists(place):
            print('not in its place:', stem, IN_GAME[stem])
            bad += 1
        elif stem in KEYART and stem != 'ZONE-TITLE-DUMP' and Image.open(place).mode != 'RGB':
            print('not opaque:', stem)
            bad += 1
    rows = request_rows()
    status = rows[0].index('Status')
    for row in rows[1:]:
        if row[0] in FOLDER and not row[status].startswith('imported'):
            print('not marked imported:', row[0])
            bad += 1
    print('batch 25: %d pictures, %d problems' % (len(FOLDER), bad))
    return bad


def main():
    if '--check' in sys.argv:
        sys.exit(1 if check() else 0)
    if '--finish' in sys.argv:
        mark_requests()
        return
    if '--map' in sys.argv:
        make_map()
        return
    if '--flatten' in sys.argv:
        flatten()
        return
    assert len(FOLDER) == 25
    copied, same, replaced = [], 0, []
    for stem, folder in sorted(FOLDER.items()):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s/%s.png' % (DRIVE, folder, stem)
        if os.path.exists(target):
            if filecmp.cmp(source, target, shallow=False):
                same += 1
                continue
            os.makedirs(OLD, exist_ok=True)
            shutil.move(target, OLD + '/' + stem + '.png')
            replaced.append(stem)
        shutil.copy2(source, target)
        copied.append('%s -> %s' % (stem, folder))
    print('copied %d, already there %d, replaced %d' % (len(copied), same, len(replaced)))
    for line in copied:
        print('  ' + line)


if __name__ == '__main__':
    main()
