"""Dec 18 (trailer v2): adds or replaces shots in the shot list from a JSON file (or stdin), keeping the house layout.
    python trailer/scripts/shot_set.py new_shots.json        (a list of shot entries; an entry with an existing id replaces it)
    python trailer/scripts/shot_set.py --remove id1,id2
"""
import json
import sys

import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import shots_format  # noqa: E402

LIST = "trailer/shots/shots.json"


def main():
    data = shots_format.load(LIST)
    shots = data["shots"]
    if len(sys.argv) > 2 and sys.argv[1] == "--remove":
        gone = set(sys.argv[2].split(","))
        data["shots"] = [shot for shot in shots if shot["id"] not in gone]
    else:
        new = json.load(open(sys.argv[1], encoding="utf8")) if len(sys.argv) > 1 else json.load(sys.stdin)
        for entry in new:
            for index, shot in enumerate(shots):
                if shot["id"] == entry["id"]:
                    shots[index] = entry
                    break
            else:
                shots.append(entry)
    shots_format.save(LIST, data)
    print(f"{len(data['shots'])} shots")


if __name__ == "__main__":
    main()
