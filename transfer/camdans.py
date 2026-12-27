"""bvenv/bin/python g/camdans.py <module.py> <RE des plans> [plans…] : pour 4 images par plan, lance 9 rayons depuis la caméra ; signale une caméra enfermée (faces vues de dos) ou bouchée (obstacle à moins de 1.2 m sur 5 rayons ou plus)"""
import sys,re,os
R="/tmp/claude-0/s/047975074569/scratchpad/"; M=sys.argv[1]; X=sys.argv[2]; PL=sys.argv[3:]; sys.argv=["x","y"]; s=open(R+M).read(); s=s[:s.index("# @@FIN")] if "# @@FIN" in s else s[:s.index('if __name__ ==')]; g={"__name__":"x"}; exec(compile(s,M,"exec"),g); N=[0]; g["GO"]=lambda n,**k: N.__setitem__(0,n)
import bpy
from mathutils import Vector
A=sorted(k for k,v in g.items() if re.fullmatch(X,k) and callable(v) and (not PL or k in PL)); q,m=map(int,os.environ.get("PART","0/1").split("/")); A=[a for i,a in enumerate(A) if i%m==q]
for K in A:
    try:
        g["core"].reset(); g["LOWS"].clear(); g["CUR"][0]=K; g[K](); sc=bpy.context.scene; W=[]
        ME_=[]
        for f in sorted({2,N[0]-1}|set(range(2,N[0],7))):
            sc.frame_set(f); dg=bpy.context.evaluated_depsgraph_get(); c=sc.camera; mw=c.matrix_world; o=mw.translation; fr=c.data.view_frame(scene=sc); C=sum(fr,Vector())/4; dos=pres=0; noms={}; LL=[]; NN=[]
            for u in (-.8,0,.8):
                for v in (-.8,0,.8):
                    p=C+(fr[0]-fr[3])*.5*u+(fr[0]-fr[1])*.5*v; d=(mw.to_3x3()@p).normalized(); org=o.copy(); h=False
                    for _ in range(14):
                        h,loc,no,_i,ob,_m=sc.ray_cast(dg,org,d)
                        cont=False
                        if h and ob.type=="MESH":
                            me_=ob.evaluated_get(dg).data; cont=_i<len(me_.polygons) and me_.polygons[_i].material_index>0 and any(mo.type=="SOLIDIFY" for mo in ob.modifiers)
                        if not h or not (cont or ob.hide_render or ob.name.startswith(("ci","nu","cu","sky"))): break
                        org=loc+d*.02
                    if h:
                        L=(loc-o).length; LL.append(L); NN.append(ob.name)
                        if no.dot(d)>.05 and L<30 and not ob.name.startswith(("sol","pla","cie")): dos+=1; noms[ob.name]=noms.get(ob.name,0)+1
                        elif L<1.2: pres+=1; noms[ob.name]=noms.get(ob.name,0)+1
            ME_.append((f,sorted(LL)[len(LL)//2] if len(LL)>=5 else 99.,max(set(NN),key=NN.count) if NN else "",NN.count(max(set(NN),key=NN.count)) if NN else 0))
            if dos>=4 or pres>=5: W.append((f,"dos",dos,"près",pres,sorted(noms,key=noms.get)[-3:]))
        mx=sorted(v for _,v,_,_ in ME_)[len(ME_)//2]; W+=[(f,"écran",round(v,1),"au lieu de",round(mx,1),nm) for f,v,nm,ct in ME_ if v<.45*mx and ct>=4]
        print("CAM",K,N[0],W if W else "ok",flush=True)
    except Exception as e: print("CAM",K,"ERREUR",type(e).__name__,e,flush=True)
