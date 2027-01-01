"""Dec 31 (Part B): store capsules that show it is a card game: a fan of the game's own cards with the logo over the key art.

    bash tools/run_dec31_card_faces.sh "The Big Unit" "Toro Toro" "Mass Layoffs" "Landfill Leviathan" "Yeet"   (once: the card faces)
    python steam/tools/make_capsules_dec31.py

Only existing art is used: the approved key art and logo (as make_assets.py uses them) and card faces drawn by the game itself
(steam/_work/cards/<id>.png, saved by tools/dec31_card_faces_tool.gd from CardView). The Dec 23 capsules are in assets/_dec23/.
"""
import math
import os
import sys

from PIL import Image, ImageEnhance, ImageFilter

sys.path.insert(0, os.path.dirname(__file__))
import make_assets as kit  # noqa: E402

CARDS = os.path.join(kit.ROOT, "steam", "_work", "cards")
# left to right; the middle card is on top
FAN5 = ["B-25", "G-27", "B-32", "N-29", "R-36"]   # Yeet, Toro Toro, The Big Unit, Mass Layoffs, Landfill Leviathan
FAN3 = ["G-27", "B-32", "N-29"]


def card(card_id: str, height: int) -> Image.Image:
    img = Image.open(os.path.join(CARDS, card_id + ".png")).convert("RGBA")
    # the view's corners are nearly clear (alpha 17): make them fully clear
    alpha = img.getchannel("A").point(lambda v: 0 if v < 40 else v)
    img.putalpha(alpha)
    return img.resize((int(round(img.width * height / img.height)), height), Image.LANCZOS)


def fan(canvas: Image.Image, ids: list, centre: tuple, height: float, spread: float = 0.62, tilt: float = 9.0, lift: float = 0.07) -> Image.Image:
    """Lays the cards in a fan centred at `centre` (fractions of the canvas); `height` is a card's height as a fraction of the
    canvas height, `spread` the step between cards in card widths, `tilt` the degrees between neighbours."""
    canvas = canvas.convert("RGBA")
    h = int(canvas.height * height)
    count = len(ids)
    middle = (count - 1) / 2.0
    order = sorted(range(count), key=lambda i: -abs(i - middle))  # outer cards first, the middle one last (on top)
    for index in order:
        face = card(ids[index], h)
        offset = index - middle
        turned = face.rotate(-offset * tilt, resample=Image.BICUBIC, expand=True)
        x = int(canvas.width * centre[0] + offset * face.width * spread - turned.width / 2)
        y = int(canvas.height * centre[1] + abs(offset) ** 1.6 * h * lift - turned.height / 2)
        shadow = Image.new("RGBA", turned.size, (8, 8, 20, 255))
        shadow.putalpha(turned.getchannel("A").filter(ImageFilter.GaussianBlur(max(2, h // 40))).point(lambda v: int(v * 0.7)))
        _paste(canvas, shadow, x + max(2, h // 60), y + max(3, h // 40))
        _paste(canvas, turned, x, y)
    return canvas.convert("RGB")


def _paste(canvas: Image.Image, img: Image.Image, x: int, y: int) -> None:
    """alpha_composite that allows the picture to hang over the canvas edge."""
    left, top = max(0, -x), max(0, -y)
    right, bottom = min(img.width, canvas.width - x), min(img.height, canvas.height - y)
    if right <= left or bottom <= top:
        return
    canvas.alpha_composite(img.crop((left, top, right, bottom)), (x + left, y + top))


def dim(img: Image.Image, amount: float) -> Image.Image:
    return ImageEnhance.Brightness(img).enhance(amount)


def main() -> int:
    kit.DEC23 = False
    key = kit.art("TITLE-KEYART")
    full = kit.logo_full()
    words = kit.logo_words()

    # --- Header 920x430 ---
    # D: the logo on the left over the wanderer's road, the fan on the right
    back = dim(kit.cover(key, 920, 430, (0.5, 0.52)), 0.80)
    img = fan(back, FAN5, (0.755, 0.64), 0.80, 0.36, 8.0)
    kit.save(kit.place(img, full, (0.235, 0.42), 0.44, 0.9), "header_capsule_D_cards_right.png", (920, 430))
    # E: the logo on top, the fan across the bottom
    img = fan(back, FAN5, (0.5, 0.86), 0.78, 0.66, 7.0)
    kit.save(kit.place(img, full, (0.5, 0.25), 0.50, 0.9), "header_capsule_E_cards_below.png", (920, 430))

    # --- Main 1232x706 ---
    back = dim(kit.cover(key, 1232, 706, (0.5, 0.5)), 0.80)
    img = fan(back, FAN5, (0.5, 0.80), 0.70, 0.66, 7.0)
    kit.save(kit.place(img, full, (0.5, 0.21), 0.50, 0.9), "main_capsule_D_cards.png", (1232, 706))
    img = fan(back, FAN5, (0.745, 0.60), 0.76, 0.38, 8.0)
    kit.save(kit.place(img, full, (0.235, 0.42), 0.43, 0.9), "main_capsule_E_cards_right.png", (1232, 706))

    # --- Small 462x174: the lettering must stay readable at 120x45, so three cards only, at the right ---
    back = dim(kit.cover(key, 462, 174, (0.60, 0.40), 1.25), 0.78)
    img = fan(back, FAN3, (0.82, 0.60), 0.98, 0.42, 9.0, 0.04)
    kit.save(kit.place(img, words, (0.35, 0.54), 0.64, 0.9), "small_capsule_D_cards.png", (462, 174))
    img = fan(back, ["B-32"], (0.86, 0.52), 0.94, 0.5, 0.0)
    kit.save(kit.place(img, words, (0.38, 0.54), 0.70, 0.9), "small_capsule_E_one_card.png", (462, 174))

    # --- Vertical 748x896 ---
    back = dim(kit.cover(key, 748, 896, (0.30, 0.5)), 0.80)
    img = fan(back, FAN5, (0.5, 0.68), 0.46, 0.58, 8.0)
    kit.save(kit.place(img, full, (0.5, 0.19), 0.88, 0.9), "vertical_capsule_D_cards.png", (748, 896))
    return 0


if __name__ == "__main__":
    sys.exit(main())
