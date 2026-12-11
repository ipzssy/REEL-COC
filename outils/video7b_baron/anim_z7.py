"""Baron Pistache, style Banque du Temps (z7). usage: runb.py anim_z7.py <z1,z2|all> [samples]
Réutilise les scènes r* de anim_r3 avec des durées calées sur les mots et des visages moins serrés."""
import sys, os, shutil, glob
sys.path.insert(0, "/tmp/claude-0/s/047975074569/scratchpad/r2bl")
import anim_r3 as W
import r3kit as RK
import anim as A
import z7cuts as CC
from anim_r3 import *
CUR = {"name": None}
PFX = os.environ.get("Z7PFX", "z7_")
FK = float(os.environ.get("Z7FK", "1.45"))       # recul des visages (style Banque : visage ~45-50 % de la largeur)
DZ = {"r8": 1.7}                               # recul caméra par scène source
def nfC(_=None): return CC.nf_of(CUR["name"])
def goC(_name=None, _ids=None): A.go(PFX + CUR["name"], nfC())
def _away(l, t, k): return tuple(t[i] + (l[i] - t[i]) * k for i in range(3))
_face = W.face
def faceC(name, ids, ch, d=4.4, **kw): _face(name, ids, ch, d=d * FK, **kw)
def shotC(name, ids, l0, t0, l1, t1, lens=32, fstop=2.8, focus=None, ease="EASE_IN_OUT"):
    k = DZ.get(CC.SRC.get(CUR["name"], ""), 1.0)
    if k != 1.0: l0 = _away(l0, t0, k); l1 = _away(l1, t1, k)
    nf = nfC(); c = cam(l0, t0, lens=lens, fstop=fstop, focus=focus or t0); W.camk(c, nf, l0, t0, l1, t1, lens, ease=ease); goC()
W.nfr3 = nfC; RK.nfr3 = nfC; W.go3 = goC; W.shot = shotC; W.face = faceC

def a0():
    if os.environ.get("TEST") or os.environ.get("NORENDER"): print("BUILT z0 (copy a0)"); return
    d = f"/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/{PFX}z0"; os.makedirs(d, exist_ok=True)
    src = sorted(glob.glob("/tmp/claude-0/s/047975074569/scratchpad/r2bl/out/anim/a0/f_*.png"))
    for j in range(nfC()): shutil.copy(src[min(j, len(src) - 1)], f"{d}/f_{j + 1:04d}.png")
    print("COPIED z0", nfC())

def build(name):
    CUR["name"] = name; s = CC.SRC[name]
    if s == "a0": a0()
    else: W.SH3[s]()
if __name__ == "__main__":
    names = [n for n, *_ in CC.SHOTS] if A.SEL == "all" else A.SEL.split(",")
    for k in names:
        core.reset(); A._CTR.clear(); build(k)
