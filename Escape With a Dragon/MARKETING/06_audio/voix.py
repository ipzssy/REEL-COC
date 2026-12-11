"""Atelier vocal : une voix ORIGINALE décrite par un texte (jamais clonée sur une personne), jouée phrase par phrase.
  python voix.py creer <fr|en> <sortie.wav> [essais] [qwen|voxcpm]  crée la voix maison à partir de PERSONNAGE (Qwen3-TTS, Apache-2.0)
  python voix.py jouer <partition.json> <sortie.wav> [voxcpm|qwen]   (sans moteur : VoxCPM2, puis Qwen en secours) joue chaque réplique avec la voix maison, puis assemble et traite
Moteur : démonstrations officielles Qwen et VoxCPM2 sur Hugging Face (gratuites, sans compte, quota variable). ATTENTION : le texte est
envoyé à ce service : accord de l'utilisateur nécessaire pour un vrai scénario. Partition : voir exemple_partition_fr.json."""
import json, pathlib, subprocess, sys, time, urllib.request as u, uuid
import numpy as np
SR = 48000
PERSONNAGE = ("An original young adult male voice, about twenty-four, {acc}. Relaxed medium-low pitch, warm and slightly raspy chest voice. "
  "Energetic gaming content creator talking to a close friend: playful, confident, crisp articulation, quick but clear. Starts hushed and "
  "suspenseful, hits the key words hard, leaves short dramatic pauses, ends with a burst of excitement. Never shrill, never childish, never a news reader.")
ACC = {"fr": "native speaker of standard French from France", "en": "native speaker of American English"}; NOM = {"fr": "French", "en": "English"}
TEXTE = {"fr": "Attends, attends... tu vois cette porte ? Ne l'ouvre surtout pas. Parce que derrière, il y a quelque chose. Et le pire ? C'est qu'il t'a déjà entendu. Alors cours !",
         "en": "Wait, wait... you see that door? Do not open it. Because there's something behind it. And the worst part? It already heard you. So run!"}

def appel(hote, fonction, data):
    b = f"https://{hote}.hf.space/gradio_api/call/{fonction}"
    for n in range(2):
        try:
            i = json.load(u.urlopen(u.Request(b, json.dumps({"data": data}).encode(), {"Content-Type": "application/json"}), timeout=60))["event_id"]
            ev = ""
            for l in u.urlopen(f"{b}/{i}", timeout=280):
                l = l.decode().strip()
                if l.startswith("event:"): ev = l[6:].strip()
                elif l.startswith("data:") and ev in ("complete", "error"):
                    if ev == "error": raise RuntimeError(l[:200])
                    return u.urlopen(next(x for x in json.loads(l[5:]) if isinstance(x, dict) and x.get("url"))["url"], timeout=120).read()
        except Exception as e:
            print("  nouvel essai :", repr(e)[:120]); time.sleep(8)
    raise RuntimeError("service indisponible ou quota atteint : réessayer plus tard")

def envoyer(hote, fichier):
    """Dépose la voix maison (synthétique) pour que le modèle garde le même timbre d'une réplique à l'autre."""
    s = uuid.uuid4().hex; f = pathlib.Path(fichier)
    corps = f'--{s}\r\nContent-Disposition: form-data; name="files"; filename="voix.wav"\r\nContent-Type: audio/wav\r\n\r\n'.encode() + f.read_bytes() + f"\r\n--{s}--\r\n".encode()
    p = json.load(u.urlopen(u.Request(f"https://{hote}.hf.space/gradio_api/upload", corps, {"Content-Type": f"multipart/form-data; boundary={s}"}), timeout=120))[0]
    return {"path": p, "meta": {"_type": "gradio.FileData"}}

class Comedien:
    """VoxCPM2 d'abord ; s'il ne répond plus, Qwen3-TTS reprend la même voix maison synthétique (jeu moins dirigé). Les deux : Apache-2.0."""
    HOTE = {"voxcpm": "openbmb-voxcpm-demo", "qwen": "qwen-qwen3-tts"}
    def __init__(self, voix, langue, cfg, moteurs): self.voix, self.langue, self.cfg, self.moteurs, self.ref = voix, langue, cfg, list(moteurs), {}
    def dire(self, texte, jeu):
        while self.moteurs:
            m = self.moteurs[0]; h = self.HOTE[m]
            try:
                if m not in self.ref: self.ref[m] = envoyer(h, self.voix)
                return (appel(h, "generate", [texte, jeu, self.ref[m], False, "", self.cfg, False, False]) if m == "voxcpm" else
                        appel(h, "generate_voice_clone", [self.ref[m], "", texte, NOM[self.langue], True, "1.7B"]))
            except Exception as e: print(f"  {m} abandonné : {str(e)[:90]}"); self.moteurs.pop(0)
        sys.exit("aucun service vocal gratuit disponible : réessayer plus tard, ou installer la solution locale (VOIX.md)")

