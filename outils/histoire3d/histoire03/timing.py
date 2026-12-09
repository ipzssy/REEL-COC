import wave, json, sys, re
P=sys.argv[1]
T=['Dans ma rue, il y a un boulanger qui ne vend jamais son dernier croissant.', 'Même quand un client le supplie. Même quand il en propose le double.', "Tout le quartier disait qu'il était radin.", "Moi, j'avais 10 ans, et j'ai voulu savoir pourquoi.", 'Un soir, je me suis caché derrière une poubelle, en face de la boutique.', 'À 22 heures, il est sorti, avec le croissant dans un petit sac.', "Il a traversé la rue jusqu'au banc, sous le lampadaire.", 'Il a posé le sac, et il est reparti sans se retourner.', '5 minutes plus tard, un vieil homme est arrivé. Manteau troué, barbe grise.', 'Il a pris le sac, et il a mangé en regardant la vitrine.', "Le lendemain, j'ai tout avoué au boulanger.", "Il a souri, et il m'a dit : cet homme, c'était mon patron.", "Quand j'avais 15 ans et que je dormais dehors, il m'a ouvert sa porte.", "Il m'a tout appris. Puis il a tout perdu.", "Il est trop fier pour entrer. Alors chaque soir, je lui rends un peu de ce qu'il m'a donné.", "J'ai gardé le secret pendant des années.", 'Puis un hiver, le banc est resté vide. 3 soirs de suite.', "Le boulanger a fermé la boutique, et il l'a cherché dans toute la ville.", "Il l'a retrouvé à l'hôpital, tout seul.", 'Un mois plus tard, sur la vitrine, il y avait un nouveau nom.', "Boulangerie Lucien et Fils. Lucien, c'était le vieil homme.", 'Maintenant, il est derrière le comptoir, en train de rendre la monnaie.', 'Et le soir, sur le banc, il y a toujours un croissant.', 'Pour le prochain qui en aura besoin.']
GAP=0.4; t=0.15; shots=[]; frames=b''; SR=44100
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
