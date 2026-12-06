"""Dec 5 night (Part C4): the exported pack's imported files summed by the SOURCE folder they came from, and the largest ones.
Reads a listing made by `node tools/pck_list.js <pck> --csv=<file>` and the project's .import files (which name each source's
imported files).
    python tools/pck_by_source.py <listing.csv> [how many largest, default 30] [--all=<out.csv>]
"""
import collections
import csv
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')


def main():
    listing = sys.argv[1]
    top = int(sys.argv[2]) if len(sys.argv) > 2 and sys.argv[2].isdigit() else 30
    out = next((a.split('=', 1)[1] for a in sys.argv if a.startswith('--all=')), '')
    pck = {}
    for row in csv.reader(open(listing, encoding='utf-8')):
        if row[0] != 'bytes':
            pck[row[1]] = int(row[0])
    by, count, files = collections.Counter(), collections.Counter(), []
    for folder, _dirs, names in os.walk(os.path.join(ROOT, 'assets')):
        for name in names:
            if not name.endswith('.import'):
                continue
            text = open(os.path.join(folder, name), encoding='utf-8', errors='ignore').read()
            size = sum(pck.get(dest, 0) for dest in set(re.findall(r'"res://(\.godot/imported/[^"]+)"', text)))
            if size == 0:
                continue
            rel = os.path.relpath(folder, ROOT).replace(os.sep, '/')
            key = '/'.join(rel.split('/')[:4])
            by[key] += size
            count[key] += 1
            files.append((size, rel + '/' + name[:-7]))
    for key, size in by.most_common(40):
        print('%8.1f MB %5d  %s' % (size / 1048576, count[key], key))
    print('--- the largest that are not music')
    shown = 0
    for size, name in sorted(files, reverse=True):
        if '/music/' in name:
            continue
        print('%6.2f MB  %s' % (size / 1048576, name))
        shown += 1
        if shown >= top:
            break
    if out:
        with open(out, 'w', encoding='utf-8', newline='') as handle:
            writer = csv.writer(handle, lineterminator='\n')
            writer.writerow(['bytes', 'source'])
            for size, name in sorted(files, reverse=True):
                writer.writerow([size, name])


if __name__ == '__main__':
    main()
