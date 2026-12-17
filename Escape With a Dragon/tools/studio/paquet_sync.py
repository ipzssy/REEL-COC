"""Synchronisation ÉCONOME de Studio (sans plugin Rojo ni code collé dans la conversation).
1. python tools/studio/paquet_sync.py <commit>      -> blender/_sync/paquet.rbxm (scripts de src/ modifiés depuis <commit>)
   ou python tools/studio/paquet_sync.py --fichiers src/...luau ...
2. Envoyer blender/_sync/paquet.rbxm sur Roblox (Open Cloud, assetType Model ; une NOUVELLE RÉVISION du même modèle :
   PATCH /assets/v1/assets/<id> ; id dans tools/studio/.paquet_id, fichier non versionné).
3. Dans Studio (Édition) : exécuter tools/studio/appliquer_paquet.luau avec l'id -> copie les Source.
Le paquet contient un dossier par script, nommé par son chemin (« ReplicatedStorage/Shared/Config/X »)."""
import json, pathlib, subprocess, sys

RACINE = pathlib.Path(__file__).resolve().parents[2]
SORTIE = RACINE / "blender" / "_sync"
SORTIE.mkdir(parents=True, exist_ok=True)

if sys.argv[1] == "--fichiers":
    fichiers = sys.argv[2:]
else:
    r = subprocess.run(["git", "diff", "--name-only", "--diff-filter=AM", "--relative", sys.argv[1], "HEAD", "--", "src"],
                       cwd=RACINE, capture_output=True, check=True)
    fichiers = r.stdout.decode("utf-8").split()
    # modifications non validées aussi
    r = subprocess.run(["git", "diff", "--name-only", "--relative", "--", "src"], cwd=RACINE, capture_output=True, check=True)
    fichiers = sorted(set(fichiers) | set(r.stdout.decode("utf-8").split()))

arbre = {"$className": "Folder"}
for f in fichiers:
    p = pathlib.PurePosixPath(f)
    parts = p.parts[p.parts.index("src") + 1:]
    nom = parts[-1]
    for suf in (".server.luau", ".client.luau", ".luau"):
        if nom.endswith(suf):
            nom = nom[: -len(suf)]
            break
    cle = "/".join(list(parts[:-1]) + [nom])
    arbre[cle.replace("/", "|")] = {"$path": str((RACINE / f).resolve())}

projet = SORTIE / "paquet.project.json"
projet.write_text(json.dumps({"name": "PaquetSync", "tree": arbre}, ensure_ascii=False, indent=1), encoding="utf-8")
subprocess.run(["rojo", "build", str(projet), "-o", str(SORTIE / "paquet.rbxm")], check=True)
print(f"{len(fichiers)} scripts -> {SORTIE / 'paquet.rbxm'}")
