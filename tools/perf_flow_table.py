"""Dec 5 night (Part C): tables from tools/perf_flow_exported.sh runs - load times (the game's own timing, request to reveal) and frame
times (average, 1 % low, worst frames, frames over 33 / 50 ms), side by side for several runs.
    python tools/perf_flow_table.py <name>=<run> [<name>=<run> ...]      (run = docs/perf/runs/<run>_flow.log)
"""
import os
import re
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')


def read(run):
    path = os.path.join(ROOT, 'docs', 'perf', 'runs', run + '_flow.log')
    loads, frames, mem = {}, {}, {}
    if not os.path.exists(path):
        return loads, frames, mem
    for line in open(path, encoding='utf-8', errors='ignore'):
        found = re.search(r'loadtime (\w+): load_timing: \w+ (\d+) ms', line)
        if found:
            loads[found.group(1)] = int(found.group(2))
        found = re.search(r'frames label=(\w+) .*avg_ms=([\d.]+) avg_fps=([\d.]+) p99_ms=([\d.]+) low1_fps=([\d.]+) worst_ms=([\d/]+) over33=(\d+) over50=(\d+).*draw_calls=(\d+) static_mb=(\d+) vram_mb=(\d+) ram_mb=(\d+)', line)
        if found:
            frames[found.group(1)] = found.groups()[1:]
    return loads, frames, mem


def main():
    runs = [arg.split('=', 1) for arg in sys.argv[1:]]
    data = {name: read(run) for name, run in runs}
    names = [name for name, _run in runs]
    load_keys = []
    for name in names:
        for key in data[name][0]:
            if key not in load_keys and key != 'battle_leave':
                load_keys.append(key)
    print('### Load times (ms, from the request to the reveal)\n')
    print('| Load | ' + ' | '.join(names) + ' |')
    print('|---|' + '---:|' * len(names))
    for key in load_keys:
        print('| %s | %s |' % (key, ' | '.join(str(data[n][0].get(key, '-')) for n in names)))
    frame_keys = []
    for name in names:
        for key in data[name][1]:
            if key not in frame_keys:
                frame_keys.append(key)
    print('\n### Frame times (avg fps / 1 % low fps / worst frame ms / frames over 33 ms; draw calls; memory MB)\n')
    print('| Place | ' + ' | '.join(names) + ' |')
    print('|---|' + '---|' * len(names))
    for key in frame_keys:
        cells = []
        for n in names:
            row = data[n][1].get(key)
            if row is None:
                cells.append('-')
                continue
            avg_ms, avg_fps, p99, low1, worst, over33, over50, draws, static_mb, vram, ram = row
            cells.append('%s / %s / %s / %s; %s dc; %s RAM, %s VRAM' % (avg_fps, low1, worst.split('/')[0], over33, draws, ram, vram))
        print('| %s | %s |' % (key, ' | '.join(cells)))


if __name__ == '__main__':
    main()
