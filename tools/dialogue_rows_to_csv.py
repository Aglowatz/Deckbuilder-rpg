"""Dec 8: writes docs/dialogue/<tag>_lines.csv and <tag>_lines_ids.txt from docs/dialogue/<tag>_rows.json (a list of
[id, area, speaker, when, current line, new line]).   python tools/dialogue_rows_to_csv.py dec08"""
import csv, json, sys
tag = sys.argv[1]
rows = json.load(open(f"docs/dialogue/{tag}_rows.json", encoding="utf-8"))
with open(f"docs/dialogue/{tag}_lines.csv", "w", encoding="utf-8-sig", newline="") as f:
    w = csv.writer(f, quoting=csv.QUOTE_ALL)
    w.writerow(["ID", "Zone/Area", "Speaker", "When it's heard", "Current line", "New line"])
    w.writerows(rows)
open(f"docs/dialogue/{tag}_lines_ids.txt", "w", encoding="utf-8", newline="\n").write("\n".join(r[0] for r in rows) + "\n")
print(len(rows), "rows")
