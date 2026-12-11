"""La lettre de mes 80 ans, style Banque du Temps (l6) : chaque plan démarre sur son mot (v5/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v6/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v6/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("l0",0,1,"a0",None),("l2",0,1,"g1","reçois"),("l3",0,1,"g2","écrite"),("l4",0,1,"chersam_macro","quatre"),
 ("l5",1,1,"g3",None),("l6",1,1,"g4","sonne"),("l7",1,1,"g5","toute"),("l7b",1,1,"g1","pour"),
 ("l8",2,1,"g6",None),("l9",2,1,"pages_fan","Trois"),("l10",2,1,"g7","Deviens"),("l11",2,1,"g8","adopte"),("l12",2,1,"house_front","surtout"),
 ("l13",3,1,"g9",None),("l14",3,1,"g10","Depuis"),("l14b",3,1,"ines_joy","exactement"),
 ("l15",4,1,"sam_face",None),("l16",4,1,"g11","Hier"),("l17",4,1,"g4","Le"),("l18",4,1,"g12","Il"),("l19",4,1,"postman_face","détourné"),
 ("l20",5,1,"g13",None),("l20b",5,1,"env_macro","À"),("l21",5,1,"g14","une"),("l22",5,1,"sam_shock","Pas"),
 ("l23",6,1,"g15",None),("l24",6,1,"g16","Mon"),("l24b",6,1,"dad_face","sans"),
 ("l25",7,1,"g17",None),("l26",7,1,"g14","une"),("l27",7,1,"g18","jamais"),
 ("l28",8,1,"g19",None),("l29",8,1,"pages_blank","posé"),("l30",8,1,"ines_face","et"),
 ("l31",9,1,"g20",None),("l32",9,1,"g21","J"),
 ("l33",10,1,"g22",None),("l34",10,1,"lemon_macro","Écrites"),("l35",10,1,"g23","Comme"),
 ("l36",11,1,"g24",None),("l37",11,1,"bus_card","Ne"),("l38",11,1,"cal14","14"),
 ("l39",12,1,"g25",None),("l40",12,1,"sam_shock","Pas"),("l41",12,1,"gp_face","Celle"),("l42",12,1,"g26","Sauf"),
 ("l43",13,1,"g27",None),("l44",13,1,"g28","J"),
 ("l45",14,1,"g29",None),("l46",14,1,"g30","et"),("l47",14,1,"g31","Sur"),("l48",14,1,"archives_sign","Archives"),
 ("l49",15,1,"g32",None),("l50",15,1,"g33","Demain"),("l51",15,1,"bus_card","En@2"),
 ("l52",16,1,"g34",None),("l53",16,1,"g35","Elle"),("l54",16,1,"g36","Puis"),("l55",16,1,"g37","arrêté"),
 ("l56",17,1,"g38",None),("l57",17,1,"old_letter","trente"),("l58",17,1,"g39","Et"),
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
