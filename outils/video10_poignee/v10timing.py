"""Après la narration : mesure chaque phrase (silences coupés comme au montage) et écrit v3/timing.json."""
import json, subprocess, soundfile as sf
R = "/tmp/claude-0/s/047975074569/scratchpad"; GAP = 0.30
sc = json.load(open(R + "/v10/narr/script.json")); t = 0.0; out = []
for k in range(len(sc)):
    raw = f"{R}/v10/narr/raw/{k:02d}.wav"; tmp = f"{R}/v10/narr/t{k:02d}.wav"
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", raw, "-af", "silenceremove=start_periods=1:start_threshold=-45dB:stop_periods=-1:stop_threshold=-45dB:stop_duration=0.25,aresample=48000", "-ac", "1", tmp], check=True)
    d = len(sf.read(tmp)[0]) / 48000; out.append([round(t, 3), round(t + d, 3)]); t += d + GAP
json.dump(out, open(R + "/v10/timing.json", "w")); print("total", round(t, 2))
