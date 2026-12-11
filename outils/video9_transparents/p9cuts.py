"""Les transparents, style Banque du Temps (p9) : chaque plan démarre sur son mot (v9/words.json)."""
import json
FPS = 30
TIM = "/tmp/claude-0/s/047975074569/scratchpad/v9/timing.json"
WORDS = "/tmp/claude-0/s/047975074569/scratchpad/v9/words.json"
# (nom, segment, poids, source, mot d'ancrage)
SHOTS = [
 ("p0",0,1,"a0",None),("p1",0,1,"street_ghost","personne"),("p1b",0,1,"ghost_close","transparent"),("p2",0,1,"hands_fade","mains"),("p3",0,1,"face_fade","visage"),
 ("p4",1,1,"phones",None),("p5",1,1,"hello","bonjour"),("p6",1,1,"sun_fingers","jour"),
 ("p7",2,1,"lina_face",None),("p8",2,1,"lina_10","dix"),("p9",2,1,"bedroom_wake","matin"),("p10",2,1,"lina_hand_sun","soleil"),
 ("p11",3,1,"lina_run",None),("p12",3,1,"mom_phone","Maman"),("p13",3,1,"mom_ignore","Elle"),
 ("p14",4,1,"school_ext",None),("p15",4,1,"teacher_list","appel"),("p16",4,1,"roll_sheet","sauté"),("p17",4,1,"lina_sad","nom"),
 ("p18",5,1,"clock_noon",None),("p19",5,1,"legs_gone","jambes"),("p20",5,1,"shoes_walk","chaussures"),
 ("p21",6,1,"lina_street",None),("p22",6,1,"lina_ask","importe"),("p23",6,1,"lina_alone","pensait"),
 ("p24",7,1,"baker",None),("p25",7,1,"coins","monnaie"),("p26",7,1,"lady_behind","dame"),
 ("p27",8,1,"building",None),("p28",8,1,"rose_window","troisième"),("p29",8,1,"rose_name","Rose"),("p30",8,1,"rose_ghost","invisible"),("p31",8,1,"hat_float","chapeau"),
 ("p32",9,1,"rose_door",None),("p33",9,1,"rose_alone","années"),
 ("p34",10,1,"stairs",None),("p35",10,1,"rose_room","table"),("p36",10,1,"photos","photos"),("p37",10,1,"lina_shock","Toutes"),
 ("p38",11,1,"photos",None),("p38b",11,1,"photo_balcony","balcon"),("p39",11,1,"photo_bike","vélo"),("p40",11,1,"photo_wave","coucou"),("p41",11,1,"lina_think","savoir"),
 ("p42",12,1,"window_view",None),("p43",12,1,"tag5","cinq"),("p44",12,1,"rose_watching","pensait"),
 ("p45",13,1,"lina_realize",None),("p46",13,1,"rose_smile","seule"),("p47",13,1,"lina_hand_half","visible"),("p48",13,1,"lina_ashamed","prénom"),
 ("p49",14,1,"hands_hold","main"),("p50",14,1,"lina_eyes","pensé"),("p51",14,1,"glow","fort"),
 ("p52",15,1,"fingers_back",None),("p53",15,1,"rose_smile_back","sourire"),("p54",15,1,"legs_back","jambes"),
 ("p55",16,1,"stairs_happy",None),("p55b",16,1,"rose_smile_back","Madame"),("p56",16,1,"tea","jours"),
 ("p57",17,1,"stairs",None),("p57b",17,1,"table_new","table"),("p58",17,1,"new_photo","photo"),("p59",17,1,"photo_bedroom","matin"),("p60",17,1,"lina_terror","chambre"),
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
