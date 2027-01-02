#!/usr/bin/env python3
"""Steam kit, Part H1: check every file of the kit against Steam's rules as noted in steam/steamworks_facts_dec23.md.

    python steam/tools/check_kit.py

Checks image sizes and formats, the screenshots, every video with ffprobe (codec, size, frame rate, length, file size), the
text limits (short description, tags, the About text) and the upload scripts (placeholders in, no password anywhere).
Writes steam/preview/checks.md and exits 1 when a check fails. It reads files only; it contacts nothing.
"""
import json, os, re, subprocess, sys
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
STEAM = os.path.dirname(HERE)
rows, failed = [], []

ASSETS = {  # file: (width, height, formats)
    # Dec 31: the capsules with a fan of cards (make_capsules_dec31.py); the Dec 23 ones are kept in assets/_dec23/
    "header_capsule_D_cards_right.png": (920, 430, "PNG"), "header_capsule_E_cards_below.png": (920, 430, "PNG"),
    "small_capsule_D_cards.png": (462, 174, "PNG"), "small_capsule_E_one_card.png": (462, 174, "PNG"),
    "main_capsule_D_cards.png": (1232, 706, "PNG"), "main_capsule_E_cards_right.png": (1232, 706, "PNG"),
    "vertical_capsule_D_cards.png": (748, 896, "PNG"), "library_capsule.png": (600, 900, "PNG"),
    "library_header.png": (920, 430, "PNG"), "library_hero.png": (3840, 1240, "PNG"),
    "library_logo.png": (1280, 641, "PNG"), "app_icon_184.jpg": (184, 184, "JPEG"),
    "shortcut_icon_512.png": (512, 512, "PNG"), "event_cover_800x450.png": (800, 450, "PNG"),
    "event_header_1920x622.png": (1920, 622, "PNG"), "page_background_1438x810.png": (1438, 810, "PNG"),
}


def check(group, name, ok, detail):
    rows.append((group, name, "PASS" if ok else "FAIL", detail))
    if not ok:
        failed.append("%s: %s (%s)" % (group, name, detail))


def note(group, name, detail):
    rows.append((group, name, "note", detail))


def probe(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-print_format", "json", "-show_streams", "-show_format", path],
                         capture_output=True, text=True).stdout
    data = json.loads(out or "{}")
    video = next((s for s in data.get("streams", []) if s["codec_type"] == "video"), None)
    audio = next((s for s in data.get("streams", []) if s["codec_type"] == "audio"), None)
    return video, audio, data.get("format", {})


def rate(text):
    a, b = text.split("/")
    return float(a) / float(b) if float(b) else 0.0


def moov_first(path):
    """True when the MP4's index (moov) comes before its data (mdat): 'fast start'."""
    with open(path, "rb") as f:
        pos, size = 0, os.path.getsize(path)
        while pos < size:
            f.seek(pos)
            head = f.read(16)
            if len(head) < 8:
                return False
            length, kind = int.from_bytes(head[:4], "big"), head[4:8]
            if length == 1:
                length = int.from_bytes(head[8:16], "big")
            if kind == b"moov":
                return True
            if kind == b"mdat" or length < 8:
                return False
            pos += length
    return False


def code_blocks(text, heading):
    start = text.index("\n## " + heading)
    end = text.find("\n## ", start + 4)
    return re.findall(r"```\n(.*?)\n```", text[start:end if end > 0 else len(text)], re.S)


