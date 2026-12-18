"""Dec 18 (trailer v2): frame-to-frame motion of a film, to find stutter by measurement.

    python trailer/scripts/motion.py <video> [--ss=1.0] [--t=4.0] [--roi=x,y,w,h] [--csv=out.csv] [--label=name] [--track=cursor]

For every frame of the window it prints / writes:
  diff   mean absolute difference to the frame before (0-255, on a 480x270 grey copy): 0 = the same picture twice (a duplicate)
  dx,dy  how far the whole picture moved since the frame before, in 1920x1080 pixels (phase correlation; a camera pan or a walk)
and a summary: duplicates, the jitter of the motion (how much a frame's step differs from its neighbours'), and skips (a step about
twice its neighbours' right after or before a near-zero one).

--roi limits the measurement to a part of the picture (1920x1080 pixels), e.g. the card being dragged.
--track=cursor follows the brightest small moving object instead (the pointer or a card): the centroid of what changed.
"""
import subprocess
import sys

import numpy as np

W, H = 480, 270
SCALE = 1920 / W


def read_frames(video, ss, t, roi):
    args = ["ffmpeg", "-v", "error"]
    if ss is not None:
        args += ["-ss", str(ss)]
    args += ["-i", video]
    if t is not None:
        args += ["-t", str(t)]
    vf = []
    if roi:
        x, y, w, h = roi
        vf.append(f"crop={w}:{h}:{x}:{y}")
    vf.append(f"scale={W}:{H}:flags=area")
    args += ["-vf", ",".join(vf), "-pix_fmt", "gray", "-f", "rawvideo", "-"]
    raw = subprocess.run(args, capture_output=True, check=True).stdout
    count = len(raw) // (W * H)
    return np.frombuffer(raw[: count * W * H], dtype=np.uint8).reshape(count, H, W).astype(np.float32)


def phase_shift(a, b, window):
    """Sub-pixel shift of b against a (pixels of the small copy)."""
    fa = np.fft.rfft2((a - a.mean()) * window)
    fb = np.fft.rfft2((b - b.mean()) * window)
    cross = fa * np.conj(fb)
    cross /= np.abs(cross) + 1e-6
    corr = np.fft.irfft2(cross, s=a.shape)
    peak = np.unravel_index(np.argmax(corr), corr.shape)

    def refine(values, index, size):
        left, mid, right = values[(index - 1) % size], values[index], values[(index + 1) % size]
        denom = left - 2 * mid + right
        return 0.0 if abs(denom) < 1e-9 else 0.5 * (left - right) / denom

    py, px = peak
    oy = refine(corr[:, px], py, corr.shape[0])
    ox = refine(corr[py, :], px, corr.shape[1])
    sy = py + oy
    sx = px + ox
    if sy > corr.shape[0] / 2:
        sy -= corr.shape[0]
    if sx > corr.shape[1] / 2:
        sx -= corr.shape[1]
    return -sx, -sy, float(corr[peak])


def measure(video, ss=None, t=None, roi=None, track=None):
    frames = read_frames(video, ss, t, roi)
    window = np.outer(np.hanning(H), np.hanning(W)).astype(np.float32)
    scale_x = (roi[2] / W) if roi else SCALE
    scale_y = (roi[3] / H) if roi else SCALE
    rows = []
    last_centroid = None
    for i in range(1, len(frames)):
        delta = np.abs(frames[i] - frames[i - 1])
        diff = float(delta.mean())
        if track == "cursor":
            mask = delta > 24
            if mask.sum() >= 4:
                ys, xs = np.nonzero(mask)
                centroid = (float(xs.mean()) * scale_x, float(ys.mean()) * scale_y)
            else:
                centroid = last_centroid
            if centroid is not None and last_centroid is not None:
                dx, dy = centroid[0] - last_centroid[0], centroid[1] - last_centroid[1]
            else:
                dx, dy = 0.0, 0.0
            last_centroid = centroid
            peak = 0.0
        else:
            dx, dy, peak = phase_shift(frames[i - 1], frames[i], window)
            dx *= scale_x
            dy *= scale_y
        rows.append((i, diff, dx, dy, peak))
    return rows


def summarize(rows, dup_eps=0.02):
    diffs = np.array([r[1] for r in rows])
    steps = np.array([np.hypot(r[2], r[3]) for r in rows])
    moving = np.median(diffs) > dup_eps * 4
    dups = int((diffs < dup_eps).sum()) if moving else 0
    # a "hitch": a frame whose step is under 35 % of the local median while the picture is moving, or over 180 % of it
    hitches = 0
    skips = 0
    jitter = []
    for i in range(3, len(steps) - 3):
        local = np.median(np.concatenate([steps[i - 3:i], steps[i + 1:i + 4]]))
        if local < 1.0:
            continue
        jitter.append(abs(steps[i] - local) / local)
        if steps[i] < 0.35 * local:
            hitches += 1
        if steps[i] > 1.8 * local:
            skips += 1
    return {
        "frames": len(rows) + 1,
        "duplicates": dups,
        "stalls": hitches,
        "jumps": skips,
        "jitter_pct": round(float(np.mean(jitter)) * 100, 1) if jitter else 0.0,
        "jitter_p95_pct": round(float(np.percentile(jitter, 95)) * 100, 1) if jitter else 0.0,
        "median_step_px": round(float(np.median(steps)), 2),
        "moving_frames": len(jitter),
    }


def main():
    opts = {}
    paths = []
    for arg in sys.argv[1:]:
        if arg.startswith("--"):
            key, _, value = arg[2:].partition("=")
            opts[key] = value
        else:
            paths.append(arg)
    if not paths:
        print(__doc__)
        sys.exit(2)
    roi = tuple(int(v) for v in opts["roi"].split(",")) if "roi" in opts else None
    rows = measure(paths[0], opts.get("ss"), opts.get("t"), roi, opts.get("track"))
    summary = summarize(rows)
    label = opts.get("label", paths[0])
    print(label, summary)
    if "csv" in opts:
        with open(opts["csv"], "w", encoding="utf8") as out:
            out.write("frame,diff,dx,dy,step\n")
            for i, diff, dx, dy, _ in rows:
                out.write(f"{i},{diff:.4f},{dx:.3f},{dy:.3f},{np.hypot(dx, dy):.3f}\n")
    if "dump" in opts:
        for i, diff, dx, dy, _ in rows:
            print(f"{i:4d} diff={diff:7.3f} dx={dx:8.2f} dy={dy:8.2f}")


if __name__ == "__main__":
    main()
