import sys, os
from PIL import Image
# usage: crop.py OUT folder/ID x0 y0 x1 y1 [more: folder/ID x0 y0 x1 y1 ...]  (fractions); tiles pasted side by side
root = r"C:/Dev/Deckbuilder-rpg/assets/art/"
out = r"C:/Dev/Deckbuilder-rpg/docs/art_review/_work/view/"
a = sys.argv[2:]; tiles=[]
for i in range(0,len(a),5):
    im = Image.open(root+a[i]+".webp").convert("RGBA"); bg=Image.new("RGBA",im.size,(60,60,60,255)); bg.alpha_composite(im); im=bg.convert("RGB")
    x0,y0,x1,y1=[float(v) for v in a[i+1:i+5]]
    c = im.crop((int(x0*im.width),int(y0*im.height),int(x1*im.width),int(y1*im.height)))
    tiles.append(c)
n=len(tiles); tw = 1100//n; res=[]
for c in tiles:
    h=round(c.height*tw/c.width); res.append(c.resize((tw,h),Image.LANCZOS))
S=Image.new("RGB",(tw*n,max(r.height for r in res)),(0,0,0))
for k,r in enumerate(res): S.paste(r,(k*tw,0))
S.save(out+sys.argv[1]+".jpg",quality=90); print(S.size)
