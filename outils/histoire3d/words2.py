import json, re
CUT=(29.72,32.66)
isl=[tuple(map(float,x.split('-'))) for x in "0.0-0.62 0.73-1.43 1.6-2.8 2.98-4.63 4.74-5.85 5.96-6.79 6.95-7.32 7.59-8.09 8.29-9.14 9.24-12.73 12.85-13.5 13.92-15.22 15.33-16.27 16.44-18.07 18.19-18.41 18.58-23.83 23.94-24.31 24.48-27.96 28.12-28.49 28.66-29.67 32.7-33.28 33.56-35.47 35.72-36.17 36.31-38.1 38.36-39.01 39.11-39.8 39.99-41.68 41.87-43.01 43.16-43.55 43.85-44.31 44.49-45.32 45.44-46.7 46.98-51.51 51.71-53.93 54.38-54.9 55.12-57.0 57.13-58.11 58.42-60.83 61.13-62.43 62.56-63.46 63.65-65.0 65.11-66.84 66.95-71.61 71.88-72.65 72.82-73.99 74.11-74.55 74.69-75.23 75.35-75.84 75.96-77.27 77.45-79.0 79.27-82.31 82.77-84.36 84.9-85.6 85.74-87.08 87.21-87.89 88.0-89.29 89.51-90.23 90.4-90.77".split()]
C=[(0.0,2.8,"Dans cette ville, on ne paie pas en euros. On paie en minutes de vie."),
(2.98,4.63,"Chacun a un compteur lumineux sur le bras."),
(4.74,5.85,"Un café, 4 minutes."),
(5.96,9.14,"Un ticket de bus, 1 heure. Un loyer, 1 mois entier."),
(9.24,12.73,"Et quand ton compteur tombe à zéro, tu t'éteins, comme une ampoule."),
(12.85,13.5,"Les riches, eux, ont des siècles."),
(13.92,18.07,"Monsieur Valkour, le banquier, a 1000 ans sur le bras. Il paie ses croissants avec des semaines."),
(18.19,24.31,"Moi, c'est Inès. Il me reste 19 heures. Ma mère tient la boulangerie. Elle offre toujours une minute aux clients qui n'en ont plus. Hier,"),
(24.48,29.67,"un vieux monsieur est entré avec 3 secondes sur le bras. Ma mère lui a donné un croissant. Moi, je lui ai donné une heure."),
(32.7,36.17,"Il a pris ma main et mon compteur s'est emballé. 90 ans. Il m'a dit :"),
(36.31,41.68,"La banque ment. Le temps ne s'use pas. Il se vole. Le lendemain matin, la police du temps était devant notre porte."),
(41.87,46.7,"90 ans volés, ils ont dit. On les reprend avec les intérêts. Ils ont vidé le bras de ma mère."),
(46.98,51.51,"Il lui restait 11 minutes. Alors j'ai couru jusqu'à la banque du temps. Dans le coffre, pas une"),
(51.71,57.0,"pièce d'or. Des millions de sabliers avec un nom sur chacun. Et chaque nuit, une machine prenait un grain dans chaque sablier."),
(57.13,62.43,"Une minute par personne, pour remplir un seul sablier géant : celui de Valkour. Il m'a attrapée devant la machine."),
(62.56,66.84,"Pour arrêter ça, petite, il faut plus de temps que tu n'en as. Sauf que j'avais 90 ans sur"),
(66.95,72.65,"le bras. J'ai posé mon poignet sur la machine et j'ai tiré le levier à l'envers. Le sablier géant s'est vidé"),
(72.82,77.27,"d'un coup. Et dans toute la ville, les compteurs se sont rallumés. Ma mère, 30 ans. Les voisins, des décennies. Valkour,"),
(77.45,82.31,"lui, il lui restait 4 minutes. Le prix exact d'un café. Aujourd'hui, il fait la plonge à la boulangerie."),
(82.77,87.89,"Ma mère lui offre une minute de temps en temps. Mais ce matin, j'ai revu le vieux monsieur du banc. Costume neuf."),
(88.0,90.77,"La clé de la banque autour du cou. Et sur son bras : 1000 ans.")]
def m(t): return t if t<CUT[0] else t-(CUT[1]-CUT[0])
W=[]
for s,e,txt in C:
    iv=[(max(a,s),min(b,e)) for a,b in isl if b>s and a<e]
    tot=sum(b-a for a,b in iv)
    words=[w for w in txt.split() if w not in (':',)]
    wt=[len(re.sub(r"[^\wÀ-ÿ]","",w))+1.2+(0.8 if re.search(r"[.,:]$",w) else 0) for w in words]
    T=sum(wt); acc=0
    for w,k in zip(words,wt):
        # position acc in voiced time -> real time
        x=acc/T*tot; c=0
        for a,b in iv:
            if x<=c+(b-a): t=a+(x-c); break
            c+=b-a
        W.append({"w":re.sub(r"[.,:]","",w).lower(),"t":round(m(t),3)}); acc+=k
dur=round(m(90.77)+1.6,3)
json.dump({"fps":30,"dur":dur,"cut":CUT,"words":W},open('spec.json','w'),ensure_ascii=False)
print(len(W),dur)
