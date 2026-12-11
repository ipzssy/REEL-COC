"""Génère un script Luau qui recopie des fichiers src/ dans Studio (quand le plugin Rojo n'est pas connecté).
Usage : python tools/studio/push_sources.py <fichier.luau> ... > sortie.luau"""
import sys, pathlib
ROOTS = {"ServerScriptService": "game.ServerScriptService", "ReplicatedStorage": "game.ReplicatedStorage",
         "StarterPlayer": "game.StarterPlayer"}
out = ["local n = 0"]
for f in sys.argv[1:]:
    p = pathlib.Path(f).resolve()
    parts = p.parts[p.parts.index("src") + 1:]
    name = parts[-1].rsplit(".", 1)[0]
    if name.endswith(".server") or name.endswith(".client"):
        name = name.rsplit(".", 1)[0]
    src = p.read_text(encoding="utf-8")
    eq = "=" * 8
    assert f"]{eq}]" not in src
    dossiers = "".join(f' if not p:FindFirstChild("{d}") then local f = Instance.new("Folder") f.Name = "{d}" f.Parent = p end p = p["{d}"]'
                       for d in parts[1:-1])
    classe = "Script" if parts[-1].endswith(".server.luau") else "LocalScript" if parts[-1].endswith(".client.luau") else "ModuleScript"
    out.append(f'do local p: any = {ROOTS[parts[0]]}{dossiers} local s = p:FindFirstChild("{name}") '
               f'if not s then s = Instance.new("{classe}") s.Name = "{name}" s.Parent = p end s.Source = [{eq}[{src}]{eq}] n += 1 end')
out.append('return n .. " scripts mis à jour"')
print("\n".join(out))
