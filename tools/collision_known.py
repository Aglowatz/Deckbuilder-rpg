"""Dec 26 (Part B): the collision probe's findings against the list of known ones.

    python tools/collision_known.py <findings.json>            passes when every finding is on the known list (within 1.5 m)
    python tools/collision_known.py <findings.json> --accept   writes the findings as the new known list
    python tools/collision_known.py <findings.json> --add      keeps the list and adds what this run found that is not on it

The known list (tools/collision_known.json) is what was left on Dec 26 after the fixes: thin slivers and small corners, each
listed in docs/overnight_report.md. Anything new fails the nightly check; fix it (or re-bake: bash tools/run_collision_bake.sh).
"""
import json
import os
import sys

KNOWN = os.path.join(os.path.dirname(__file__), "collision_known.json")
NEAR = 1.5


def near(known_row, finding):
    """Is `finding` at the place of `known_row`? A row may carry its own reach ("near", metres): a thing that turns (the Gainlands'
    hamster wheels: a spoke is somewhere else in every run) is known over its whole width, not at one spot."""
    reach = float(known_row.get("near", NEAR))
    return abs(known_row["x"] - finding["x"]) <= reach and abs(known_row["z"] - finding["z"]) <= reach


def main():
    found = json.load(open(sys.argv[1], encoding="utf-8"))
    if "--accept" in sys.argv:
        rows = [{"area": f["area"], "state": f["state"], "kind": f["kind"], "x": round(f["x"], 1), "z": round(f["z"], 1), "m2": round(f["m2"], 2),
                 "what": str(f.get("what", ""))[:80]} for f in found]
        # rows with a reach of their own (things that move) are written by hand: they stay
        if os.path.exists(KNOWN):
            rows += [k for k in json.load(open(KNOWN, encoding="utf-8")) if "near" in k]
        json.dump(rows, open(KNOWN, "w", encoding="utf-8"), indent=0)
        print("collision_probe: %d findings written as the known list" % len(rows))
        return 0
    known = json.load(open(KNOWN, encoding="utf-8")) if os.path.exists(KNOWN) else []
    if "--add" in sys.argv:
        # keep the list and add what this run found on top (a finding that only shows in some runs: a wandering critter, a sliver)
        added = 0
        for f in found:
            if not any(k["area"] == f["area"] and k["state"] in (f["state"], "any") and k["kind"] == f["kind"] and near(k, f) for k in known):
                known.append({"area": f["area"], "state": f["state"], "kind": f["kind"], "x": round(f["x"], 1), "z": round(f["z"], 1), "m2": round(f["m2"], 2), "what": str(f.get("what", ""))[:80]})
                added += 1
        json.dump(known, open(KNOWN, "w", encoding="utf-8"), indent=0)
        print("collision_probe: %d findings added to the known list (%d now)" % (added, len(known)))
        return 0
    new = []
    for f in found:
        # the state is not compared: a place known before an area is freed is known after it too (some small findings show in one
        # state in one run and in the other state in the next)
        if not any(k["area"] == f["area"] and k["kind"] == f["kind"] and near(k, f) for k in known):
            new.append(f)
    for f in new[:40]:
        print("collision_probe: NEW %s %s (%s) at (%.1f, %.1f), %.2f m2  %s" % (f["kind"], f["area"], f["state"], f["x"], f["z"], f["m2"], str(f.get("what", ""))[:90]))
    pens = sum(1 for f in found if f["kind"] == "penetration")
    print("collision_probe: %s - %d penetrations and %d invisible walls found, %d of them new (known list: %d)" % ("FAILED" if new else "OK", pens, len(found) - pens, len(new), len(known)))
    return 1 if new else 0


if __name__ == "__main__":
    sys.exit(main())
