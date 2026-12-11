"""Effets sonores de Baron Pistache style Banque (z7) : repères de sfx3 recalés sur le nouveau découpage."""
import numpy as np, json, re
import z7cuts as CC
import sfx3 as S3M
from sfx3 import LIB, SR, steps
OLD = json.load(open("/tmp/claude-0/s/047975074569/scratchpad/ref3/cuts.json"))
SRCIDS = {}
for f, ids in re.findall(r'(?:shot|face|go3|back_numbers)\(\s*"(r\d+)",\s*\[([\d, ]+)\]', open("/tmp/claude-0/s/047975074569/scratchpad/r2bl/anim_r3.py").read()):
    SRCIDS.setdefault(f, [int(x) for x in ids.split(",")])
REUSE = {"z6", "z29b", "z36b", "z42", "z44b", "z55", "z55b", "z64b", "z64c"}
new = [None] * len(OLD)
for n, _, _, s, _a in CC.SHOTS:
    if s not in SRCIDS or n in REUSE: continue
    ids = SRCIDS[s]; a, b = OLD[ids[0]], OLD[ids[-1] + 1]; i = CC.IDX[n]; na, nb = CC.CUTS[i], CC.CUTS[i + 1]
    for k in ids: new[k] = na + (OLD[k] - a) * (nb - na) / (b - a)
new[-1] = CC.CUTS[-1]
assert all(x is not None for x in new), [k for k, x in enumerate(new) if x is None]
S3M.cuts3 = new
def cues():
    C = S3M.cues(); T = lambda n, o=0: CC.CUTS[CC.IDX[n]] / 30 + o
    C += [(T("z42"), "hit", .9, {}), (T("z42", .05), "ding", .6, dict(f=988, d=1.2)), (T("z55"), "gasp", .6, {}), (T("z64b", .2), "wink", .6, {}), (T("z6"), "drone", .4, dict(d=1.5, f=55))]; C = [c for c in C if not (c[1] == "engine" and c[0] == 0)]   # pas de moteur sur le village
    return [(t, n, g, (dict(k, d=max(k["d"], 1.2)) if n in ("crowd", "cheer") and "d" in k else k)) for t, n, g, k in C]
def build(END):
    tr = np.zeros(int((END + 4) * SR), np.float32)
    for t, n, g, k in cues():
        if t >= END: continue
        x = steps(**k) if n == "steps" else LIB[n](**k)
        i = int(t * SR); x = x[:len(tr) - i]; tr[i:i + len(x)] += (x * g).astype(np.float32)
    return tr[:int(END * SR)]
if __name__ == "__main__":
    END = CC.CUTS[-1] / 30; a = build(END); print("ok", round(END, 2), float(np.max(np.abs(a))))
