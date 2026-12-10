"""Génère un script Luau qui recopie des fichiers src/ dans Studio (quand le plugin Rojo n'est pas connecté).
Usage : python tools/studio/push_sources.py <fichier.luau> ... > sortie.luau"""
import sys, pathlib
ROOTS = {"ServerScriptService": "game.ServerScriptService", "ReplicatedStorage": "game.ReplicatedStorage",
         "StarterPlayer": "game.StarterPlayer"}
out = ["local n = 0"]
for f in sys.argv[1:]:
    p = pathlib.Path(f).resolve()
    parts = p.parts[p.parts.index("src") + 1:]
    expr = ROOTS[parts[0]]
    for seg in parts[1:-1]:
        expr += f':WaitForChild("{seg}")'
    name = parts[-1].rsplit(".", 1)[0]
    if name.endswith(".server") or name.endswith(".client"):
        name = name.rsplit(".", 1)[0]
    src = p.read_text(encoding="utf-8")
    eq = "=" * 8
    assert f"]{eq}]" not in src
    out.append(f'do local s = {expr}:FindFirstChild("{name}") assert(s, "{name}") s.Source = [{eq}[{src}]{eq}] n += 1 end')
out.append('return n .. " scripts mis à jour"')
print("\n".join(out))