def images():
    folder = os.path.join(STEAM, "assets")
    for name, (w, h, fmt) in ASSETS.items():
        path = os.path.join(folder, name)
        if not os.path.exists(path):
            check("graphics", name, False, "missing (library_hero.png is not in git: run make_assets.py)")
            continue
        im = Image.open(path)
        check("graphics", name, im.size == (w, h) and im.format == fmt, "%dx%d %s, %d KB" % (im.width, im.height, im.format, os.path.getsize(path) // 1024))
    logo = Image.open(os.path.join(folder, "library_logo.png"))
    check("graphics", "library_logo.png has a transparent background", logo.mode == "RGBA" and logo.getchannel("A").getextrema()[0] == 0, logo.mode)
    extra = sorted(set(f for f in os.listdir(folder) if f.endswith((".png", ".jpg"))) - set(ASSETS) - {"thumbnail_check.jpg"})
    check("graphics", "no file of an unknown size in assets/", not extra, ", ".join(extra) or "none")


def screenshots():
    folder = os.path.join(STEAM, "screenshots")
    shots = sorted(f for f in os.listdir(folder) if re.match(r"\d\d_.*\.jpg$", f))
    check("screenshots", "eight numbered screenshots", len(shots) == 8, "%d found" % len(shots))
    for name in shots:
        im = Image.open(os.path.join(folder, name))
        check("screenshots", name, im.size == (1920, 1080) and im.format == "JPEG", "%dx%d %s, %d KB" % (im.width, im.height, im.format, os.path.getsize(os.path.join(folder, name)) // 1024))
    alternates = os.path.join(folder, "alternates")
    for name in sorted(os.listdir(alternates)) if os.path.isdir(alternates) else []:
        im = Image.open(os.path.join(alternates, name))
        check("screenshots", "alternates/" + name, im.size == (1920, 1080), "%dx%d" % im.size)


def clips():
    folder = os.path.join(STEAM, "description_media")
    names = sorted(os.listdir(folder))
    check("description clips", "three to five clips, each as .webm and .mp4", 6 <= len(names) <= 10 and len(names) % 2 == 0, "%d files" % len(names))
    for name in names:
        path = os.path.join(folder, name)
        video, audio, fmt = probe(path)
        seconds, size = float(fmt.get("duration", 0)), os.path.getsize(path)
        ok = video is not None and int(video["width"]) <= 1170 and seconds <= 12.0 and size < 5 * 1024 * 1024 and audio is None
        check("description clips", name, ok, "%s %sx%s, %.1f s, %.2f MB, %s" % (video["codec_name"], video["width"], video["height"], seconds, size / 1048576, "silent" if audio is None else "HAS AUDIO"))


def trailers():
    folder = os.path.join(STEAM, "trailers")
    names = sorted(f for f in os.listdir(folder) if f.endswith(".mp4")) if os.path.isdir(folder) else []
    check("trailers", "three upload masters (Trailer V6: the 60 s master, the same with the other score, the 30 s teaser)", len(names) == 3, ", ".join(names) or "none: run steam/tools/make_trailer_masters.sh")
    for name in names:
        path = os.path.join(folder, name)
        video, audio, fmt = probe(path)
        fps, avg = rate(video["r_frame_rate"]), rate(video["avg_frame_rate"])
        mbps = float(fmt.get("bit_rate", 0)) / 1e6
        ok = (video["codec_name"] == "h264" and (int(video["width"]), int(video["height"])) == (1920, 1080) and abs(fps - 60) < 0.01
              and abs(avg - 60) < 0.05 and audio is not None and audio["codec_name"] == "aac" and int(audio["sample_rate"]) == 48000
              and int(audio["channels"]) == 2 and mbps >= 5.0 and moov_first(path))
        check("trailers", name, ok, "h264 %s %s, %sx%s, %.2f fps (avg %.2f), %.1f Mbps, %.1f s, %d MB; audio %s %s Hz %sch %d kbps; fast start %s" % (
            video.get("profile", "?"), video.get("pix_fmt", "?"), video["width"], video["height"], fps, avg, mbps, float(fmt["duration"]),
            os.path.getsize(path) // 1048576, audio["codec_name"] if audio else "NONE", audio["sample_rate"] if audio else "-",
            audio["channels"] if audio else "-", int(audio.get("bit_rate", 0)) // 1000 if audio else 0, "yes" if moov_first(path) else "NO"))
        if video.get("pix_fmt") == "yuvj420p":
            note("trailers", name + ": colour range", "full-range 4:2:0 (yuvj420p), as the trailer generator renders it. Steam re-encodes every upload; look at the dark scenes once on the store page.")


def texts():
    text = open(os.path.join(STEAM, "store_text.md"), encoding="utf-8").read()
    blocks = code_blocks(text, "1. Short description")
    for index, block in enumerate(blocks):
        name = "short description" if index == 0 else "short description, alternative %d" % index
        check("text", name, len(block.strip()) <= 300 and "\n" not in block.strip(), "%d characters (limit 300)" % len(block.strip()))
    stated = re.search(r"Plain text\. (\d+) characters", text)
    check("text", "the character count stated in store_text.md is right", stated is not None and int(stated.group(1)) == len(blocks[0].strip()), "stated %s, counted %d" % (stated.group(1) if stated else "?", len(blocks[0].strip())))
    about = code_blocks(text, "2. About This Game")[0]
    check("text", "About This Game: every BBCode tag is one Steam knows and is closed", bbcode_ok(about), "%d characters" % len(about))
    check("text", "About This Game: no web links", "http" not in about and "www." not in about and "[url" not in about, "")
    clips_named = re.findall(r"\[img\](.*?)\[/img\]", about)
    missing = [c for c in clips_named if not os.path.exists(os.path.join(STEAM, "description_media", c))]
    check("text", "About This Game: every clip it names is in description_media/", 3 <= len(clips_named) <= 5 and not missing, "%d clips; missing: %s" % (len(clips_named), ", ".join(missing) or "none"))
    pasted = "\n".join(blocks) + about + "\n".join(code_blocks(text, "6. System requirements"))
    banned = [w for w in ("roguelite", "roguelike", "rogue-lite", "rogue-like") if w in pasted.lower()]
    check("text", "nothing to paste says roguelite or roguelike", not banned, ", ".join(banned) or "none")
    unbuilt = [w for w in ("achievement", "steam cloud", "trading card", "leaderboard", "workshop") if w in pasted.lower()]
    check("text", "nothing to paste claims a Steam feature that is not built", not unbuilt, ", ".join(unbuilt) or "none")
    tags = re.findall(r"^\| \d+ \| ([^|]+?) \|", text, re.M)
    check("text", "tags", 5 <= len(tags) <= 20 and len(set(tags)) == len(tags), "%d tags, first five: %s" % (len(tags), ", ".join(tags[:5])))
    survey = open(os.path.join(STEAM, "content_survey_draft.md"), encoding="utf-8").read()
    start = survey.index("### The pre-generated disclosure")
    disclosure = re.findall(r"```\n(.*?)\n```", survey[start:], re.S)[0]
    note("text", "AI disclosure (content survey)", "%d characters, %d words. No limit is published for this box; if the form cuts it, the first paragraph stands alone." % (len(disclosure), len(disclosure.split())))
    for name in sorted(os.listdir(STEAM)):
        if name.endswith(".md"):
            body = open(os.path.join(STEAM, name), encoding="utf-8").read()
            for ref in set(re.findall(r"`((?:assets|screenshots|trailers|description_media|steampipe|preview|tools)/[\w./-]+\.\w+)`", body)):
                if not os.path.exists(os.path.join(STEAM, ref)) and not os.path.exists(os.path.join(os.path.dirname(STEAM), ref)):
                    check("text", "%s names a file that exists" % name, False, ref)
    check("text", "every kit file a document names exists", not any(r[1].endswith("names a file that exists") for r in rows), "")


def bbcode_ok(bb):
    known = {"h1", "h2", "h3", "b", "i", "u", "strike", "list", "olist", "img", "*", "hr", "table", "tr", "th", "td", "quote", "code"}
    stack = []
    for closing, tag in re.findall(r"\[(/?)([a-z0-9*]+)[^\]]*\]", bb):
        if tag not in known:
            return False
        if tag in ("*", "hr"):
            continue
        if closing:
            if not stack or stack.pop() != tag:
                return False
        else:
            stack.append(tag)
    return not stack


def upload_scripts():
    folder = os.path.join(STEAM, "steampipe")
    app = open(os.path.join(folder, "app_build_APPID.vdf"), encoding="utf-8").read()
    depot = open(os.path.join(folder, "depot_build_DEPOTID.vdf"), encoding="utf-8").read()
    script = open(os.path.join(folder, "upload_build.ps1"), encoding="utf-8").read()
    check("upload scripts", "placeholders, no real ids", "<APPID>" in app and "<DEPOTID>" in app and "<DEPOTID>" in depot and not re.search(r'"(AppID|DepotID)"\s+"\d+"', app + depot), "<APPID>, <DEPOTID>")
    check("upload scripts", "the build is never set live by the script", not re.search(r'"SetLive"\s+"\w+"', app, re.I), "no SetLive branch")
    check("upload scripts", ".bat files and the readme are left out of the depot", '"*.bat"' in depot and "README" in depot, "FileExclusion lines")
    lowered = script.lower()
    check("upload scripts", "no password or Steam Guard code is taken, kept or passed", not re.search(r"\$\w*(password|passw|guard|twofactor)\w*", lowered) and "securestring" not in lowered and "+set_steam_guard_code" not in lowered and re.search(r"\+login \$steamuser \+run_app_build", lowered) is not None, "steamcmd asks for them itself")
    check("upload scripts", "it asks before uploading", "YES" in script and "Read-Host" in script, "type YES")


def main():
    images(); screenshots(); clips(); trailers(); texts(); upload_scripts()
    lines = ["# Checks of the Steam kit", "",
             "Written by `python steam/tools/check_kit.py`. Every file is measured, not assumed. Rules: `steamworks_facts_dec23.md`.", "",
             "**Result: %s** (%d checks, %d failed)" % ("PASS" if not failed else "FAIL", sum(1 for r in rows if r[2] != "note"), len(failed)), ""]
    group = None
    for g, name, result, detail in rows:
        if g != group:
            lines += ["", "## " + g.capitalize(), "", "| Check | Result | Measured |", "|---|---|---|"]
            group = g
        lines.append("| %s | %s | %s |" % (name, result, detail))
    os.makedirs(os.path.join(STEAM, "preview"), exist_ok=True)
    open(os.path.join(STEAM, "preview", "checks.md"), "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    for line in failed:
        print("FAIL " + line)
    print("RESULT: %s (%d checks, %d failed) -> steam/preview/checks.md" % ("PASS" if not failed else "FAIL", sum(1 for r in rows if r[2] != "note"), len(failed)))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