def pcm(octets, filtre="anull"):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", "-", "-af", filtre, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], input=octets, capture_output=True, check=True)
    return np.frombuffer(r.stdout, np.float32).copy()

def rogner(x):
    """Retire les blancs du début et de la fin (les pauses viennent de la partition) et adoucit les bords."""
    n = SR // 100; r = np.array([np.sqrt((x[i:i + n] ** 2).mean()) for i in range(0, len(x) - n, n)]); v = np.flatnonzero(r > r.max() * .03)
    x = x[max(0, (v[0] - 2) * n):(v[-1] + 6) * n]; f = SR // 200; x[:f] *= np.linspace(0, 1, f); x[-f:] *= np.linspace(1, 0, f); return x

def wav(x): return subprocess.run(["ffmpeg", "-v", "error", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-f", "wav", "-"], input=x.astype(np.float32).tobytes(), capture_output=True, check=True).stdout

# voix : coupe les graves inutiles, retire un peu de « boîte », ajoute présence et air, calme les « s », égalise les niveaux
TRAITEMENT = ("highpass=f=85,equalizer=f=300:t=q:w=1.1:g=-2,equalizer=f=3600:t=q:w=1.0:g=2.5,highshelf=f=10000:g=1.5,deesser=i=0.35,"
              "acompressor=threshold=-20dB:ratio=3:attack=6:release=90:makeup=2,alimiter=limit=0.89:level=false")

def jouer(partition, sortie, moteur=""):
    p = json.loads(pathlib.Path(partition).read_text("utf-8")); base = pathlib.Path(partition).parent
    c = Comedien(base / p["voix_maison"], p["langue"], p.get("cfg", 2.0), [moteur] if moteur else ["voxcpm", "qwen"]); morceaux, reperes, t = [], [], 0.0
    for r in p["repliques"]:
        x = rogner(pcm(c.dire(r["texte"], r["jeu"])))
        x *= .12 / max(1e-4, np.sqrt((x ** 2).mean())) * 10 ** (r.get("energie", 0) / 20); d = len(x) / SR; v = r.get("vitesse", 1.0)
        if "duree" in r: v = min(1.15, max(.9, d / r["duree"]))          # caler sur l'image, sans jamais déformer la voix
        if abs(v - 1) > .01: x = pcm(wav(x), f"atempo={v:.3f}")
        reperes.append({"texte": r["texte"], "debut": round(t, 2), "fin": round(t + len(x) / SR, 2)}); pause = r.get("pause", .15)
        morceaux += [x, np.zeros(int(pause * SR), np.float32)]; t += len(x) / SR + int(pause * SR) / SR; print(f"  {reperes[-1]['debut']:5.2f}s x{v:.2f} {r['texte']}")
    x = pcm(wav(np.concatenate(morceaux)), TRAITEMENT); s = pathlib.Path(sortie); s.write_bytes(wav(x)); s.with_suffix(".reperes.json").write_text(json.dumps(reperes, ensure_ascii=False, indent=1), "utf-8")
    print(s.name, f"{len(x) / SR:.2f} s")

def creer(lg, sortie, essais="1", moteur="qwen"):
    for i in range(int(essais)):
        s = pathlib.Path(sortie); s = s if essais == "1" else s.with_stem(f"{s.stem}{i + 1}")
        d = PERSONNAGE.format(acc=ACC[lg])
        o = (appel("qwen-qwen3-tts", "generate_voice_design", [TEXTE[lg], NOM[lg], d]) if moteur == "qwen" else
             appel("openbmb-voxcpm-demo", "generate", [TEXTE[lg], d, None, False, "", 2.0, False, False]))
        s.write_bytes(wav(rogner(pcm(o)))); print(s.name)

if __name__ == "__main__": {"creer": creer, "jouer": jouer}[sys.argv[1]](*sys.argv[2:])
