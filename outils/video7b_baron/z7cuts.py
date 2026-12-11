"""Baron Pistache, style Banque du Temps (z7) : chaque plan démarre sur son mot (v7/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v7/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v7/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("z0",0,1,"a0",None),("z1",0,1,"r0","une"),("z2",0,1,"r1","dettes"),("z3",0,1,"r2","jouer"),("z4",0,1,"r3","enfants"),("z5",0,1,"r4","gagnant"),
 ("z6",1,1,"r61",None),("z6b",1,1,"r5","Baron"),("z7",1,1,"r7","Le@2"),
 ("z8",2,1,"r8",None),("z9",2,1,"r11","Moi"),("z10",2,1,"r12","livreur"),("z11",2,1,"r13","quarante"),
 ("z12",3,1,"r15",None),("z13",3,1,"r16","arrêtée"),("z14",3,1,"r17","Dedans"),("z15",3,1,"r18","carte"),("z16",3,1,"r20","On"),
 ("z17",4,1,"r21",None),("z18",4,1,"r23","Moi"),("z19",4,1,"r24","Premier"),
 ("z20",5,1,"r25",None),("z21",5,1,"r26","La"),("z22",5,1,"r27","plonge"),("z23",5,1,"r28","Mamie"),("z24",5,1,"r29","pique"),
 ("z25",6,1,"r30",None),("z26",6,1,"r32","Baron"),("z27",6,1,"r34","comptait"),
 ("z28",7,1,"r35",None),("z29",7,1,"r37","poutre"),("z29b",7,1,"r35","piscine"),("z30",7,1,"r38","Mamie"),("z31",7,1,"r39","épingle"),
 ("z32",8,1,"r41",None),("z33",8,1,"r43","Et"),("z34",8,1,"r44","Dernier"),("z35",8,1,"r45","manoir"),
 ("z36",9,1,"r46",None),("z36b",9,1,"r58","perds"),("z37",9,1,"r49","caché"),("z38",9,1,"r50","derrière"),("z39",9,1,"r53","bureau"),
 ("z40",10,1,"r54",None),("z41",10,1,"r55","haut"),
 ("z42",11,1,"r1",None),("z42b",11,1,"r58","Baron"),("z43",11,1,"r59","ruiné"),("z44",11,1,"r61","chaque"),("z44b",11,1,"r1","rembourser"),("z45",11,1,"r62","Minuit"),
 ("z46",12,1,"r63",None),("z47",12,1,"r64","ouvert"),("z48",12,1,"r65","Trouvé"),("z49",12,1,"r67","Sauf"),("z50",12,1,"r69","Toi"),
 ("z51",13,1,"r71",None),("z52",13,1,"r72","micro"),("z53",13,1,"r74","cent"),("z54",13,1,"r76","entendu"),
 ("z55",14,1,"r58",None),("z55b",14,1,"r44","manoir"),("z55c",14,1,"r78","limousine"),("z56",14,1,"r80","dettes"),("z57",14,1,"r82","miennes"),
 ("z58",15,1,"r84",None),("z59",15,1,"r85","Sur"),
 ("z60",16,1,"r86",None),("z61",16,1,"r87","robe"),("z62",16,1,"r88","Elle"),
 ("z63",17,1,"r90",None),("z64",17,1,"r92","Et"),("z64b",17,1,"r88","côté"),("z64c",17,1,"r92","pile"),("z65",17,1,"r94","Joue"),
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
