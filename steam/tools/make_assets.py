"""Steam kit, Part A: builds every store and library graphic in steam/assets/ from the game's approved art.

    python steam/tools/make_assets.py

Sources (nothing new is drawn; every picture is a crop, a resize or a layering of approved art):
  - G:/My Drive/Card Game Art/Approved_KeyArt/ (TITLE-KEYART, LOAD-TOWN, STEAM-HERO-4K, LOGO-WORDMARK, APP-ICON)
  - steam/screenshots/source/battle_board.jpg (a 1920x1080 frame of the running game, for the "battle" variant)
Sizes are the Steamworks sizes checked on Dec 23 2026 (steam/steamworks_facts_dec23.md).
"""
from __future__ import annotations

import os
import sys

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
KEYART = os.environ.get("WAYWARD_KEYART", "G:/My Drive/Card Game Art/Approved_KeyArt")
OUT = os.path.join(ROOT, "steam", "assets")
DEC23 = True
BATTLE = os.path.join(ROOT, "steam", "screenshots", "source", "battle_board.jpg")


def art(name: str) -> Image.Image:
    return Image.open(os.path.join(KEYART, name + ".png"))


def cover(img: Image.Image, width: int, height: int, focus: tuple[float, float] = (0.5, 0.5), zoom: float = 1.0) -> Image.Image:
    """The largest crop of `img` with the wanted shape (made `zoom` times smaller), centred on `focus`, resized to the size."""
    img = img.convert("RGB")
    shape = width / height
    crop_w = min(img.width, img.height * shape) / zoom
    crop_h = crop_w / shape
    left = min(max(focus[0] * img.width - crop_w / 2, 0), img.width - crop_w)
    top = min(max(focus[1] * img.height - crop_h / 2, 0), img.height - crop_h)
    box = (int(round(left)), int(round(top)), int(round(left + crop_w)), int(round(top + crop_h)))
    return img.crop(box).resize((width, height), Image.LANCZOS)


def logo_full() -> Image.Image:
    logo = art("LOGO-WORDMARK").convert("RGBA")
    return logo.crop(logo.getbbox())


def logo_words() -> Image.Image:
    """The wordmark's lettering without the row of Path emblems (for the small capsule, where the letters must stay
    readable at 120x45). The path that trails from the letters down to the emblems is faded out, not cut."""
    logo = logo_full()
    cut = int(logo.height * 0.535)
    fade = int(logo.height * 0.05)
    words = logo.crop((0, 0, logo.width, cut + fade))
    alpha = words.getchannel("A")
    pixels = alpha.load()
    for y in range(cut - fade, cut + fade):
        keep = 1.0 - (y - (cut - fade)) / (2.0 * fade)
        for x in range(words.width):
            pixels[x, y] = int(pixels[x, y] * keep)
    words.putalpha(alpha)
    return words.crop(words.getbbox())


