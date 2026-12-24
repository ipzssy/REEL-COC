# planche.py <dossier> <sortie> <colonnes> <largeur> [pas] [debut] [fin] : planche contact
import sys,glob,os
from PIL import Image,ImageDraw,ImageFont
dos,out,c,w=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); pas=int(sys.argv[5]) if len(sys.argv)>5 else 1
L=sorted(glob.glob(dos+"/*.png")); a=int(sys.argv[6]) if len(sys.argv)>6 else 1; b=int(sys.argv[7]) if len(sys.argv)>7 else len(L)
L=L[a-1:b][::pas]; f=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf",22); T=[]
for p in L:
    im=Image.open(p).convert("RGB"); h=round(im.height*w/im.width); im=im.resize((w,h),Image.LANCZOS); d=ImageDraw.Draw(im); t=os.path.basename(p)[:-4]
    d.rectangle([0,h-26,46,h],fill=(0,0,0)); d.text((4,h-26),t,fill=(255,255,0),font=f); T.append(im)
r=(len(T)+c-1)//c; S=Image.new("RGB",(c*w,r*T[0].height))
for i,im in enumerate(T): S.paste(im,((i%c)*w,(i//c)*im.height))
S.save(out,quality=90); print(out,S.size,len(T))
