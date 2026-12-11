"""La 25e heure, version style Banque (c4) : liste de plans + découpage, sans bpy."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v4b/timing.json"
# (name, narration segment, weight, source)  source = plan v4 réutilisé (wN) ou insert propre à c4
SHOTS = [
 ("c0",0,1.45,"a0"),("c1",0,1.0,"spin_minuit"),("c2",0,.9,"w0"),("c3",0,1.0,"w1"),
 ("c4",1,1.0,"drops"),("c5",1,1.0,"w2"),("c6",1,.9,"w3"),("c7",1,1.0,"w4"),("c8",1,.8,"w5"),
 ("c9",2,1.0,"w6"),("c10",2,1.0,"w7"),("c11",2,.8,"spin_pile"),("c12",2,1.0,"w8"),
 ("c13",3,1.0,"w9"),("c14",3,1.0,"w10"),("c15",3,.7,"nina_grin"),("c16",3,1.1,"w11"),
 ("c17",4,1.0,"w12"),("c18",4,1.0,"w13"),("c19",4,1.0,"w14"),("c20",4,.7,"nina_smile"),
 ("c21",5,1.0,"w15"),("c22",5,.8,"steps"),("c23",5,1.0,"w16"),
 ("c24",6,1.0,"w17"),("c25",6,1.0,"w18"),("c26",6,.8,"case"),
 ("c27",7,1.0,"w20"),("c28",7,1.1,"w21"),("c29",7,.9,"w22"),
 ("c30",8,1.0,"w24"),("c31",8,1.1,"w25"),("c32",8,.9,"w26"),
 ("c33",9,.8,"w27"),("c34",9,.8,"w28"),("c35",9,1.0,"w29"),
 ("c36",10,1.0,"w30"),("c37",10,1.0,"w31"),
 ("c38",11,1.0,"w32"),("c39",11,1.0,"w33"),
 ("c40",12,.9,"w34"),("c41",12,1.0,"w35"),("c42",12,1.1,"w19"),
 ("c43",13,1.0,"w36"),("c44",13,1.0,"w37"),
 ("c45",14,1.0,"w38"),("c46",14,1.0,"w39"),("c47",14,.9,"w23"),
 ("c48",15,.8,"spin_une"),("c49",15,1.0,"w40"),("c50",15,.8,"w41"),("c51",15,1.1,"w42"),
 ("c52",16,1.0,"w43"),("c53",16,1.4,"w44"),
]
SRC = {n: s for n, _, _, s in SHOTS}
TAIL = 1.2
def timing(): return json.load(open(TIM))
def make_cuts():
    tm = timing(); cuts = []
    for seg, (s, e) in enumerate(tm):
        sh = [x for x in SHOTS if x[1] == seg]; W = sum(x[2] for x in sh); t = s
        for x in sh:
            cuts.append(round((0.0 if not cuts else t) * FPS)); t += (e - s) * x[2] / W
    cuts.append(round((tm[-1][1] + TAIL) * FPS)); return cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]
if __name__ == "__main__":
    import statistics as st
    d = [nf_of(n) for n, *_ in SHOTS]; print(len(d), "shots", CUTS[-1], "frames", round(CUTS[-1]/FPS,1), "s; mean", round(st.mean(d)/FPS,2), "min", min(d), "max", max(d), "c0", nf_of("c0"))
