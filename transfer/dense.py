# bvenv/bin/python transfer/dense.py <module.py> <plan> <pas> : construit un plan et calcule une image sur <pas> en tout petit (144x256), sans flou de mouvement, dans dn/<plan>_%04d.png
import sys, os, runpy, bpy, glob
from PIL import Image
_s = Image.Image.save
def save(self, fp, format=None, **k):
    if not isinstance(fp, (str, os.PathLike)): return _s(self, fp, format, **k)
    p = os.fspath(fp); b, e = os.path.splitext(p); t = f"{b}.{os.getpid()}.tmp{e}"; _s(self, t, format, **k); os.replace(t, p)
Image.Image.save = save
M, P, N = sys.argv[1], sys.argv[2], int(sys.argv[3]); os.environ["NORENDER"] = "1"; sys.argv = ['blender', '--', P, '2']
runpy.run_path(M, run_name='__main__')
sc = bpy.context.scene; r = sc.render; r.resolution_percentage = 25; r.use_motion_blur = False; sc.eevee.taa_render_samples = 3; sc.frame_step = N; sc.frame_start = 2
os.makedirs("dn", exist_ok=True); [os.remove(f) for f in glob.glob(f"dn/{P}_*.png")]; r.filepath = f"dn/{P}_"; r.use_overwrite = True; r.use_placeholder = False
bpy.ops.render.render(animation=True)
F = sorted(glob.glob(f"dn/{P}_*.png")); im = [Image.open(f).convert("RGB") for f in F]; o = Image.new("RGB", (144*len(im), 256)); [o.paste(q.resize((144, 256)), (144*i, 0)) for i, q in enumerate(im)]; o.save(f"xfer/{P}.jpg", quality=93)
print("DENSE", P, len(im), flush=True)
