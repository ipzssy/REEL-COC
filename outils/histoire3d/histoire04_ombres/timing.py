import wave, json, sys, re
P=sys.argv[1]
T=open(P+"/captions.txt").read().strip().split("\n")
GAP=0.16; t=0.15; shots=[]; frames=b''; SR=44100
frames+=b'\0\0'*int(SR*0.15)
for i,txt in enumerate(T):
    w=wave.open(f"{P}/voice/v{i}.wav"); n=w.getnframes(); d=n/SR; frames+=w.readframes(n); w.close()
    tail = GAP if i<len(T)-1 else 2.2
    if i in (8,14,18): tail+=0.12
    frames+=b'\0\0'*int(SR*tail)
    words=[x for x in re.split(r"\s+",txt.replace(" :",":").replace("…","… ")) if x]
    wts=[len(re.sub(r"[^\wÀ-ÿ]","",x))+1.5 for x in words]; tot=sum(wts); c=t; W=[]
    for x,k in zip(words,wts):
        dd=d*0.97*k/tot; W.append({"w":re.sub(r"[.,:…]","",x).lower(),"t":round(c,3)}); c+=dd
    shots.append({"i":i,"start":round(t if i else 0,3),"vs":round(t,3),"vd":round(d,3),"text":txt,"words":W})
    t+=d+tail
for i,s in enumerate(shots): s["end"]=round(shots[i+1]["start"] if i+1<len(shots) else t,3)
for i in range(1,len(shots)): shots[i]["start"]=round(shots[i]["vs"]-0.12,3); shots[i-1]["end"]=shots[i]["start"]
o=wave.open(f"{P}/voice.wav","wb"); o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes(frames); o.close()
json.dump({"fps":30,"dur":round(t,3),"shots":shots},open(P+"/spec.json","w"),ensure_ascii=False,indent=1)
print("total",round(t,2))
