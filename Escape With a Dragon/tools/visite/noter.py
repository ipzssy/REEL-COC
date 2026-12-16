"""Ajoute une capture au manifeste pendant la visite : python tools/visite/noter.py <manifeste> <section> <nom> <source> "<légende>"
La source est le fichier produit par Studio (capture d'écran ou vidéo) ; « dernier » prend la dernière capture d'écran
du dossier des résultats d'outils ($CAPTURES_SRC)."""
import glob, json, os, sys
man, sec, nom, src, leg = sys.argv[1:6]
if src == "dernier":
    src = max(glob.glob(os.path.join(os.environ["CAPTURES_SRC"], "mcp-Roblox_Studio-blob-*.jpg")), key=os.path.getmtime)
m = json.load(open(man, encoding="utf-8")) if os.path.exists(man) else {"sections": []}
s = next((x for x in m["sections"] if x["id"] == sec), None)
if s is None:
    s = {"id": sec, "titre": sec, "medias": []}
    m["sections"].append(s)
s["medias"] = [x for x in s["medias"] if x["nom"] != nom] + [{"src": src.replace("\\", "/"), "nom": nom, "legende": leg}]
json.dump(m, open(man, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(sec, nom, "<-", os.path.basename(src))
