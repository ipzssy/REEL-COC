"""Prépare le report, dans la place privée v181, des 4 scripts modifiés après la panne de Studio.
Pour chaque script : empreinte de la version v181 (commit bc699c3) et de la version du dépôt (HEAD).
Le script Studio n'écrit QUE si le script de la place a l'empreinte v181 (sinon il refuse et le signale).
Usage : python tools/report_v181/generer.py  (depuis « Escape With a Dragon »)"""
import subprocess, os
ICI = os.path.dirname(os.path.abspath(__file__))
FICHIERS = [
    ("src/ReplicatedStorage/Shared/Logic/ProgressionInfo.luau", "game.ReplicatedStorage.Shared.Logic.ProgressionInfo"),
    ("src/StarterPlayer/StarterPlayerScripts/Client/Controllers/RisqueOeuf.luau", "game.StarterPlayer.StarterPlayerScripts.Client.Controllers.RisqueOeuf"),
    ("src/StarterPlayer/StarterPlayerScripts/Client/UI/Ecrans/Ameliorations.luau", "game.StarterPlayer.StarterPlayerScripts.Client.UI.Ecrans.Ameliorations"),
    ("src/ServerScriptService/Server/StudioTestHook.luau", "game.ServerScriptService.Server.StudioTestHook"),
]
def empreinte(t: str) -> tuple[int, int]:
    t = t.replace("\r", "")
    h = 0
    for b in t.encode("utf-8"):
        h = (h * 131 + b) % 1000000007
    return len(t.encode("utf-8")), h
CHK = """local function empreinte(s)
	s = string.gsub(s, "\\r", "")
	local h = 0
	for i = 1, #s do
		h = (h * 131 + string.byte(s, i)) % 1000000007
	end
	return #s, h
end
"""
verif = [CHK, "local res = {}"]
for chemin, inst in FICHIERS:
    ancien = subprocess.run(["git", "show", f"bc699c3:Escape With a Dragon/{chemin}"], capture_output=True, text=True, encoding="utf-8", cwd=os.path.join(ICI, "..", "..")).stdout
    nouveau = open(os.path.join(ICI, "..", "..", chemin), encoding="utf-8").read().replace("\r", "")
    (la, ha), (ln, hn) = empreinte(ancien), empreinte(nouveau)
    nom = os.path.basename(chemin).replace(".luau", "")
    assert "]=====]" not in nouveau
    verif.append(f"""do
	local ok, s = pcall(function() return {inst}.Source end)
	if not ok then table.insert(res, "{nom} : INTROUVABLE") else
		local l, h = empreinte(s)
		local etat = if l == {la} and h == {ha} then "version v181 (à reporter)" elseif l == {ln} and h == {hn} then "déjà à jour" else ("INCONNU (" .. l .. " octets)")
		table.insert(res, "{nom} : " .. etat)
	end
end""")
    open(os.path.join(ICI, f"appliquer_{nom}.luau"), "w", encoding="utf-8", newline="\n").write(f"""-- Report v181 -> dépôt pour {nom} (généré par generer.py ; à exécuter en mode Edit dans la place PRIVÉE)
{CHK}local cible = {inst}
local l, h = empreinte(cible.Source)
if l == {ln} and h == {hn} then
	return "{nom} : déjà à jour, rien écrit"
end
if not (l == {la} and h == {ha}) then
	return "{nom} : REFUS, le script de la place n'est pas la version v181 attendue (" .. l .. " octets)"
end
cible.Source = [=====[{nouveau}]=====]
local l2, h2 = empreinte(cible.Source)
return "{nom} : " .. (if l2 == {ln} and h2 == {hn} then "reporté et vérifié" else "ÉCHEC de vérification après écriture")
""")
    print(nom, "v181", la, ha, "| dépôt", ln, hn)
verif.append('return table.concat(res, "\\n")')
open(os.path.join(ICI, "verifier.luau"), "w", encoding="utf-8", newline="\n").write("-- Lecture seule : état des 4 scripts dans la place ouverte\n" + "\n".join(verif) + "\n")
