import json, subprocess, os, re, sys
import soundfile as sf, numpy as np
R = "/tmp/claude-0/s/047975074569/scratchpad"; O = R + "/r2bl/asmb3"; os.makedirs(O, exist_ok=True)
FPS = 30
sys.path.insert(0, R + "/r2bl"); import b3cuts as VC
cuts = VC.CUTS; NAMES = [n for n, _, _ in VC.SHOTS]
script = json.load(open(R + "/v3b/narr/script.json")); TIM = VC.timing()
N_SHOTS = len(NAMES)
SHOT_IMG = {}
OVER = {NAMES.index("b11"): "12 ANS", NAMES.index("b16"): "1 H", NAMES.index("b36"): "CE SOIR", NAMES.index("b47"): "LE LENDEMAIN", NAMES.index("b57"): "AUJOURD'HUI", NAMES.index("b60"): "HIER"}
WHITE = ("0xffffff", "0x000000@0.5", 0.0, "h*0.13")
OVCOL = {NAMES.index(n): WHITE for n in ("b36", "b47", "b57", "b60")}
ZOOM = {0: (1.0, 1.10), 1: (1.0, 1.12), 2: (1.0, 1.10), 3: (1.0, 1.10), 4: (1.0, 1.10), 5: (1.0, 1.10)}
END = cuts[N_SHOTS] / FPS
def run(c): subprocess.run(c, check=True)
# ---- video per shot
parts = []
for i in range(N_SHOTS):
    d = cuts[i + 1] - cuts[i]; z0, z1 = ZOOM.get(i, (1.0, 1.1))
    img = f"{R}/r2bl/out/b3test/{NAMES[i]}.png"; out = f"{O}/v{i:03d}.mp4"
    adir = f"{R}/r2bl/out/anim/{os.environ.get('B3PFX', 'b3_')}{NAMES[i]}"
    anim = os.path.isdir(adir) and len([f for f in os.listdir(adir) if f.endswith(".png")]) >= d
    vf = "scale=576:1024:flags=lanczos" if anim else (f"scale=1152:2048,zoompan=z='{z0}+({z1}-{z0})*on/{d}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d={d}:s=576x1024:fps={FPS}")
    if i in OVER:
        fc, bc, frac, yy = OVCOL.get(i, ("0xff3b3b", "0xff8a8a@0.6", 0.35, "h*0.30"))
        t0 = round(d / FPS * frac, 2)
        vf += (f",drawtext=fontfile={R}/bl/mont900.ttf:text='{OVER[i].replace(chr(39), chr(8217))}':fontcolor={fc}:fontsize=44:x=(w-tw)/2+{0 if i in OVCOL else 40}:y={yy}-12*min(1\\,(t-{t0})*4)"
               f":alpha='min(1\\,max(0\\,(t-{t0})*6))':borderw=2:bordercolor={bc}")
    inp = ["-framerate", str(FPS), "-start_number", "1", "-i", adir + "/f_%04d.png"] if anim else ["-loop", "1", "-i", img]
    run(["ffmpeg", "-loglevel", "error", "-y"] + inp + ["-vf", vf, "-frames:v", str(d), "-r", str(FPS), "-pix_fmt", "yuv420p", "-c:v", "libx264", "-crf", "16", out])
    if i == 0: import intro as IN; IN.apply(O, out, d)
    parts.append(out)
