"""Le miroir en avance, style Banque du Temps (n8) : chaque plan démarre sur son mot (v8/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v8/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v8/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("n0",0,1,"a0",None),("n1",0,1,"mirror_wide","ont"),("n2",0,1,"tag10","dix"),("n3",0,1,"refl_ahead","Ton"),
 ("n4",1,1,"street_people",None),("n5",1,1,"trip_refl","trébucher"),("n6",1,1,"step_macro","attention"),
 ("n7",2,1,"noe_face",None),("n8",2,1,"noe_11","J"),("n9",2,1,"mirror_wide","miroir"),("n10",2,1,"tally","sauvé"),
 ("n11",3,1,"brushing",None),("n12",3,1,"refl_stop","Et"),("n13",3,1,"refl_stare","regardé"),
 ("n14",4,1,"refl_blow",None),("n15",4,1,"refl_write","doigt"),("n16",4,1,"fog_text","Ne"),
 ("n17",5,1,"noe_shock",None),("n18",5,1,"noe_hand","doigt"),("n19",5,1,"fog_mirror","envers"),
 ("n20",6,1,"mom_call",None),("n21",6,1,"hall_mirror","Dans"),("n22",6,1,"hall_empty","reflet"),
 ("n23",7,1,"noe_walk",None),("n24",7,1,"bakery_window","vitrine"),("n25",7,1,"puddle","flaques"),("n26",7,1,"glasses","lunettes"),
 ("n27",8,1,"glazier_shop",None),("n28",8,1,"pane_drop","lâché"),("n29",8,1,"anselme_face","chuchoté"),
 ("n30",9,1,"shards",None),("n31",9,1,"noe_worried","prévient"),("n32",9,1,"road_school","part"),
 ("n33",10,1,"noe_run",None),("n34",10,1,"bus_front","Dans"),("n35",10,1,"bus_window","reflets"),("n36",10,1,"yard_empty","Mais"),
 ("n37",11,1,"refl_seated",None),("n38",11,1,"belt_macro","ceinture"),("n39",11,1,"kid_cry","pleuraient"),("n40",11,1,"refl_front","mien"),
 ("n41",12,1,"driver_back",None),("n42",12,1,"rearview_empty","pas"),("n43",12,1,"kids_bored","Personne"),
 ("n44",13,1,"noe_shout",None),("n45",13,1,"kids_laugh","Personne"),("n46",13,1,"grab_mirror","attrapé"),("n47",13,1,"turn_mirror","tourné"),
 ("n48",14,1,"kids_see",None),("n48b",14,1,"turn_mirror","montrait"),("n49",14,1,"crash_vision","car"),("n50",14,1,"crash_close","pluie"),
 ("n51",15,1,"kids_out",None),("n52",15,1,"bus_leave","chauffeur"),("n53",15,1,"kids_hear","Dix"),
 ("n54",16,1,"night_bath",None),("n54b",16,1,"refl_back","reflet"),("n55",16,1,"refl_wet","Trempé"),("n56",16,1,"refl_wink","clin"),
 ("n57",17,1,"refl_aside",None),("n58",17,1,"unknown_write","derrière"),("n59",17,1,"noe_last","écrire"),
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
