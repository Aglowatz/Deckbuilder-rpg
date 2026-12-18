"""Dec 18 (trailer v2): the checks the brief asks of every finished MP4, as one table.
   python trailer/scripts/check_mp4.py <file.mp4> [more.mp4 ...] [--md=report.md]

For each file: size, frame rate (and that it is constant), codecs, length, loudness (LUFS) and true peak, that the whole file decodes,
and the frame-motion check: how many frames repeat the frame before (a frozen picture) and the longest such run, over the whole file.
A still picture (a storybook page, the end card, a pop-up) is a run of repeats by design; a run inside moving footage is a stutter.
"""
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import motion  # noqa: E402


def probe(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_streams", "-show_format", "-of", "json", path], capture_output=True, text=True).stdout
    return json.loads(out)


def loudness(path):
    run = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True)
    text = run.stderr[run.stderr.rfind("Summary:"):]
    def number(key, unit):
        import re
        found = re.search(key + r":\s+(-?[\d.]+) " + unit, text)
        return float(found.group(1)) if found else float("nan")
    return run.returncode == 0, number("I", "LUFS"), number("Peak", "dBFS")


def check(path):
    info = probe(path)
    video = next(s for s in info["streams"] if s["codec_type"] == "video")
    audio = next(s for s in info["streams"] if s["codec_type"] == "audio")
    decoded, lufs, peak = loudness(path)
    rows = motion.measure(path, None, None, None, None)
    repeats = 0
    longest = 0
    run = 0
    runs = []
    for index, row in enumerate(rows):
        if index > 0 and row[1] < 0.02:
            repeats += 1
            run += 1
        else:
            if run >= 12:
                runs.append((index - run, run))
            longest = max(longest, run)
            run = 0
    longest = max(longest, run)
    if run >= 12:
        runs.append((len(rows) - run, run))
    return {
        "file": path.replace("\\", "/"), "size": f"{video['width']}x{video['height']}", "fps": video["r_frame_rate"], "constant": video["r_frame_rate"] == video["avg_frame_rate"],
        "video": video["codec_name"], "audio": audio["codec_name"], "seconds": float(info["format"]["duration"]), "frames": len(rows), "decoded": decoded,
        "lufs": lufs, "peak": peak, "repeats": repeats, "longest": longest, "runs": [(round(start / 60.0, 2), count) for start, count in runs],
        "mb": os.path.getsize(path) / 1e6,
    }


def main():
    files = [a for a in sys.argv[1:] if not a.startswith("--")]
    target = next((a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--md=")), None)
    lines = ["| File | Size | Rate | Codecs | Length | Loudness | Peak | Decodes | Repeated frames | Still runs of 0.2 s or more (start s, frames) |", "|---|---|---|---|---|---|---|---|---|---|"]
    for path in files:
        r = check(path)
        runs = ", ".join(f"{start} ({count})" for start, count in r["runs"]) or "none"
        lines.append(f"| `{os.path.basename(r['file'])}` | {r['size']} | {r['fps']}{'' if r['constant'] else ' VARIABLE'} | {r['video']}/{r['audio']} | {r['seconds']:.2f} s, {r['frames']} frames | {r['lufs']:.1f} LUFS | {r['peak']:.1f} dBFS | {'yes' if r['decoded'] else 'NO'} | {r['repeats']} (longest {r['longest']}) | {runs} |")
        print(lines[-1], flush=True)
    if target:
        with open(target, "w", encoding="utf8", newline="\n") as handle:
            handle.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
