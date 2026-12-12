"""Appends one row to docs/dialogue/dec12_lines.csv and its id to dec12_lines_ids.txt.
   python tools/dec12_line.py <id> <zone> <speaker> <when> <old> <new>"""
import csv, os, sys
p = 'docs/dialogue/dec12_lines.csv'
new = not os.path.exists(p)
with open(p, 'a', encoding='utf-8-sig' if new else 'utf-8', newline='') as f:
    w = csv.writer(f, quoting=csv.QUOTE_ALL)
    if new:
        w.writerow(["ID", "Zone/Area", "Speaker", "When it's heard", "Current line", "New line"])
    w.writerow(sys.argv[1:7])
with open('docs/dialogue/dec12_lines_ids.txt', 'a', encoding='utf-8', newline='\n') as f:
    f.write(sys.argv[1] + '\n')
