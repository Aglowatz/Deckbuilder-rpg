"""Batch 23 (Dec 5 night, Part B): the 22 approved pictures of Pending Review/Batch 23 go to their Approved folders on the Drive
(the Pending Review copies stay; a different same-named file already in an Approved folder moves to Superseded/Batch 23 replaced/
first: the old LOAD-GAINLANDS), the UI sheet gets the 16 sleeve rows the UI importer needs, docs/art/batch23.csv is marked
"In Game" and data/sleeves/temp_sleeves.txt is emptied. Idempotent.

    python tools/art/batch23_import.py            copy, rows, marks
    python tools/art/batch23_import.py --check    only report: every picture in its Approved folder, every row marked
then the importers, one at a time:
    bash tools/import_ui_art.sh ; bash tools/import_art.sh ; bash tools/import_key_art.sh ; bash tools/import_icons.sh
"""
import csv
import filecmp
import io
import os
import shutil
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
DRIVE = 'G:/My Drive/Card Game Art'
SOURCE = DRIVE + '/Pending Review/Batch 23'
OLD = DRIVE + '/Superseded/Batch 23 replaced'
# the card importer reads Approved/ (the sheet's "Approved_Cards" is that folder)
PREFIX = [('UI-', 'Approved_UI'), ('TOK-', 'Approved'), ('LOAD-', 'Approved_KeyArt'), ('ICON-', 'Approved_Icons')]
B23 = 'See docs/art/batch23.csv (Batch 23, Dec 5).'
TEMP_LIST = os.path.join(ROOT, 'data', 'sleeves', 'temp_sleeves.txt')


def folder_of(stem):
    return next(folder for prefix, folder in PREFIX if stem.startswith(prefix))


def batch_rows():
    path = os.path.join(ROOT, 'docs', 'art', 'batch23.csv')
    return path, [row for row in csv.reader(io.open(path, encoding='utf-8', newline='')) if row]


def check():
    _path, rows = batch_rows()
    bad = 0
    for row in rows[1:]:
        target = '%s/%s/%s.png' % (DRIVE, folder_of(row[0]), row[0])
        source = '%s/%s.png' % (SOURCE, row[0])
        if not os.path.exists(target) or not filecmp.cmp(source, target, shallow=False):
            print('NOT in its Approved folder:', row[0])
            bad += 1
        if not row[6].startswith('In Game'):
            print('not marked In Game:', row[0])
            bad += 1
    left = [line for line in io.open(TEMP_LIST, encoding='utf-8').read().splitlines() if line.strip() and not line.startswith('#')]
    if left:
        print('still listed as temporary:', left)
        bad += len(left)
    print('batch 23: %d rows, %d problems' % (len(rows) - 1, bad))
    return bad


def main():
    if '--check' in sys.argv:
        sys.exit(1 if check() else 0)
    copied, same, replaced = [], 0, []
    for name in sorted(os.listdir(SOURCE)):
        stem = os.path.splitext(name)[0]
        if not name.lower().endswith('.png'):
            continue
        target = '%s/%s/%s' % (DRIVE, folder_of(stem), name)
        source = SOURCE + '/' + name
        if os.path.exists(target):
            if filecmp.cmp(source, target, shallow=False):
                same += 1
                continue
            os.makedirs(OLD, exist_ok=True)
            shutil.move(target, OLD + '/' + name)
            replaced.append(name)
        shutil.copy2(source, target)
        copied.append('%s -> %s/%s' % (name, folder_of(stem), name))
    print('copied %d, already there %d, replaced %s' % (len(copied), same, replaced))
    for line in copied:
        print('  ' + line)

    path, rows = batch_rows()
    # the UI importer takes its ids from the UI sheet: one row per sleeve
    sheet = os.path.join(ROOT, 'data', 'source', 'ui_art_kit.csv.csv')
    text = io.open(sheet, encoding='utf-8', newline='').read()
    have = {line.split(',', 1)[0] for line in text.splitlines()}
    new = []
    for row in rows[1:]:
        if row[0].startswith('UI-SLEEVE-') and row[0] not in have:
            out = io.StringIO()
            csv.writer(out, lineterminator='').writerow([row[0], row[1], 'Card backs', 'A card sleeve: the back of the player\'s own cards.', '1024x1536 PNG', B23, '', 'Approved'])
            new.append(out.getvalue())
    if new:
        if not text.endswith('\n'):
            text += '\n'
        io.open(sheet, 'w', encoding='utf-8', newline='').write(text + '\n'.join(new) + '\n')
    print('ui_art_kit.csv.csv: +%d rows' % len(new))

    done = 0
    for row in rows[1:]:
        row[2] = '%s/%s.png' % (folder_of(row[0]), row[0])
        row[6] = 'In Game (Batch 23, imported Dec 5)'
        done += 1
    out = io.StringIO()
    csv.writer(out, lineterminator='\n').writerows(rows)
    io.open(path, 'w', encoding='utf-8', newline='').write(out.getvalue())
    print('batch23.csv: %d rows marked In Game' % done)

    io.open(TEMP_LIST, 'w', encoding='utf-8', newline='\n').write(
        '# Card sleeves whose art is still a temporary one (one id per line). Empty since Batch 23 was imported (Dec 5 2026):\n'
        '# every sleeve wears its painted picture.\n')
    print('temp_sleeves.txt: emptied')


if __name__ == '__main__':
    main()
