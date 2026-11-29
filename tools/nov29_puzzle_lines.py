#!/usr/bin/env python3
"""Nov 29: the lines that changed today, as docs/dialogue/nov29_lines.csv (+ nov29_lines_ids.txt).

Today's new and changed lines are all Octavia's puzzle tables' (table 5's rules, pitch, hint and lesson; `tools/nov26n_deck_puzzles.py`
writes them into the data). This tool runs that generator with its line record pointed at a temporary file, compares the record with
the Nov 26 night one (docs/dialogue/nov26n_lines.csv, left as it was) and keeps what is new or different, with the old words in the
"Current line" column. Lines that are gone (Hal's fold) are listed at the end of the ids file.
    python tools/nov29_puzzle_lines.py
"""
import csv
import io
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OLD = os.path.join(ROOT, 'docs', 'dialogue', 'nov26n_lines.csv')
OUT = os.path.join(ROOT, 'docs', 'dialogue', 'nov29_lines.csv')
IDS = os.path.join(ROOT, 'docs', 'dialogue', 'nov29_lines_ids.txt')


def rows(path):
    with io.open(path, encoding='utf-8-sig', newline='') as handle:
        return list(csv.DictReader(handle))


def main():
    handle, temp = tempfile.mkstemp(suffix='.csv')
    os.close(handle)
    env = dict(os.environ, PUZZLE_LINES=temp)
    subprocess.check_call([sys.executable, os.path.join(ROOT, 'tools', 'nov26n_deck_puzzles.py')], env=env, stdout=subprocess.DEVNULL)
    new = rows(temp)
    os.remove(temp)
    # the rule rows are numbered by their place in the list, so a rule is matched by its words' place AND kind: compare by id
    old = {row['ID']: row for row in rows(OLD)}
    changed = []
    for row in new:
        before = old.get(row['ID'])
        if before is None or before['New line'] != row['New line']:
            changed.append([row['ID'], row['Zone/Area'], row['Speaker'], row["When it's heard"], before['New line'] if before else '', row['New line']])
    gone = [key for key in old if key not in {row['ID'] for row in new}]
    with io.open(OUT, 'w', encoding='utf-8-sig', newline='') as out:
        writer = csv.writer(out, quoting=csv.QUOTE_ALL)
        writer.writerow(['ID', 'Zone/Area', 'Speaker', "When it's heard", 'Current line', 'New line'])
        writer.writerows(changed)
    with io.open(IDS, 'w', encoding='utf-8', newline='\n') as out:
        for row in changed:
            out.write(row[0] + '\n')
        if gone:
            out.write('# removed on Nov 29 (no longer in the game):\n')
            for key in gone:
                out.write('# ' + key + '\n')
    print('nov29_lines: %d new or changed, %d removed' % (len(changed), len(gone)))


if __name__ == '__main__':
    main()
