"""La poignée rouge, style Banque du Temps (q10) : chaque plan démarre sur son mot (v10/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v10/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v10/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("q0",0,1,"a0",None),("q1",0,1,"street_doors","portes"),("q2",0,1,"truth_open","vérité"),("q3",0,1,"liar_pull","mensonge"),("q4",0,1,"handle_turns_red","rouge"),
 ("q5",1,1,"street_honest",None),("q5b",1,1,"gold_row","Jamais"),("q6",1,1,"kid_spill","bêtise"),
 ("q7",2,1,"tom_face",None),("q8",2,1,"tom_wave","onze"),("q9",2,1,"night_lie","soir"),("q10",2,1,"notebook_blank","devoirs"),
 ("q11",3,1,"bedroom_wake",None),("q12",3,1,"door_red","poignée"),("q13",3,1,"handle_hot","brûlante"),
 ("q14",4,1,"tom_pull",None),("q15",4,1,"tom_push","poussé"),("q16",4,1,"tom_knock","frappé"),("q17",4,1,"door_still","porte"),("q18",4,1,"tom_angry","millimètre"),
 ("q19",5,1,"window_climb",None),("q20",5,1,"school_walk","école"),("q21",5,1,"class_door","classe"),("q22",5,1,"tom_front_class","devant"),
 ("q23",6,1,"kids_glass",None),("q24",6,1,"kids_close","vitre"),("q25",6,1,"kids_whisper","savaient"),
 ("q26",7,1,"house_night",None),("q27",7,1,"house_handle","rouge"),("q28",7,1,"tom_mat","dormi"),("q28b",7,1,"mat_close","paillasson"),
 ("q29",8,1,"tom_sit_mat",None),("q30",8,1,"tom_realize","avouer"),("q31",8,1,"lies_list","mensonges"),
 ("q32",9,1,"tom_shout",None),("q33",9,1,"notebook_blank","devoirs"),("q34",9,1,"handle_less","poignée"),
 ("q35",10,1,"tom_shout2",None),("q36",10,1,"vase_broken","vase"),("q37",10,1,"mamie","mamie"),("q38",10,1,"cake_slice","gâteau"),("q39",10,1,"neighbor","voisin"),
 ("q40",11,1,"door_crack",None),("q41",11,1,"handle_orange","plus"),("q42",11,1,"crack_close","centimètre"),("q43",11,1,"crack_more","deux"),
 ("q44",12,1,"tom_last",None),("q45",12,1,"door_wide","grand"),("q46",12,1,"mom_behind","Maman"),("q47",12,1,"mom_smile","souriait"),
 ("q48",13,1,"hug",None),("q49",13,1,"mom_whisper","dit"),("q50",13,1,"tom_surprise","aussi"),("q51",13,1,"mom_wink","fois"),
 ("q52",14,1,"tom_bed",None),("q53",14,1,"gold_hall","poignées"),("q54",14,1,"gold_macro","dorées"),
 ("q55",15,1,"hall_pan",None),("q56",15,1,"parents_door","chambre"),("q57",15,1,"tom_stare","parents"),
 ("q58",16,1,"red_macro_web",None),("q59",16,1,"web_frame","années"),("q60",16,1,"parents_window","fenêtre"),("q61",16,1,"ladder","soirs"),
 ("q62",17,1,"kitchen_morning",None),("q63",17,1,"dad_smile","papa"),("q64",17,1,"dad_says","bien"),("q65",17,1,"kitchen_handle","cuisine"),("q66",17,1,"tom_terror","rouge"),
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
