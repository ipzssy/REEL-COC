# Dragons v4 (phase 3, grande livraison, 2026-12-16) : surcouche de dragon_especes.py, qui reste intact (v3 conservée).
# Mêmes squelettes, mêmes os, même texture-palette : les animations et l'intégration Roblox restent compatibles.
# Ajouts :
#   - yeux : pupille fendue sombre + reflet clair (regard lisible à distance) ;
#   - cornes cerclées (anneaux de croissance) ;
#   - rangées d'écailles en relief sur les flancs (sauf Cristallin, déjà à facettes de cristal) ;
#   - raretés hautes : runes lumineuses le long du dos (Légendaire et plus), plus denses à partir de Mythique,
#     pointes de cornes lumineuses à partir de Divin.
# Usage identique : blender -b -P dragon_especes_v4.py -- <dossier> <Espece ...|Famille ...|tous>  (PACK=n, RENDU=0...)
import sys, os, math
sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import dragon_especes as D
from mathutils import Vector as V

RANGS = ["Commun", "PeuCommun", "Rare", "Epique", "Legendaire", "Mythique", "Divin", "Cosmique", "Celeste",
         "Transcendant", "Secret", "Primordial"]
CORPS, VENTRE, PLAQUE, ACC, ACC2, CORNE, MEMB, DENT, GUEULE, SOMBRE = range(10)

_corne_v3 = D.Mailleur.corne


def corne_cerclee(self, pts, r, mat, tag, n=5):
    _corne_v3(self, pts, r, mat, tag, n)
    if not getattr(self, "cercler", False):
        return
    pts = [V(p) for p in pts]
    long = [0.0]
    for a, b in zip(pts, pts[1:]):
        long.append(long[-1] + (b - a).length)
    tot = long[-1]
    if tot < 1e-3:
        return
    for t in (0.18, 0.36, 0.54):
        x = t * tot
        i = max(k for k in range(len(long) - 1) if long[k] <= x)
        a, b = pts[i], pts[i + 1]
        q = (x - long[i]) / max(1e-6, long[i + 1] - long[i])
        rt = r * (1 - 0.92 * t)
        self.anneau(a.lerp(b, q), b - a, rt * 0.95, rt * 0.3, SOMBRE, tag, 8)


D.Mailleur.corne = corne_cerclee


class DragonV4(D.Dragon):
    def __init__(self, sid):
        self.rang = RANGS.index(D.CATALOGUE[sid]["rarity"])
        super().__init__(sid)
        self.ecailles()
        self.runes()

    def cornes(self, h, s, f, u, sd, tag):
        self.c.cercler = True
        super().cornes(h, s, f, u, sd, tag)
        self.c.cercler = False
        if self.rang >= RANGS.index("Divin") and self.e["cornes"] not in ("aucune", "oreilles", "antennes"):
            # pointes lumineuses : deux braises au sommet du crâne, entre les cornes
            for sg in (-1, 1):
                self.n.cone(h(-0.15, sg * 0.32, 0.62), h(-0.45, sg * 0.42, 1.05), 0.07 * s, 0, tag, 4)

    def tete_de(self, O, f, up, s, tag, tagm):
        super().tete_de(O, f, up, s, tag, tagm)
        h, e = self.h, self.e
        f = V(f).normalized()
        sd_ = f.cross(up).normalized()
        sd_ = sd_ if sd_.x >= 0 or abs(sd_.x) < 0.5 else -sd_
        u = sd_.cross(f).normalized()
        u = u if u.z > 0 else -u
        arr = 0.68 if e["museau"] != "large" else 0.74
        g = 1.35 if self.fam == "Draconet" or e["museau"] == "court" else 1.0
        for sg in (-1, 1):
            o = h(0.42, sg * arr * 0.86, 0.26)
            o2 = o + (sd_ * sg * 0.1 + f * 0.05) * s
            dehors = sd_ * sg * 0.045 * s
            # pupille fendue (verticale), posée sur l'amande lumineuse
            self.c.lame(o2 - u * 0.11 * s * g + dehors, o2 + u * 0.11 * s * g + dehors, 0.03 * s * g, 0.05 * s, SOMBRE, tag, f, 0.5)
            # reflet : petite perle claire en haut de l'œil
            self.c.boule(o2 + dehors * 1.3 + u * 0.06 * s * g + f * 0.07 * s * g, 0.035 * s * g, DENT, tag, 5, 3)

    def ecailles(self):
        """Rangées d'écailles en tuiles : losanges plats couchés vers la queue, alignés et décalés d'une rangée à l'autre."""
        if self.fam == "Cristallin" or not getattr(self, "cadres", None):
            return
        cad = self.cadres
        pas = 1 if len(cad) < 14 else 2
        for i in range(2, len(cad) - 2, pas):
            p, tg, u, s, (rx, rz) = cad[i]
            if min(rx, rz) < 0.25:
                continue
            dec = 14 if (i // pas) % 2 else 0
            for sg in (-1, 1):
                for a0 in (66, 94):
                    a = math.radians(a0 + dec)
                    nrm = (s * sg * math.sin(a) + u * math.cos(a)).normalized()
                    c = p + s * sg * math.sin(a) * rx * 1.02 + u * math.cos(a) * rz * 1.02
                    l = min(rx, rz) * 0.62
                    vers = (-tg * 0.92 + nrm * 0.18).normalized()
                    self.c.lame(c, c + vers * l, l * 0.42, 0.035, PLAQUE, 0, nrm.cross(tg), 0.35)

    def runes(self):
        if self.rang < RANGS.index("Legendaire") or not getattr(self, "cadres", None):
            return
        cad = self.cadres
        pas = 3 if self.rang < RANGS.index("Mythique") else 2
        for i in range(3, len(cad) - 2, pas):
            p, tg, u, s, (rx, rz) = cad[i]
            for sg in (-1, 1):
                nrm = (u * 0.75 + s * sg * 0.65).normalized()
                c = p + u * rz * 0.72 + s * sg * rx * 0.62
                self.n.plaque(c, nrm, (0.26, 0.09), 0, 0, tg + s * sg * 0.4, 0.03, 0.6)


D.Dragon = DragonV4

if __name__ == "__main__":
    D.main()
