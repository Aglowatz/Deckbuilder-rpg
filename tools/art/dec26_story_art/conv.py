import sys, os, glob
from PIL import Image
src = r"C:/Dev/Deckbuilder-rpg/assets/art/keyart"
out = r"C:/Dev/Deckbuilder-rpg/docs/art_review/_work/view"
for f in sorted(glob.glob(src + "/*.webp")):
    im = Image.open(f)
    name = os.path.splitext(os.path.basename(f))[0]
    print(name, im.size, im.mode, os.path.getsize(f)//1024, "KB")
    im2 = im.convert("RGBA")
    bg = Image.new("RGBA", im2.size, (40,40,40,255)); bg.alpha_composite(im2); im2 = bg.convert("RGB")
    w = 1100; h = round(im2.height * w / im2.width)
    im2.resize((w,h), Image.LANCZOS).save(os.path.join(out, name + ".jpg"), quality=85)
