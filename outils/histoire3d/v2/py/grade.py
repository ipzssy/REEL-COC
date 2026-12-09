# Étalonnage final : saturation moyenne ramenée à 106 et éclaircissement (gamma) des plans dont la luminance moyenne est < 108.
# Le gamma ne s'applique que sur des plans entiers : la frontière tombe toujours sur une coupe.
import cv2, numpy as np, sys, subprocess, json
src, dst = sys.argv[1], sys.argv[2]
cap = cv2.VideoCapture(src); fps = cap.get(cv2.CAP_PROP_FPS); L=[]; S=[]; cuts=[0]; ph=None; i=0
while True:
    ok, f = cap.read()
    if not ok: break
    f = cv2.resize(f, (144, 256)); hsv = cv2.cvtColor(f, cv2.COLOR_BGR2HSV); g = cv2.cvtColor(f, cv2.COLOR_BGR2GRAY)
    L.append(g.mean()); S.append(hsv[..., 1].mean())
    h = cv2.calcHist([hsv], [0, 1], None, [30, 32], [0, 180, 0, 256])
    if ph is not None and (cv2.compareHist(ph, h, cv2.HISTCMP_CORREL) < .75 or cv2.absdiff(g, pg).mean() > 28) and i - cuts[-1] > 4: cuts.append(i)
    ph = h; pg = g; i += 1
N = i; cuts.append(N); L = np.array(L); S = np.array(S)
k = round(float(np.clip(106 / S.mean(), .7, 1.3)), 3)
segs = []
for a, b in zip(cuts[:-1], cuts[1:]):
    if b >= N - 18: continue
    m = min(L[a:b].mean(), float(np.percentile(L[a:b], 5)) + 6)
    if m < 108: segs.append((a / fps, b / fps, round(float(min(1.7, 1 + (108 - m) / 45)), 2)))
br = round(-(L.mean() - 138) / 255, 3) if L.mean() > 142 else 0
vf = f"eq=saturation={k}:brightness={br}"
for a, b, gmm in segs: vf += f",eq=gamma={gmm}:enable='between(t,{a:.3f},{b - 0.001:.3f})'"
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", src, "-vf", vf, "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p", "-c:a", "copy", "-movflags", "+faststart", dst], check=True)
print(json.dumps({"sat_avant": round(float(S.mean()), 1), "facteur_sat": k, "plans_eclaircis": [(round(a, 2), round(b, 2), g) for a, b, g in segs]}, ensure_ascii=False))