open(O + "/list.txt", "w").write("".join(f"file '{p}'\n" for p in parts))
run(["ffmpeg", "-loglevel", "error", "-y", "-f", "concat", "-safe", "0", "-i", O + "/list.txt", "-c", "copy", O + "/video.mp4"])
# ---- voice: each phrase stretched into its original window
SR = 48000; track = np.zeros(int((END + 3) * SR), np.float32); words = []; cursor = 0.0
for k, (_s, _e, txt) in enumerate(script):
    s, e = TIM[k]
    if s >= END: break
    raw = f"{R}/v3b/narr/raw/{k:02d}.wav"
    if not os.path.exists(raw): print("missing", raw); continue
    tmp = f"{O}/n{k:02d}.wav"
    run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-af", "silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_threshold=-45dB:stop_duration=0.25,aresample=48000", "-ac", "1", tmp])
    a, _ = sf.read(tmp); dur = len(a) / SR
    s0 = max(s, cursor + 0.10)                       # never overlap the previous phrase
    tempo = min(1.07, max(0.97, dur / max(0.5, e - s0)))   # natural speed: at most +7 %, at most -3 %
    run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp, "-af", f"rubberband=tempo={tempo:.4f}:pitchq=quality", tmp + ".s.wav"])
    b, _ = sf.read(tmp + ".s.wav"); i0 = int(s0 * SR); track[i0:i0 + len(b)] += b[:len(track) - i0].astype(np.float32)
    e0 = s0 + len(b) / SR; cursor = e0; LAST = (s0, e0)
    print(k, "tempo", round(tempo, 3), "start", round(s0, 2), "end", round(e0, 2), "win_end", e)
    ws = txt.split(); wt = np.array([max(2, len(re.sub(r"[^\w]", "", w))) for w in ws], float); cum = np.concatenate([[0], np.cumsum(wt)]) / wt.sum()
    for j, w in enumerate(ws): words.append((s0 + (e0 - s0) * cum[j], s0 + (e0 - s0) * cum[j + 1], re.sub(r"[.,:;!?]", "", w).lower()))
sf.write(O + "/voice.wav", track[:int(END * SR)], SR)
# ---- captions (ASS)
def ts(t): h = int(t // 3600); m = int(t % 3600 // 60); return f"{h}:{m:02d}:{t % 60:05.2f}"
ass = ["[Script Info]", "ScriptType: v4.00+", "PlayResX: 576", "PlayResY: 1024", "", "[V4+ Styles]",
       "Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding",
       "Style: W,Montserrat Thin ExtraBold,56,&H0049E6F7,&H0049E6F7,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,4.2,0,5,10,10,10,1",
       "", "[Events]", "Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text"]
for (a, b, w) in words:
    if a >= END: break
    ass.append(f"Dialogue: 0,{ts(a)},{ts(min(b, END))},W,,0,0,0,,{{\\pos(288,734)}}{w}")
open(O + "/cap.ass", "w").write("\n".join(ass))
# ---- mix with original music stem
sys.path.insert(0, R + "/r2bl"); import sfxb3 as SFX
sx = SFX.build(END); sx = sx / max(1.0, float(np.max(np.abs(sx))) / 1.1)
sf.write(O + "/sfx.wav", sx, 48000); import intro as IN; MUS = IN.MUSIC
run(["ffmpeg", "-loglevel", "error", "-y", "-i", O + "/video.mp4", "-i", O + "/voice.wav", "-stream_loop", "-1", "-i", MUS, "-i", O + "/sfx.wav",
     "-filter_complex", f"[1]loudnorm=I=-15:TP=-1.5,aresample=48000[v];[2]atrim=0:{END},volume={IN.MVOL},volume=0.15:enable='between(t\\,{LAST[0]-.2:.2f}\\,{LAST[1]+.3:.2f})'[m];[3]volume=0.55,volume=0.2:enable='between(t\\,{LAST[0]-.2:.2f}\\,{LAST[1]+.3:.2f})'[s];[v][m][s]amix=inputs=3:normalize=0,alimiter=limit=0.95,atrim=0:{END}[a];[0]ass={O}/cap.ass[vv]",
     "-map", "[vv]", "-map", "[a]", "-c:v", "libx264", "-crf", "17", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-t", str(END), O + ("/brouillon.mp4" if os.environ.get("DRAFT") else "/bus_des_compliments.mp4")])
print("done", END)