def place(canvas: Image.Image, logo: Image.Image, centre: tuple[float, float], width: float, glow: float = 0.6) -> Image.Image:
    """Lays `logo` on `canvas`, `width` (a fraction of the canvas width) wide, centred at `centre` (fractions), over a soft
    dark glow so the lettering reads on a busy picture."""
    canvas = canvas.convert("RGBA")
    w = int(canvas.width * width)
    h = int(logo.height * w / logo.width)
    mark = logo.resize((w, h), Image.LANCZOS)
    x = int(canvas.width * centre[0] - w / 2)
    y = int(canvas.height * centre[1] - h / 2)
    if glow > 0:
        pad = max(8, w // 10)
        shade = Image.new("L", (w + pad * 2, h + pad * 2), 0)
        shade.paste(mark.getchannel("A"), (pad, pad))
        shade = shade.filter(ImageFilter.GaussianBlur(max(3, w // 28))).point(lambda v: int(min(255, v * 1.6) * glow))
        dark = Image.new("RGBA", shade.size, (14, 16, 38, 255))
        dark.putalpha(shade)
        canvas.alpha_composite(dark, (x - pad, y - pad))
    canvas.alpha_composite(mark, (x, y))
    return canvas.convert("RGB")


def save(img: Image.Image, name: str, size: tuple[int, int]) -> None:
    assert img.size == size, "%s is %s, wanted %s" % (name, img.size, size)
    # Dec 31: the capsules were replaced by the ones with a fan of cards (make_capsules_dec31.py); these older ones are kept
    # in assets/_dec23/ (make_capsules_dec31.py sets DEC23 to False for its own)
    old = DEC23 and "_capsule" in name and name != "library_capsule.png"
    path = os.path.join(OUT, "_dec23", name) if old else os.path.join(OUT, name)
    if name.endswith(".jpg"):
        img.convert("RGB").save(path, quality=95, subsampling=0)
    else:
        img.save(path, optimize=True)
    print("%-44s %dx%d" % (name, img.width, img.height))


def battle_art(width: int, height: int, focus: tuple[float, float], zoom: float) -> Image.Image | None:
    if not os.path.exists(BATTLE):
        return None
    return cover(Image.open(BATTLE), width, height, focus, zoom)


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    key = art("TITLE-KEYART")
    town = art("LOAD-TOWN")
    full = logo_full()
    words = logo_words()

    # --- Header capsule 920x430 (also the library header) ---
    header_a = place(cover(key, 920, 430, (0.5, 0.52)), full, (0.62, 0.33), 0.56)
    save(header_a, "header_capsule_A_wanderer.png", (920, 430))
    header_c = place(cover(town, 920, 430, (0.5, 0.40)), full, (0.56, 0.42), 0.60)
    save(header_c, "header_capsule_C_town.png", (920, 430))
    board = battle_art(920, 430, (0.485, 0.445), 1.6)
    if board is not None:
        save(place(board, full, (0.5, 0.25), 0.50, 0.85), "header_capsule_B_battle.png", (920, 430))
    save(header_a, "library_header.png", (920, 430))

    # --- Main capsule 1232x706 ---
    save(place(cover(key, 1232, 706, (0.5, 0.5)), full, (0.60, 0.27), 0.60), "main_capsule_A_wanderer.png", (1232, 706))
    save(place(cover(town, 1232, 706, (0.5, 0.5)), full, (0.55, 0.36), 0.62), "main_capsule_C_town.png", (1232, 706))
    board = battle_art(1232, 706, (0.485, 0.43), 1.45)
    if board is not None:
        save(place(board, full, (0.5, 0.21), 0.50, 0.85), "main_capsule_B_battle.png", (1232, 706))

    # --- Small capsule 462x174: the logo nearly fills it; the top-left corner stays clear of the title ---
    small_art = ImageEnhance.Brightness(cover(key, 462, 174, (0.60, 0.40), 1.25)).enhance(0.92)
    save(place(small_art, words, (0.52, 0.55), 0.90, 0.8), "small_capsule_A_words.png", (462, 174))
    save(place(small_art, full, (0.53, 0.52), 0.68, 0.8), "small_capsule_B_full_logo.png", (462, 174))
    small_w = ImageEnhance.Brightness(cover(key, 462, 174, (0.17, 0.62), 2.3)).enhance(0.95)
    save(place(small_w, words, (0.60, 0.56), 0.74, 0.8), "small_capsule_C_wanderer.png", (462, 174))

    # --- Vertical capsule 748x896 and library capsule 600x900 ---
    save(place(cover(key, 748, 896, (0.30, 0.5)), full, (0.5, 0.17), 0.90), "vertical_capsule.png", (748, 896))
    save(place(cover(key, 600, 900, (0.27, 0.5)), full, (0.5, 0.15), 0.92), "library_capsule.png", (600, 900))

    # --- Library hero 3840x1240: art only, no text. Batch 25 (Dec 27): STEAM-HERO-4K is painted at the native size and is used
    # as it is, pixel for pixel (no crop, no resize, no sharpening). Without it the older STEAM-HERO (2206x713) is enlarged 1.74x. ---
    if os.path.exists(os.path.join(KEYART, "STEAM-HERO-4K.png")):
        hero = art("STEAM-HERO-4K").convert("RGB")
        assert hero.size == (3840, 1240), "STEAM-HERO-4K is %s, wanted 3840x1240" % (hero.size,)
    else:
        hero = art("STEAM-HERO").convert("RGB").resize((3840, 1240), Image.LANCZOS).filter(ImageFilter.UnsharpMask(2.0, 60, 2))
    save(hero, "library_hero.png", (3840, 1240))

    # --- Library logo: the wordmark alone on transparency, 1280 wide ---
    lib_logo = full.resize((1280, int(round(full.height * 1280 / full.width))), Image.LANCZOS)
    assert lib_logo.height <= 720
    save(lib_logo, "library_logo.png", lib_logo.size)

    # --- Icons: the emblem without the rounded square's black corners ---
    icon = art("APP-ICON").convert("RGB")
    # the approved icon is a rounded square on black: the four black corners take the blue of the square's edge
    edge = icon.getpixel((icon.width // 2, 10))
    for corner in ((0, 0), (icon.width - 1, 0), (0, icon.height - 1), (icon.width - 1, icon.height - 1)):
        ImageDraw.floodfill(icon, corner, edge, thresh=60)
    inset = int(icon.width * 0.012)
    icon = icon.crop((inset, inset, icon.width - inset, icon.height - inset))
    save(icon.resize((184, 184), Image.LANCZOS), "app_icon_184.jpg", (184, 184))
    save(icon.resize((512, 512), Image.LANCZOS), "shortcut_icon_512.png", (512, 512))

    # --- Events ---
    save(place(cover(key, 800, 450, (0.5, 0.5)), full, (0.60, 0.28), 0.60), "event_cover_800x450.png", (800, 450))
    save(cover(key, 1920, 622, (0.5, 0.42)), "event_header_1920x622.png", (1920, 622))

    # --- Page background 1438x810: the key art, softened and darkened so page text reads over it ---
    back = cover(key, 1438, 810).filter(ImageFilter.GaussianBlur(3))
    back = Image.blend(back, Image.new("RGB", back.size, (16, 20, 44)), 0.55)
    save(back, "page_background_1438x810.png", (1438, 810))
    return 0


if __name__ == "__main__":
    sys.exit(main())
