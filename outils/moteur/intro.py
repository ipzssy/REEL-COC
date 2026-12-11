# Shared opening + music for every video (user rule 2026-12-10):
# 1) the village aerial from Banque du Temps (shot a0) opens every video, on « Dans cette ville »
# 2) the background music of Banque du Temps is used on every video
import subprocess, os
R = "/tmp/claude-0/s/047975074569/scratchpad"
MUSIC = "/root/.claude/uploads/a1b820b1-a2af-5d84-809e-5cde2a0cade6/0e06fdef-audio205Bmusic5D.mp3"
MVOL = 0.9
A0 = R + "/r2bl/out/anim/a0"
def run(c): subprocess.run(c, check=True)
def apply(O, out, d, fps=30):
    n = len([f for f in os.listdir(A0) if f.endswith(".png")]); k = min(n, d)
    iv = O + "/intro_a0.mp4"
    run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", str(fps), "-start_number", "1", "-i", A0 + "/f_%04d.png",
         "-frames:v", str(k), "-r", str(fps), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "16", iv])
    if d <= k:
        os.replace(iv, out); return
    # plan d'ouverture plus long que le survol : on tient la dernière image (pas de retour en arrière)
    tmp = O + "/v000_hold.mp4"
    run(["ffmpeg", "-loglevel", "error", "-y", "-i", iv, "-vf", f"tpad=stop_mode=clone:stop={d - k}", "-frames:v", str(d), "-r", str(fps), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "16", tmp])
    os.replace(tmp, out); return
    rest = O + "/v000_rest.mp4"
    run(["ffmpeg", "-loglevel", "error", "-y", "-i", out, "-frames:v", str(d - k), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "16", rest])
    lst = O + "/intro_list.txt"; open(lst, "w").write(f"file '{iv}'\nfile '{rest}'\n")
    tmp = O + "/v000_intro.mp4"
    run(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", lst, "-r", str(fps), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "16", tmp])
    os.replace(tmp, out)
