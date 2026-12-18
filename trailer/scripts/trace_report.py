"""Dec 18 (trailer v2): reads a shot's frame trace (capture.mjs --trace -> <id>.trace.csv) and says how even the motion is.
    python trailer/scripts/trace_report.py trailer/_capture/preview/<id>.trace.csv [--rows]
Per frame the game wrote: the camera's place, the hero's, the pointer's, the fastest card's, and the frame's wall-clock time.
For each of the four it prints the step per frame (median, smallest, largest while moving), how uneven it is (mean change of step
between neighbouring frames, as % of the median step), stalls (a frame that moved under 35 % of its neighbours) and jumps (over 180 %).
"""
import csv
import math
import sys


def series(rows, keys):
    out = []
    for a, b in zip(rows, rows[1:]):
        out.append(math.sqrt(sum((float(b[k]) - float(a[k])) ** 2 for k in keys)))
    return out


def describe(name, steps, unit, floor):
    moving = [s for s in steps if s > floor]
    if len(moving) < 5:
        return f"  {name:8s} still"
    med = sorted(moving)[len(moving) // 2]
    stalls = jumps = 0
    change = []
    for i in range(2, len(steps) - 2):
        near = sorted([steps[i - 2], steps[i - 1], steps[i + 1], steps[i + 2]])
        local = (near[1] + near[2]) / 2
        if local <= floor:
            continue
        change.append(abs(steps[i] - steps[i - 1]) / med)
        if steps[i] < 0.35 * local:
            stalls += 1
        if steps[i] > 1.8 * local:
            jumps += 1
    uneven = 100 * sum(change) / max(1, len(change))
    return (f"  {name:8s} moving {len(moving):4d} frames, step median {med:.4f} {unit} (min {min(moving):.4f}, max {max(moving):.4f}), "
            f"uneven {uneven:.1f} %, stalls {stalls}, jumps {jumps}")


def report(path, rows_wanted=False):
    rows = list(csv.DictReader(open(path, encoding="utf8")))
    cam = series(rows, ["cam_x", "cam_y", "cam_z"])
    hero = series(rows, ["hero_x", "hero_z"])
    mouse = series(rows, ["mouse_x", "mouse_y"])
    card = [0.0 if (float(b["card_x"]) == 0 or float(a["card_x"]) == 0) else math.hypot(float(b["card_x"]) - float(a["card_x"]), float(b["card_y"]) - float(a["card_y"])) for a, b in zip(rows, rows[1:])]
    deltas = sorted(set(round(float(r["delta"]), 5) for r in rows))
    wall = [float(r["wall_ms"]) for r in rows[1:]]
    print(f"{path}: {len(rows)} frames; game step per frame {deltas[:3]}{' ...' if len(deltas) > 3 else ''} s; "
          f"wall time per frame median {sorted(wall)[len(wall) // 2]:.0f} ms, worst {max(wall):.0f} ms")
    print(describe("camera", cam, "m", 0.0005))
    print(describe("hero", hero, "m", 0.0005))
    print(describe("pointer", mouse, "px", 0.05))
    print(describe("card", card, "px", 0.05))
    if rows_wanted:
        for i in range(0, len(cam), 1):
            print(f"{i:4d} cam {cam[i]:.4f} hero {hero[i]:.4f} mouse {mouse[i]:7.2f} card {card[i]:7.2f} wall {wall[i]:6.0f}")
    return {"camera": cam, "hero": hero, "pointer": mouse, "card": card, "wall": wall}


if __name__ == "__main__":
    report(sys.argv[1], "--rows" in sys.argv)
