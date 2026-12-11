"""La 25e heure, version style Banque (c4) : liste de plans + découpage, sans bpy."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v4b/timing.json"
# (name, narration segment, weight, source)  source = plan v4 réutilisé (wN) ou insert propre à c4
SHOTS = [   # (nom, phrase, poids, source, mot d'ancrage : le plan commence sur ce mot ; None = début de phrase)
 ("c0",0,1,"a0",None),("c1",0,1,"spin_minuit","minuit"),("c2",0,1,"w0","existe"),("c3",0,1,"w1","vingt"),
 ("c5",1,1,"w2",None),("c6",1,1,"w3","oiseaux"),("c4",1,1,"drops","pluie"),("c7",1,1,"w4","Tout"),("c8",1,1,"w5","Presque"),
 ("c9",2,1,"w6",None),("c10",2,1,"w7","29"),("c11",2,1,"spin_pile","minuit"),("c12",2,1,"w8","depuis"),
 ("c15",3,1,"nina_grin",None),("c13",3,1,"w9","Finir"),("c14",3,1,"w10","Goûter"),("c16",3,1,"w11","promener"),
 ("c20",4,1,"nina_smile",None),("c17",4,1,"w12","fermais"),("c18",4,1,"w13","rattrapais"),("c19",4,1,"w14","Personne"),
 ("c21",5,1,"w15",None),("c22",5,1,"steps","pas"),("c23",5,1,"w16","Quelqu"),
 ("c24",6,1,"w17",None),("c25",6,1,"w18","homme"),("c26",6,1,"case","valise"),
 ("c27",7,1,"w20",None),("c29",7,1,"w22","ressortait"),("c28",7,1,"w21","gens"),
 ("c30",8,1,"w24",None),("c31",8,1,"w25","ouvert"),("c32",8,1,"w26","centaines"),
 ("c33",9,1,"w27",None),("c34",9,1,"w28","Celui@2"),("c35",9,1,"w29","Celui@3"),
 ("c36",10,1,"w30",None),("c37",10,1,"w31","versait"),
 ("c38",11,1,"w32",None),("c39",11,1,"w33","Avec"),
 ("c40",12,1,"w34",None),("c41",12,1,"w35","retourné"),("c42",12,1,"w19","Enfin"),
 ("c43",13,1,"w36",None),("c44",13,1,"w37","Et"),
 ("c45",14,1,"w38",None),("c46",14,1,"w39","moi"),("c47",14,1,"w23","Maintenant"),
 ("c48",15,1,"spin_une",None),("c49",15,1,"w40","ville"),("c50",15,1,"w41","disparu"),("c51",15,1,"w42","Ma"),
 ("c52",16,1,"w43",None),("c53",16,1,"w44","Et"),
]
SRC = {x[0]: x[3] for x in SHOTS}
TAIL = 1.2
def timing(): return json.load(open(TIM))
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v4b/words.json"
LEAD = 0.08    # l'image arrive juste avant le mot
def _norm(w): return "".join(ch for ch in w.lower() if ch.isalnum())
def _anchor_time(words, a):
    a, nth = (a.split("@") + ["1"])[:2]; nth = int(nth); k = 0
    for w, t0, _ in words:
        if _norm(w).startswith(_norm(a)):
            k += 1
            if k == nth: return t0
    raise KeyError(a)
def make_cuts():
    tm = timing(); W = json.load(open(WORDS)); cuts = []
    for seg, (s, e) in enumerate(tm):
        for x in [x for x in SHOTS if x[1] == seg]:
            if not cuts: cuts.append(0); continue
            t = s if (x[4] is None) else s + _anchor_time(W[seg], x[4]) - LEAD
            cuts.append(max(round(t * FPS), cuts[-1] + 15))
    cuts.append(round((tm[-1][1] + TAIL) * FPS)); return cuts
CUTS = make_cuts(); IDX = {x[0]: i for i, x in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]
if __name__ == "__main__":
    import statistics as st
    d = [nf_of(n) for n, *_ in SHOTS]; print(len(d), "shots", CUTS[-1], "frames", round(CUTS[-1]/FPS,1), "s; mean", round(st.mean(d)/FPS,2), "min", min(d), "max", max(d), "c0", nf_of("c0"))
