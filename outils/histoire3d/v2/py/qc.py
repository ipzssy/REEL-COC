# Contrôle qualité d'une vidéo produite, mêmes mesures que sur la référence (576x1024)
import cv2, numpy as np, json, sys
V=sys.argv[1]; SPEC=json.load(open(sys.argv[2]))
cap=cv2.VideoCapture(V); fps=cap.get(cv2.CAP_PROP_FPS)
L=[];S=[];cut=[0];sc=[];capy=[];prevh=None;prevg=None;i=0
while True:
    ok,f=cap.read()
    if not ok: break
    f=cv2.resize(f,(576,1024)); hsv=cv2.cvtColor(f,cv2.COLOR_BGR2HSV); g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY)
    L.append(g.mean()); S.append(hsv[...,1].mean())
    band=hsv[614:820]; ym=((band[...,0]>20)&(band[...,0]<38)&(band[...,1]>120)&(band[...,2]>200))
    if ym.sum()>150: ys,_=np.nonzero(ym); capy.append((ys.mean()+614)/1024)
    h=cv2.calcHist([hsv],[0,1],None,[30,32],[0,180,0,256])
    s=None
    if prevh is not None:
        c=cv2.compareHist(prevh,h,cv2.HISTCMP_CORREL); d=cv2.absdiff(g,prevg).mean()
        if (c<0.75 or d>28) and i-cut[-1]>4: cut.append(i)
        a=cv2.resize(prevg,(144,256)).astype(np.float32); b=cv2.resize(g,(144,256)).astype(np.float32)
        try:
            M=np.eye(2,3,dtype=np.float32); _,M=cv2.findTransformECC(a,b,M,cv2.MOTION_AFFINE,(cv2.TERM_CRITERIA_EPS|cv2.TERM_CRITERIA_COUNT,30,1e-4),None,3); s=float(np.sqrt(abs(np.linalg.det(M[:,:2]))))
        except cv2.error: pass
    sc.append(s); prevh=h; prevg=g; i+=1
N=i; dur=N/fps; cut.append(N)
lens=np.diff(cut)/fps
kinds=[]
for a,b in zip(cut[:-1],cut[1:]):
    v=[x for x in sc[a+1:b] if x]; z=np.prod(v) if v else 1
    kinds.append('in' if z>1.02 else 'out' if z<0.98 else 'fixe')
shotL=[np.mean(L[a:b]) for a,b in zip(cut[:-1],cut[1:]) if b<N-18]  # hors fondu de fin (0,5 s)
nDark=int((np.array(L[:N-18])<90).sum())
words=sum(len(s['words']) for s in SPEC['shots']); vt=sum(s['vd'] for s in SPEC['shots'])
R={"duree_s":round(dur,2),"plans":len(lens),"plan_median_s":round(float(np.median(lens)),2),"plan_moy_s":round(float(lens.mean()),2),"plan_max_s":round(float(lens.max()),2),
   "push_in_pct":round(100*kinds.count('in')/len(kinds),1),"pull_out_pct":round(100*kinds.count('out')/len(kinds),1),"fixe_pct":round(100*kinds.count('fixe')/len(kinds),1),
   "lum_moy":round(float(np.mean(L)),1),"sat_moy":round(float(np.mean(S)),1),"lum_min_plan":round(float(min(shotL)),1),"images_lum<90":nDark,
   "mots_par_s":round(words/dur,2),"sous_titre_y":round(float(np.median(capy)),3) if capy else None}
T={"plan_median_s":[1.0,1.5],"push_in_pct":[35,50],"lum_moy":[120,145],"sat_moy":[95,120],"mots_par_s":[3.4,4.2],"sous_titre_y":[.68,.72],"duree_s":[61,75]}
R["verdict"]={k:("OK" if v[0]<=R[k]<=v[1] else "ÉCART") for k,v in T.items() if R.get(k) is not None}
R["verdict"]["plan_max<=4.2"]="OK" if R["plan_max_s"]<=4.2 else "ÉCART"; R["verdict"]["lum_min_plan>=90"]="OK" if R["lum_min_plan"]>=90 else "ÉCART"
print(json.dumps(R,ensure_ascii=False,indent=1))
