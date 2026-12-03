#!/usr/bin/env python
"""Lists cards and tokens whose rules text or script matches a regex: id | name | text || script.
   python tools/card_grep.py "token" [--field=text|script|both]"""
import glob
import os
import re
import sys

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
pat = re.compile(sys.argv[1], re.I)
field = "both"
for a in sys.argv[2:]:
    if a.startswith("--field="):
        field = a.split("=")[1]


def get(body, key):
    m = re.search(r'^%s = "((?:[^"\\]|\\.)*)"' % key, body, re.M)
    return m.group(1).replace('\\"', '"').replace("\\n", " / ").replace("\n", " / ") if m else ""


rows = []
for f in sorted(glob.glob("data/cards/*.tres") + glob.glob("data/tokens/*.tres")):
    body = open(f, encoding="utf-8").read()
    text, script = get(body, "rules_text"), get(body, "script_text")
    hay = text if field == "text" else script if field == "script" else text + "\n" + script
    if pat.search(hay):
        rows.append("%s | %s | %s || %s" % (get(body, "id"), get(body, "display_name"), text, script))
print("\n".join(rows))
print(len(rows), "cards")
