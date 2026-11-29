# Nov 28 (Part C.2): removes the three painted card slots from the draft baize (a stand-in until a clean picture is painted, Batch 22).
# Inside the slots and on their border band: the low frequencies come from the felt around them (normalized blur), the fine felt texture
# from the picture itself (inside) or from a nearby patch (on the band, where the painted outline sits).
import sys
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter, distance_transform_edt
src, dst = sys.argv[1], sys.argv[2]
a = np.asarray(Image.open(src).convert('RGB')).astype(np.float32)
H, W = a.shape[:2]
slots = [(197, 284, 444, 656), (467, 284, 714, 656), (737, 284, 983, 656)]
m = Image.new('L', (W, H), 0)
d = ImageDraw.Draw(m)
for x0, y0, x1, y1 in slots:
    d.rounded_rectangle((x0, y0, x1, y1), radius=16, fill=255)
inside = np.asarray(m) > 127
# distance to the slot edge (both sides)
dist_in = distance_transform_edt(inside)
dist_out = distance_transform_edt(~inside)
edge_dist = np.where(inside, dist_in, dist_out)
band = edge_dist <= 11
region = inside | band

def blur(arr, s):
    return gaussian_filter(arr, sigma=(s, s, 0))

def nblur(arr, weight, s):
    w = weight.astype(np.float32)[..., None]
    return blur(arr * w, s) / np.maximum(blur(np.repeat(w, 3, axis=2), s), 1e-4)

def laplace_fill(arr, hole, factor=8, iters=1500):
    # the low frequencies of the felt around the hole, carried smoothly across it
    h, w = arr.shape[:2]
    sh, sw = h // factor, w // factor
    small = np.asarray(Image.fromarray(np.clip(blur(arr, factor), 0, 255).astype(np.uint8)).resize((sw, sh), Image.BILINEAR)).astype(np.float32)
    small_hole = np.asarray(Image.fromarray((hole * 255).astype(np.uint8)).resize((sw, sh), Image.BILINEAR)) > 20
    filled = small.copy()
    filled[small_hole] = small[~small_hole].mean(axis=0)
    for _ in range(iters):
        avg = (np.roll(filled, 1, 0) + np.roll(filled, -1, 0) + np.roll(filled, 1, 1) + np.roll(filled, -1, 1)) / 4.0
        filled[small_hole] = avg[small_hole]
    big = np.asarray(Image.fromarray(np.clip(filled, 0, 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)).astype(np.float32)
    return blur(big, 6)

low_bg = laplace_fill(a, region)
high = a - blur(a, 4)
# the band's fine texture from 26 px away (outward for the outer half, inward for the inner half), never from the band itself
yy, xx = np.mgrid[0:H, 0:W]
high_band = high.copy()
for dy, dx in [(26, 26), (-26, -26), (26, -26), (-26, 26), (0, 40), (40, 0)]:
    sy = np.clip(yy + dy, 0, H - 1)
    sx = np.clip(xx + dx, 0, W - 1)
    ok = band & ~band[sy, sx] & (high_band is not None)
    take = ok & (np.abs(high_band - high).sum(axis=2) == 0)
    high_band[take] = high[sy[take], sx[take]]
new_high = np.where(band[..., None], high_band, high)
fixed = low_bg + new_high
# feather the join: full inside the region, fading over 6 px outside it
alpha = np.clip(1.0 - np.maximum(edge_dist - 11.0, 0.0) / 6.0, 0.0, 1.0)
alpha = np.where(region, 1.0, np.where(~inside & (edge_dist <= 17), alpha, 0.0))
out = a * (1 - alpha[..., None]) + fixed * alpha[..., None]
Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(dst, quality=92)
print('saved', dst)
