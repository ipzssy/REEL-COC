"""Bus des compliments, version style Banque (b3) : liste de plans + découpage, sans bpy."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v3b/timing.json"
# (name, narration segment, weight)
SHOTS = [
 ("b0",0,1.15),("b1",0,1.0),
 ("b3",1,1.0),("b4",1,1.0),("b6",1,.9),("b8",1,1.0),("b9",1,1.0),   # debut moins hache (~1.1 s/plan, comme Banque)
 ("b10",2,1.0),("b11",2,.9),("b12",2,.8),("b13",2,1.0),("b14",2,.9),("b15",2,.7),
 ("b16",3,1.2),("b17",3,1.0),
 ("b18",4,1.0),("b19",4,.8),("b20",4,1.0),("b21",4,.8),("b22",4,.6),("b23",4,.9),
 ("b24",5,1.2),("b25",5,1.0),("b26",5,.8),
 ("b27",6,1.0),("b28",6,.8),("b29",6,.8),
 ("b30",7,1.0),("b31",7,.8),("b32",7,.6),("b33",7,.6),("b34",7,1.0),("b35",7,.7),
 ("b36",8,1.0),("b37",8,.9),("b38",8,1.0),
 ("b39",9,1.0),("b40",9,.8),("b41",9,.9),
 ("b42",10,.8),("b43",10,.8),("b44",10,.8),("b45",10,1.0),("b46",10,.9),
 ("b47",11,1.1),("b48",11,1.0),("b49",11,1.0),
 ("b50",12,1.0),("b51",12,.9),("b52",12,.8),("b53",12,1.0),
 ("b54",13,.8),("b55",13,1.0),("b56",13,1.0),
 ("b57",14,1.2),("b58",14,.8),("b59",14,1.1),
 ("b60",15,1.0),("b61",15,.8),("b62",15,1.0),
 ("b63",16,.7),("b64",16,1.0),("b65",16,1.3),
]
TAIL = 1.2
def timing(): return json.load(open(TIM))
def make_cuts():
    tm = timing(); cuts = []
    for seg, (s, e) in enumerate(tm):
        sh = [x for x in SHOTS if x[1] == seg]; W = sum(w for _, _, w in sh); t = s
        for _, _, w in sh:
            cuts.append(round((0.0 if not cuts else t) * FPS)); t += (e - s) * w / W
    cuts.append(round((tm[-1][1] + TAIL) * FPS)); return cuts
CUTS = make_cuts(); IDX = {n: i for i, (n, _, _) in enumerate(SHOTS)}
def nf_of(name): i = IDX[name]; return CUTS[i + 1] - CUTS[i]
if __name__ == "__main__":
    import statistics as st
    d = [nf_of(n) for n, _, _ in SHOTS]; print(len(d), "shots", CUTS[-1], "frames", round(CUTS[-1]/FPS,1), "s; mean", round(st.mean(d)/FPS,2), "min", min(d), "max", max(d))
