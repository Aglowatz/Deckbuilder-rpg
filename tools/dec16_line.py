"""Dec 16: appends rows to docs/dialogue/dec16_lines.csv and their ids to dec16_lines_ids.txt.
   python tools/dec16_line.py <id> <zone> <speaker> <when> <old> <new> [note]     or     from dec16_line import line"""
import csv, os, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
P = os.path.join(ROOT, 'docs', 'dialogue', 'dec16_lines.csv')
IDS = os.path.join(ROOT, 'docs', 'dialogue', 'dec16_lines_ids.txt')


def line(row_id, zone, speaker, when, old, new, note=""):
    fresh = not os.path.exists(P)
    with open(P, 'a', encoding='utf-8-sig' if fresh else 'utf-8', newline='') as f:
        w = csv.writer(f, quoting=csv.QUOTE_ALL)
        if fresh:
            w.writerow(["ID", "Zone/Area", "Speaker", "When it's heard", "Current line", "New line", "Group / note"])
        w.writerow([row_id, zone, speaker, when, old, new, note])
    with open(IDS, 'a', encoding='utf-8', newline='\n') as f:
        f.write(row_id + '\n')


if __name__ == '__main__':
    a = sys.argv[1:8]
    line(*a)
