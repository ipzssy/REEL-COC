# extraire.py <film.mkv> <dossier> : lit la bande de repérage et garde la dernière image de chaque vue
import subprocess,sys,numpy as np,os,json
from PIL import Image
film,dos=sys.argv[1:3]; os.makedirs(dos,exist_ok=True)
i=json.loads(subprocess.check_output(["ffprobe","-v","error","-select_streams","v","-show_entries","stream=width,height","-of","json",film]))["streams"][0]
W,H=i["width"],i["height"]; FPS=10
p=subprocess.Popen(["ffmpeg","-v","error","-i",film,"-vf",f"fps={FPS}","-f","rawvideo","-pix_fmt","rgb24","-"],stdout=subprocess.PIPE,bufsize=W*H*3)
def rep(a):  # coin de la bande : carré rouge, vert, bleu de 12 px
    r=(a[...,0]>200)&(a[...,1]<70)&(a[...,2]<70); v=(a[...,1]>200)&(a[...,0]<90)&(a[...,2]<90); b=(a[...,2]>200)&(a[...,0]<90)&(a[...,1]<90)
    m=r[:,:-24]&v[:,12:-12]&b[:,24:]
    y,x=np.nonzero(m)
    if len(x)<40: return None
    return int(np.median(y)),int(np.median(x))
pos=None; dern={}; prec=None; k=0; suite=[]
while True:
    d=p.stdout.read(W*H*3)
    if len(d)<W*H*3: break
    a=np.frombuffer(d,np.uint8).reshape(H,W,3)
    if pos is None:
        z=a[H//2:]; q=rep(z)
        if q: pos=(q[0]+H//2,q[1]); print("bande trouvée en",pos,"à",k/FPS,"s")
    n=None
    if pos:
        y,x=pos; c=[a[y,x+12*j].astype(int) for j in range(13)]
        if c[0][0]>170 and c[0][1]<100 and c[1][1]>170 and c[1][0]<120 and c[2][2]>170: n=sum(1<<j for j in range(10) if c[3+j].sum()>380)
    if n: dern.setdefault(n,[]); dern[n]=(dern[n]+[(k,a.copy())])[-3:]
    if n!=prec: suite.append((round(k/FPS,1),n)); prec=n
    k+=1
for n,l in dern.items():
    kk,a=l[0] if len(l)<3 else l[-2]
    Image.fromarray(a).save(f"{dos}/{n:03d}.png")
json.dump({"suite":suite,"pos":pos,"taille":[W,H],"images":k},open(f"{dos}/suite.json","w"))
print(len(dern),"vues,",k,"images")
