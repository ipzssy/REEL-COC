"""La maison qui rétrécit, style Banque du Temps (m5) : chaque plan démarre sur son mot (v5/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v5/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v5/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("m0",0,1,"a0",None),("m1",0,1,"h1","Quand"),("m2",0,1,"h2","Un@2"),("m3",0,1,"liar_face","mensonge@2"),
 ("m4",1,1,"truth_crowd",None),("m5",1,1,"h3","boulanger"),("m6",1,1,"bread_macro","d"),("m7",1,1,"h4","Les"),("m8",1,1,"vase_macro","cassé"),
 ("m9",2,1,"h5",None),("m10",2,1,"h6","Ma"),("m11",2,1,"h7","Je"),("m12",2,1,"h8","Parce"),("m13",2,1,"tiny_night","Tous"),
 ("m14",3,1,"h9",None),("m15",3,1,"h10","Que@2"),("m16",3,1,"h11","Rien"),
 ("m17",4,1,"h12",None),("m18",4,1,"h13","La@2"),("m19",4,1,"mansion_tilt","Six"),
 ("m20",5,1,"h14",None),("m21",5,1,"h15","Je"),("m22",5,1,"h16","Et"),("m23",5,1,"mm_macro","bougé"),
 ("m24",6,1,"h17",None),("m25",6,1,"h18","j"),("m26",6,1,"h19","Une"),("m27",6,1,"window_macro","Elle"),
 ("m28",7,1,"h20",None),("m29",7,1,"carton_macro","Du"),("m30",7,1,"h21","Toute"),("m31",7,1,"h22","Et"),("m32",7,1,"cabin_macro","cabane"),
 ("m33",8,1,"h23",None),("m34",8,1,"h24","Il"),
 ("m35",9,1,"h25",None),("m36",9,1,"h26","Personne"),("m37",9,1,"h27","Qui"),("m38",9,1,"h6","petite"),
 ("m39",10,1,"h28",None),("m40",10,1,"h29","Je"),("m41",10,1,"mom_worried","vérité"),
 ("m42",11,1,"h30",None),("m43",11,1,"h11","Que@2"),("m44",11,1,"h31","Que@3"),
 ("m45",12,1,"h33",None),("m46",12,1,"grow_macro","Un"),("m47",12,1,"h34","Puis"),("m48",12,1,"h35","Devant"),
 ("m49",13,1,"neighbors_out",None),("m50",13,1,"neighbor_face","Ils"),("m51",13,1,"h36","allés"),("m52",13,1,"h37","tiré"),
 ("m53",14,1,"h38",None),("m54",14,1,"h39","Derrière"),("m55",14,1,"mayor_face","dans"),("m56",14,1,"shoebox_macro","boîte"),
 ("m57",15,1,"h40",None),("m58",15,1,"h41","Contre"),
 ("m59",16,1,"h42",None),("m60",16,1,"h43","Ils"),("m61",16,1,"leo_joy","Il"),
 ("m62",17,1,"h44",None),("m63",17,1,"haircut_macro","nouvelle"),("m65",17,1,"leo_oui","J@2"),("m66",17,1,"h45","Et"),("m67",17,1,"ruler_leo","centimètre"),
]
SRC = {x[0]: x[3] for x in SHOTS}
TAIL = 1.2
LEAD = 0.08
def timing(): return json.load(open(TIM))
def _norm(w): return "".join(ch for ch in w.lower() if ch.isalnum())
def _anchor_time(words, a):
    a, nth = (a.split("@") + ["1"])[:2]; nth = int(nth); k = 0
    for w, t0, _ in words:
        if _norm(w) == _norm(a) or (len(_norm(a)) > 2 and _norm(w).startswith(_norm(a))):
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
    d = [nf_of(n) for n, *_ in SHOTS]; print(len(d), "shots", CUTS[-1], "frames", round(CUTS[-1]/FPS,1), "s; mean", round(st.mean(d)/FPS,2), "min", min(d), "max", max(d))
    for i, x in enumerate(SHOTS): print(x[0], x[3], x[4], round(CUTS[i]/FPS, 2), nf_of(x[0]))
