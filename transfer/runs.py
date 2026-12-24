# Comme runb.py, avec des images de matière écrites en une fois (trois calculs lancés ensemble ne lisent plus un fichier à moitié écrit).
import sys, os, runpy, bpy
from PIL import Image
_s = Image.Image.save
def save(self, fp, format=None, **k):
    if not isinstance(fp, (str, os.PathLike)): return _s(self, fp, format, **k)
    p = os.fspath(fp); b, e = os.path.splitext(p); t = f"{b}.{os.getpid()}.tmp{e}"
    _s(self, t, format, **k); os.replace(t, p)
Image.Image.save = save
script = sys.argv[1]; sys.argv = ['blender', '--'] + sys.argv[2:]
runpy.run_path(script, run_name='__main__')
