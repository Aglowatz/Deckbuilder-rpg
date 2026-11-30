"""Batch 22 (Nov 29 night, Part A): copies the 14 approved pictures of Pending Review/Batch 22 into their Approved folders on the
Drive (the Pending Review copies stay). A same-named file already in an Approved folder moves to Superseded/Batch 22 replaced/
first (the bronze cutlery). The two full-frame pictures that came with a few half-transparent pixels (the sky and the baize)
are copied as they are; the importers flatten them. Idempotent.
    python tools/art/batch22_copy.py"""
import filecmp
import os
import shutil

DRIVE = 'G:/My Drive/Card Game Art'
SOURCE = DRIVE + '/Pending Review/Batch 22'
OLD = DRIVE + '/Superseded/Batch 22 replaced'
# the card importer reads Approved/ (the sheet's "Approved_Cards" is that folder)
PREFIX = [('BUFF-', 'Approved_ZoneKits/Buffet'), ('CAP-', 'Approved_ZoneKits/Capital'), ('TOK-', 'Approved'), ('UI-', 'Approved_UI'),
    ('B-', 'Approved'), ('N-', 'Approved'), ('R-', 'Approved'), ('G-', 'Approved'), ('C-', 'Approved')]


def main():
    copied, same, replaced = [], 0, []
    for name in sorted(os.listdir(SOURCE)):
        stem = os.path.splitext(name)[0]
        if not name.lower().endswith('.png'):
            continue
        folder = next(folder for prefix, folder in PREFIX if stem.startswith(prefix))
        target = '%s/%s/%s' % (DRIVE, folder, name)
        source = SOURCE + '/' + name
        if os.path.exists(target):
            if filecmp.cmp(source, target, shallow=False):
                same += 1
                continue
            os.makedirs(OLD, exist_ok=True)
            shutil.move(target, OLD + '/' + name)
            replaced.append(name)
        shutil.copy2(source, target)
        copied.append('%s -> %s/%s' % (name, folder, name))
    print('copied %d, already there %d, replaced %s' % (len(copied), same, replaced))
    for line in copied:
        print('  ' + line)


if __name__ == '__main__':
    main()
