import json, sys, os, time, soundfile as sf
from voxcpm import VoxCPM
script, outdir = sys.argv[1], sys.argv[2]
os.makedirs(outdir, exist_ok=True)
m=VoxCPM.from_pretrained("openbmb/VoxCPM2", load_denoiser=False)
ref="voix/ref_clip.wav"
pt="Mon père ne s'est pas lavé depuis deux mille neuf. Son nuage de puanteur est si gros qu'il lui pleut dessus. Le facteur porte un masque à gaz, et quand mamie fait coucou, les oiseaux tombent du ciel."
for i,(s,e,txt) in enumerate(json.load(open(script))):
    f=f"{outdir}/{i:02d}.wav"
    if os.path.exists(f): continue
    t=time.time()
    w=m.generate(text=txt, prompt_wav_path=ref, prompt_text=pt, reference_wav_path=ref, cfg_value=2.0, inference_timesteps=10)
    sf.write(f, w, m.tts_model.sample_rate); print(i, round(time.time()-t), round(len(w)/m.tts_model.sample_rate,2), "target", round(e-s,2), flush=True)
