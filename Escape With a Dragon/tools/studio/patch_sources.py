"""Génère un script Luau qui applique à Studio les modifications de fichiers src/ depuis un commit git
(remplacements de texte exact, avec contexte) quand le plugin Rojo ne synchronise pas.
Usage : python tools/studio/patch_sources.py <commit> <sortie.luau> <fichier.luau> ..."""
import sys, subprocess, difflib, pathlib
ROOTS = {"ServerScriptService": "game.ServerScriptService", "ReplicatedStorage": "game.ReplicatedStorage",
         "StarterPlayer": "game.StarterPlayer"}
commit, outp, files = sys.argv[1], sys.argv[2], sys.argv[3:]
L = ['local function rep(s, a, b) local i, j = string.find(s.Source, a, 1, true) assert(i, s.Name .. " : contexte introuvable") '
     'assert(not string.find(s.Source, a, j + 1, true), s.Name .. " : contexte ambigu") '
     's.Source = string.sub(s.Source, 1, i - 1) .. b .. string.sub(s.Source, j + 1) end', 'local n = 0']
for f in files:
    p = pathlib.Path(f)
    parts = p.parts[p.parts.index("src") + 1:]
    expr = ROOTS[parts[0]] + "".join(f':WaitForChild("{x}")' for x in parts[1:-1])
    name = parts[-1].split(".")[0]
    old = subprocess.run(["git", "show", f"{commit}:./{p.as_posix()}"], capture_output=True, check=True).stdout.decode("utf-8").replace("\r\n", "\n").splitlines(True)
    new = p.read_text(encoding="utf-8").replace("\r\n", "\n").splitlines(True)
    L.append(f'do local s = {expr}:FindFirstChild("{name}") assert(s, "{name}")')
    # un bloc par groupe de modifications voisines (contextes jamais chevauchants), appliqués de la fin vers le début
    for g in reversed(list(difflib.SequenceMatcher(None, old, new, autojunk=False).get_grouped_opcodes(3))):
        a = "".join(old[g[0][1]:g[-1][2]]); b = "".join(new[g[0][3]:g[-1][4]])
        L.append(f'rep(s, [=====[{a}]=====], [=====[{b}]=====])')
    L.append('n += 1 end')
L.append('return n .. " scripts corrigés"')
pathlib.Path(outp).write_text("\n".join(L), encoding="utf-8")
