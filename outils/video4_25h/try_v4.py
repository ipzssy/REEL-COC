import sys, traceback
sys.argv = ["x", "--", "none"]
import runpy
g = runpy.run_path("/tmp/claude-0/s/047975074569/scratchpad/r2bl/anim_v4.py", run_name="lib")
import anim as A
for k in sys.stdin.read().split(","):
    k = k.strip()
    try: g["core"].reset(); A._CTR.clear(); g["SH4"][k]()
    except Exception as e: print("FAIL", k, repr(e), traceback.format_exc().splitlines()[-3], flush=True)
