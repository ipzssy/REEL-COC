import wave, json, sys, re, subprocess, os
P=sys.argv[1]
T=[l for l in open(P+"/captions.txt").read().strip().split("\n") if l.strip()]
GAP=0.18; SR=44100; t=0.15; shots=[]; frames=b'\0\0'*int(SR*0.15)
for i,txt in enumerate(T):
    src=f"{P}/voice/raw{i}.wav"; dst=f"{P}/voice/v{i}.wav"
    subprocess.run(["ffmpeg","-y","-loglevel","error","-i",src,"-af","silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse,atempo=1.08","-ar",str(SR),"-ac","1","-sample_fmt","s16",dst],check=True)
    w=wave.open(dst); n=w.getnframes(); d=n/SR; frames+=w.readframes(n); w.close()
    tail = GAP if i<len(T)-1 else 1.6
    frames+=b'\0\0'*int(SR*tail)
    words=[x for x in re.split(r"\s+",txt.replace(" :",":").replace(" ?","?").replace(" !","!").replace("…","… ")) if x]
    wts=[len(re.sub(r"[^\wÀ-ÿ]","",x))+1.5 + (2.5 if re.search(r"[.,:?!…]$",x) else 0) for x in words]; tot=sum(wts); c=t; W=[]
    for x,k in zip(words,wts):
        dd=d*0.97*k/tot; W.append({"w":re.sub(r"[.,:…?!]","",x).lower(),"t":round(c,3)}); c+=dd
    shots.append({"i":i,"start":round(t if i else 0,3),"vs":round(t,3),"vd":round(d,3),"text":txt,"words":W})
    t+=d+tail
for i,s in enumerate(shots): s["end"]=round(shots[i+1]["vs"]-0.03 if i+1<len(shots) else t,3)
o=wave.open(f"{P}/voice.wav","wb"); o.setnchannels(1); o.setsampwidth(2); o.setframerate(SR); o.writeframes(frames); o.close()
json.dump({"fps":30,"dur":round(t,3),"shots":shots},open(P+"/spec.json","w"),ensure_ascii=False,indent=1)
print("total",round(t,2),"words",sum(len(s["words"]) for s in shots))
