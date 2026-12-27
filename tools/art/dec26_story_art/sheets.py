import os
from PIL import Image, ImageDraw, ImageFont
src = r"C:/Dev/Deckbuilder-rpg/assets/art/keyart/"
out = r"C:/Dev/Deckbuilder-rpg/docs/art_review/"
CH = [
 ("1_title_opening", ["TITLE-KEYART","TITLE-KEYART-NIGHT","STORY-WAKE-NIGHT","STORY-WAKE","ZONE-TITLE-START","LOAD-DUNGEON"]),
 ("2_crosspath_memories", ["LOAD-TOWN","ZONE-TITLE-TOWN","STORY-MEMORY-1","STORY-MEMORY-2","STORY-MEMORY-3","STORY-MEMORY-4"]),
 ("3_gainlands", ["LOAD-GAINLANDS","ZONE-TITLE-GAINLANDS","STORY-RESCUE","STORY-CLENCH-THRONE","STORY-FLEX"]),
 ("4_buffet", ["LOAD-BUFFET","ZONE-TITLE-BUFFET","STORY-REVEAL-KITCHEN","STORY-DOPPEL","STORY-WONDER"]),
 ("5_dna", ["LOAD-DNA","ZONE-TITLE-DNA","STORY-APPROVAL","STORY-VACANCY"]),
 ("6_dump", ["LOAD-DUMP","ZONE-TITLE-DUMP","STORY-ROTHEART","STORY-SEVER"]),
 ("7_capital_primm", ["LOAD-CAPITAL","ZONE-TITLE-CAPITAL","STORY-CAPTURE","STORY-MODEL-ROOM","STORY-KEPT-FACE","STORY-PRIMM-P1","STORY-PRIMM-P2","STORY-PRIMM-FALL","STORY-PRIMM"]),
 ("8_ending", ["STORY-EPI-MODEL-FALLS","STORY-THRONE","STORY-FACADE-FALLS","STORY-EPI-RIFTS-CLOSE","STORY-EPI-PRIMM-SEES","STORY-EPI-WRINKLES","STORY-EPI-FILE-COMPLETE","STORY-EPI-TOGETHER","STORY-EPI-DECREE","STORY-CREDITS-PANORAMA"]),
 ("9_epilogue_other", ["STORY-GRAVESIDE","STORY-FUNERAL","STORY-HOME","STORY-CELL-4","STORY-REUNION","LOGO-WORDMARK","LOGO-EMBLEM","APP-ICON"]),
]
f = ImageFont.truetype("arialbd.ttf", 20)
def load(i):
    im = Image.open(src+i+".webp").convert("RGBA"); bg = Image.new("RGBA", im.size, (48,48,52,255)); bg.alpha_composite(im); return bg.convert("RGB")
def sheet(name, ids, cols, cw=480, chh=270):
    rows=(len(ids)+cols-1)//cols; lab=30; pad=8
    S=Image.new("RGB",(cols*(cw+pad)+pad, rows*(chh+lab+pad)+pad),(18,18,20)); d=ImageDraw.Draw(S)
    for n,i in enumerate(ids):
        im=load(i); im.thumbnail((cw,chh), Image.LANCZOS)
        x=pad+(n%cols)*(cw+pad); y=pad+(n//cols)*(chh+lab+pad)
        d.text((x+2,y+3), i, fill=(255,235,170), font=f)
        S.paste(im,(x+(cw-im.width)//2, y+lab+(chh-im.height)//2))
    S.save(out+name+".jpg", quality=88); print(name, S.size)
allids=[i for _,l in CH for i in l]
have=sorted(os.path.splitext(x)[0] for x in os.listdir(src) if x.endswith(".webp"))
print("missing from order:", set(have)-set(allids), "extra:", set(allids)-set(have), len(allids))
sheet("story_art_sheet", allids, 6)
for name,l in CH: sheet("story_art_ch"+name, l, 3)
os.makedirs(out+"thumbs", exist_ok=True)
for i in allids:
    im=load(i); h=round(im.height*320/im.width); im.resize((320,h),Image.LANCZOS).save(out+"thumbs/"+i+".jpg", quality=85)
# reference crops for the Dump rows (Dec 27: only with STORY_ART_REFS=1; the crops in the repo show the pictures as they were on Dec 26,
# before Batch 25 replaced them, and a plain re-run of the sheets must not overwrite them)
if os.environ.get("STORY_ART_REFS") == "1":
    ref = r"C:/Dev/Deckbuilder-rpg/docs/art_requests/refs/"; os.makedirs(ref, exist_ok=True)
    def crop(i,box,name):
        im=load(i); c=im.crop((int(box[0]*im.width),int(box[1]*im.height),int(box[2]*im.width),int(box[3]*im.height))); c.save(ref+name, quality=92); print(name,c.size)
    crop("LOAD-DUMP",(0.28,0.22,1.0,0.72),"batch25_LOAD-DUMP_cars_to_remove.jpg")
    crop("TITLE-KEYART",(0.78,0.18,1.0,0.5),"batch25_TITLE-KEYART_dump_corner_to_repaint.jpg")
    crop("STORY-CREDITS-PANORAMA",(0.84,0.35,1.0,0.75),"batch25_CREDITS-PANORAMA_dump_corner_to_repaint.jpg")
