import sys, os
from PIL import Image, ImageDraw, ImageFont
src = r"C:/Dev/Deckbuilder-rpg/assets/art/"
out = r"C:/Dev/Deckbuilder-rpg/docs/art_review/_work/view/"
def sheet(name, ids, folder="portraits", cols=4, cw=275):
    ims=[]
    for i in ids:
        p = src+folder+"/"+i+(".webp" if not i.endswith(".png") else "")
        if not os.path.exists(p): print("missing", p); continue
        im = Image.open(p).convert("RGBA"); bg = Image.new("RGBA", im.size, (60,60,60,255)); bg.alpha_composite(im)
        im = bg.convert("RGB"); h = round(im.height*cw/im.width); ims.append((i, im.resize((cw,h), Image.LANCZOS), Image.open(p).size))
    rows = (len(ims)+cols-1)//cols
    ch = max(i[1].height for i in ims)+18
    S = Image.new("RGB",(cols*cw, rows*ch),(20,20,20)); d = ImageDraw.Draw(S)
    f = ImageFont.truetype("arial.ttf", 13)
    for n,(i,im,sz) in enumerate(ims):
        x=(n%cols)*cw; y=(n//cols)*ch
        S.paste(im,(x,y+18)); d.text((x+3,y+2), "%s %dx%d"%(i,sz[0],sz[1]), fill=(255,255,255), font=f)
    S.save(out+name+".jpg", quality=88); print(name, S.size)
if __name__=="__main__":
    sheet(sys.argv[1], sys.argv[3].split(","), sys.argv[2], int(sys.argv[4]) if len(sys.argv)>4 else 4, int(sys.argv[5]) if len(sys.argv)>5 else 275)
