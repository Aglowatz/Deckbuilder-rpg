#!/usr/bin/env python3
"""Steam kit, Part H1: a mock-up of the store page from the kit's own files.

    python steam/tools/make_store_preview.py

Reads steam/store_text.md (the short description, the About This Game BBCode, the tags) and writes
steam/preview/store_preview.html, which shows them with the header capsule, the screenshots and the clips, roughly the way a
Steam store page lays them out. It is a mock-up for reading the text in place: it is not Steam's page and uses none of Steam's files.
"""
import html, os, re

HERE = os.path.dirname(os.path.abspath(__file__))
STEAM = os.path.dirname(HERE)


def code_blocks(text, heading):
    """The fenced blocks under the '## <heading>' section."""
    start = text.index("\n## " + heading)
    end = text.find("\n## ", start + 4)
    section = text[start:end if end > 0 else len(text)]
    return re.findall(r"```\n(.*?)\n```", section, re.S)


def bbcode_to_html(bb):
    out, in_list = [], False
    for raw in bb.split("\n"):
        line = html.escape(raw.strip())
        line = re.sub(r"\[b\](.*?)\[/b\]", r"<b>\1</b>", line)
        line = re.sub(r"\[i\](.*?)\[/i\]", r"<i>\1</i>", line)
        clip = re.fullmatch(r"\[img\](.*?)\[/img\]", line)
        if line == "[list]":
            out.append("<ul>"); in_list = True
        elif line == "[/list]":
            out.append("</ul>"); in_list = False
        elif line.startswith("[*]"):
            out.append("<li>%s</li>" % line[3:])
        elif re.fullmatch(r"\[h2\](.*?)\[/h2\]", line):
            out.append("<h2>%s</h2>" % line[4:-5])
        elif clip:
            name = clip.group(1)
            if name.endswith((".webm", ".mp4")):
                out.append('<video class="clip" src="../description_media/%s" autoplay loop muted playsinline></video>' % name)
            else:
                out.append('<img class="clip" src="../description_media/%s">' % name)
        elif line == "":
            out.append("" if in_list else "<br>")
        else:
            out.append(line + ("" if in_list else "<br>"))
    return "\n".join(out)


def main():
    text = open(os.path.join(STEAM, "store_text.md"), encoding="utf-8").read()
    short = code_blocks(text, "1. Short description")[0].strip()
    about = code_blocks(text, "2. About This Game")[0]
    tags = re.findall(r"^\| \d+ \| ([^|]+?) \|", text, re.M)
    shots = sorted(f for f in os.listdir(os.path.join(STEAM, "screenshots")) if re.match(r"\d\d_.*\.jpg$", f))
    trailers = sorted(f for f in os.listdir(os.path.join(STEAM, "trailers")) if f.endswith(".mp4")) if os.path.isdir(os.path.join(STEAM, "trailers")) else []
    thumbs = "".join('<a href="../screenshots/%s"><img src="../screenshots/%s" title="%s"></a>' % (f, f, f) for f in shots)
    films = "".join('<video src="../trailers/%s" controls preload="none" poster="../assets/main_capsule_D_cards.png" title="%s"></video>' % (f, f) for f in trailers[:2])
    page = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>The Wayward Path: store page preview</title>
<style>
body{margin:0;background:#1b2838;color:#c6d4df;font-family:Arial,Helvetica,sans-serif;font-size:14px;line-height:1.5}
.note{background:#a34c25;color:#fff;padding:8px 16px;font-size:13px}
.wrap{width:940px;margin:0 auto;padding:16px 0 60px}
h1{color:#fff;font-weight:normal;font-size:26px;margin:8px 0 12px}
.top{display:flex;gap:16px;background:#0f1c2b;padding:0}
.media{width:600px}.media .big{width:600px;height:338px;object-fit:cover;display:block}
.strip{display:flex;gap:4px;overflow-x:auto;padding:4px 0}.strip img,.strip video{width:116px;height:65px;object-fit:cover}
.side{width:324px;padding-right:0}.side img.header{width:324px;display:block}
.short{font-size:13px;margin:10px 0;color:#c6d4df}
.row{font-size:12px;color:#556772;margin:3px 0}.row b{color:#66c0f4;font-weight:normal}
.tags span{display:inline-block;background:rgba(103,193,245,.2);color:#67c1f5;padding:2px 7px;margin:2px 2px 0 0;border-radius:2px;font-size:11px}
.buy{background:linear-gradient(90deg,#4b6a8a,#2c4057);color:#fff;padding:16px;margin:24px 0;font-size:21px;border-radius:4px}
.about{width:616px}.about h2{color:#fff;font-size:14px;text-transform:uppercase;letter-spacing:2px;font-weight:normal;border-bottom:1px solid #2f4861;padding-bottom:4px;margin:26px 0 10px}
.about h2.first{background:none}.about ul{margin:6px 0 6px 0;padding-left:22px}.about .clip{width:616px;display:block;margin:12px 0}
.about b{color:#fff}
</style></head><body>
<div class="note">A mock-up made from steam/store_text.md on this PC. Not Steam's page. Price and dates are placeholders.</div>
<div class="wrap">
<h1>The Wayward Path</h1>
<div class="top">
 <div class="media"><img class="big" src="../screenshots/%(first)s"><div class="strip">%(films)s%(thumbs)s</div></div>
 <div class="side"><img class="header" src="../assets/header_capsule_D_cards_right.png">
  <div class="short">%(short)s</div>
  <div class="row">RELEASE DATE: <b>Coming soon</b></div>
  <div class="row">DEVELOPER: <b>Alex Glowatz (placeholder)</b></div>
  <div class="row">PUBLISHER: <b>Alex Glowatz (placeholder)</b></div>
  <div class="row" style="margin-top:8px">Popular user-defined tags for this product:</div>
  <div class="tags">%(tags)s</div>
 </div>
</div>
<div class="buy">Buy The Wayward Path &nbsp; <span style="float:right;font-size:15px">$19.99 (suggested; you decide)</span></div>
<div class="about"><h2>About This Game</h2>
%(about)s
</div>
<p style="margin-top:40px;color:#556772">Small capsule as it shows in lists:<br>
<img src="../assets/small_capsule_E_one_card.png" width="231"> <img src="../assets/small_capsule_E_one_card.png" width="120"></p>
</div></body></html>
""" % {"first": shots[0] if shots else "", "films": films, "thumbs": thumbs, "short": html.escape(short),
       "tags": "".join("<span>%s</span>" % html.escape(t) for t in tags[:5]) + "<span>+</span>", "about": bbcode_to_html(about)}
    os.makedirs(os.path.join(STEAM, "preview"), exist_ok=True)
    path = os.path.join(STEAM, "preview", "store_preview.html")
    open(path, "w", encoding="utf-8", newline="\n").write(page)
    print("wrote", path, "(%d screenshots, %d trailers, %d tags)" % (len(shots), len(trailers), len(tags)))


if __name__ == "__main__":
    main()
