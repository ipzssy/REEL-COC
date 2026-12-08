import wave, json, sys, re
P=sys.argv[1]
T=["Dans ma rue, tout le monde avait peur de monsieur Albert.",
"Chaque fois qu'un ballon tombait dans son jardin, il ne le rendait jamais.",
"Dans le quartier, on l'appelait le voleur de ballons.",
"Un jour, mon ballon préféré est passé par-dessus sa barrière.",
"Mes amis m'ont dit : laisse tomber, tu ne le reverras jamais.",
"Mais ce ballon, c'était le dernier cadeau de mon grand-père.",
"Alors le soir, j'ai escaladé la barrière.",
"La porte de son garage était entrouverte.",
"Et à l'intérieur, il y avait des dizaines de ballons.",
"Tous réparés, regonflés, avec un prénom écrit dessus.",
"Derrière moi, une voix a dit : je t'attendais.",
"J'étais sûr que j'allais me faire disputer.",
"Mais il m'a tendu mon ballon, tout propre.",
"Il m'a raconté qu'avant, son fils jouait dans cette rue.",
"Un jour, il a couru après son ballon, sur la route.",
"Depuis, il garde chaque ballon, pour qu'aucun enfant ne traverse.",
"Le lendemain, j'ai raconté ça à toute la rue.",
"Maintenant, on joue tous dans son jardin.",
"Et monsieur Albert, c'est lui l'arbitre."]
GAP=0.32; t=0.15; shots=[]; frames=b''; SR=44100
frames+=b'\0\0'*int(SR*0.15)
for i,txt in enumerate(T):
    w=wave.open(f"{P}/voice/v{i}.wav"); n=w.getnframes(); d=n/SR; frames+=w.readframes(n); w.close()
    tail = GAP if i<len(T)-1 else 2.0
    frames+=b'\0\0'*int(SR*tail)
    words=[x for x in re.split(r"\s+",txt.replace(" :",":")) if x]
    wts=[len(re.sub(r"[^\wÀ-ÿ]","",x))+1.5 for x in words]; tot=sum(wts); c=t; W=[]
    for x,k in zip(words,wts):
        dd=d*0.97*k/tot; W.append({"w":re.sub(r"[.,:]","",x).lower(),"t":round(c,3)}); c+=dd
    shots.append({"i":i,"start":round(t if i else 0,3),"vs":round(t,3),"vd":round(d,3),"text":txt,"words":W})
    t+=d+tail
for i,s in enumerate(shots): s["end"]=round(shots[i+1]["start"] if i+1<len(shots) else t,3)
# shot boundaries: cut slightly before each voice line
for i in range(1,len(shots)): shots[i]["start"]=round(shots[i]["vs"]-0.12,3); shots[i-1]["end"]=shots[i]["start"]
o=wave.open(f"{P}/voice.wav","wb"); o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes(frames); o.close()
json.dump({"fps":30,"dur":round(t,3),"shots":shots},open(sys.argv[2],"w"),ensure_ascii=False,indent=1)
print("total",round(t,2))
