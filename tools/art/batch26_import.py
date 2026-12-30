"""Batch 26 (set up Dec 30, Part H2): two repaints of pictures that are already in the game - STORY-WAKE-NIGHT (the rescuer's
hands and face) and TITLE-KEYART-NIGHT (the Wanderer's cloak in teal). Both are key art: the approved PNG replaces the file of
the same name in Approved_KeyArt (the old one goes to Superseded/Batch 26 replaced/), the key-art importer brings it in, and the
game's copy is made fully opaque. NOTHING is imported until the art is in Pending Review/Batch 26.

    python tools/art/batch26_import.py --ready    is everything in place for the import? Reads only; changes nothing.
    python tools/art/batch26_import.py            copy to the Approved folder (bash tools/art/batch26_import.sh runs all of it)
    python tools/art/batch26_import.py --flatten  the game's copies made fully opaque
    python tools/art/batch26_import.py --finish   after the importer: the CSV marks
    python tools/art/batch26_import.py --check    after the import: report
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
SOURCE = DRIVE + '/Pending Review/Batch 26'
APPROVED = DRIVE + '/Approved_KeyArt'
OLD = DRIVE + '/Superseded/Batch 26 replaced'
# id -> the size of its slot in the game (the request asks for the same shape)
SLOTS = {'STORY-WAKE-NIGHT': (1792, 1008), 'TITLE-KEYART-NIGHT': (1920, 1080)}
REQUESTS = os.path.join(ROOT, 'docs', 'art_requests', 'batch26.csv')
MANIFEST = os.path.join(ROOT, 'data', 'source', 'key_art_import_manifest.csv')
STATUS = 'imported: in the game'


def game_path(stem):
    return os.path.join(ROOT, 'assets', 'art', 'keyart', stem + '.webp')


def request_rows():
    text = io.open(REQUESTS, encoding='utf-8-sig', newline='').read()
    return [row for row in csv.reader(io.StringIO(text)) if row]


def ready():
    """Reads only. Problems are things that would stop a clean import; 'waiting' is art that has not arrived."""
    problems, waiting = [], []
    rows = request_rows()
    listed = [row[0] for row in rows[1:]]
    manifest = io.open(MANIFEST, encoding='utf-8').read()
    for stem, size in sorted(SLOTS.items()):
        if stem not in listed:
            problems.append('%s: no row in docs/art_requests/batch26.csv' % stem)
        if ('\n%s,' % stem) not in manifest:
            problems.append('%s: not an id of the key-art importer (data/source/key_art_import_manifest.csv)' % stem)
        if not os.path.exists(game_path(stem)):
            problems.append('%s: no picture in the game to replace' % stem)
        elif Image.open(game_path(stem)).size != size:
            problems.append('%s: the game slot is %s, expected %s' % (stem, Image.open(game_path(stem)).size, size))
        if os.path.isdir(APPROVED) and not os.path.exists('%s/%s.png' % (APPROVED, stem)):
            problems.append('%s: no approved file to replace in Approved_KeyArt' % stem)
        source = '%s/%s.png' % (SOURCE, stem)
        if not os.path.exists(source):
            waiting.append(stem)
            continue
        image = Image.open(source)
        width, height = image.size
        if abs(width * 9 - height * 16) > 16 * 9 * 2:
            problems.append('%s: %dx%d is not 16:9' % (stem, width, height))
        if width < size[0]:
            problems.append('%s: %dx%d is smaller than its slot %dx%d' % (stem, width, height, size[0], size[1]))
    if not os.path.isdir(DRIVE):
        problems.append('the Drive folder is not there: ' + DRIVE)
    for line in problems:
        print('PROBLEM:', line)
    for stem in waiting:
        print('waiting for the art: %s (Pending Review/Batch 26/%s.png)' % (stem, stem))
    print('batch 26 ready check: %d slots, %d waiting for art, %d problems' % (len(SLOTS), len(waiting), len(problems)))
    return len(problems)


def copy_approved():
    missing = [stem for stem in SLOTS if not os.path.exists('%s/%s.png' % (SOURCE, stem))]
    if missing:
        print('not in Pending Review/Batch 26 yet: %s. Nothing copied.' % ', '.join(sorted(missing)))
        return 1
    for stem in sorted(SLOTS):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s.png' % (APPROVED, stem)
        if os.path.exists(target):
            if filecmp.cmp(source, target, shallow=False):
                print('%s: already approved' % stem)
                continue
            os.makedirs(OLD, exist_ok=True)
            shutil.move(target, OLD + '/' + stem + '.png')
        shutil.copy2(source, target)  # a copy: the Pending Review file stays
        print('%s -> Approved_KeyArt' % stem)
    return 0


def flatten():
    """As Batch 25: a full-screen picture can arrive with a slightly see-through one-pixel border. The game's copy is made fully
    opaque, straight from the approved PNG, at its slot's size. Run after the key-art importer. Idempotent."""
    for stem, size in sorted(SLOTS.items()):
        painted = Image.open('%s/%s.png' % (SOURCE, stem)).convert('RGB')
        if painted.size != size:
            painted = painted.resize(size, Image.LANCZOS)
        painted.save(game_path(stem), 'WEBP', quality=93, method=6)
        print('%s: opaque, %dx%d, %d KB' % (stem, size[0], size[1], os.path.getsize(game_path(stem)) // 1024))


def mark_requests():
    rows = request_rows()
    status = rows[0].index('Status')
    for row in rows[1:]:
        if row[0] in SLOTS:
            row[status] = STATUS
    out = io.StringIO()
    csv.writer(out, lineterminator='\n', quoting=csv.QUOTE_ALL).writerows(rows)
    io.open(REQUESTS, 'w', encoding='utf-8-sig', newline='').write(out.getvalue())
    print('docs/art_requests/batch26.csv: marked imported')


def check():
    bad = 0
    for stem, size in sorted(SLOTS.items()):
        source = '%s/%s.png' % (SOURCE, stem)
        target = '%s/%s.png' % (APPROVED, stem)
        if not os.path.exists(source) or not os.path.exists(target) or not filecmp.cmp(source, target, shallow=False):
            print('NOT approved:', stem)
            bad += 1
        image = Image.open(game_path(stem))
        if image.mode != 'RGB' or image.size != size:
            print('not opaque or the wrong size:', stem, image.mode, image.size)
            bad += 1
    rows = request_rows()
    status = rows[0].index('Status')
    for row in rows[1:]:
        if row[0] in SLOTS and not row[status].startswith('imported'):
            print('not marked imported:', row[0])
            bad += 1
    print('batch 26: %d pictures, %d problems' % (len(SLOTS), bad))
    return bad


def main():
    if '--ready' in sys.argv:
        sys.exit(1 if ready() else 0)
    if '--check' in sys.argv:
        sys.exit(1 if check() else 0)
    if '--finish' in sys.argv:
        mark_requests()
        return
    if '--flatten' in sys.argv:
        flatten()
        return
    sys.exit(copy_approved())


if __name__ == '__main__':
    main()
