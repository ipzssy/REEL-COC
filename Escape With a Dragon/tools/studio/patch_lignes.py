"""Synchronisation de Studio par LIGNES MODIFIÉES (ni plugin Rojo, ni envoi de fichier).
Usage : python tools/studio/patch_lignes.py <commit présent dans Studio> <dossier de sortie> [<fichier src/...> ...]
Écrit des scripts Luau « sync_1.luau », « sync_2.luau »… à exécuter en mode Édition (execute_luau). Chaque fichier n'est
écrit que si son empreinte AVANT est celle du commit et son empreinte APRÈS celle du dépôt : une ligne mal recopiée est
refusée et nommée, jamais enregistrée. Contrôle final : tools/studio/empreintes_studio.luau et empreintes_depot.py."""
import pathlib
import re
import subprocess
import sys

RACINE = pathlib.Path(__file__).resolve().parents[2]
TAILLE = 26000  # caractères par script de sortie
AIDE = pathlib.Path(__file__).with_name("patch_lignes_aide.luau")


def h(b: bytes) -> int:
    x = 7
    for o in b:
        x = (x * 31 + o) % 1000000007
    return x


def git(*a: str) -> bytes:
    return subprocess.run(["git", "-c", "core.quotepath=false", *a], cwd=RACINE, capture_output=True, check=True).stdout


def lf(b: bytes) -> bytes:
    return b.replace(b"\r\n", b"\n")


def chemin(f: str) -> tuple[str, str]:
    p = f[len("src/"):]
    for suf, classe in ((".server.luau", "Script"), (".client.luau", "LocalScript"), (".luau", "ModuleScript")):
        if p.endswith(suf):
            return p[: -len(suf)], classe
    raise SystemExit("fichier inattendu : " + f)


def crochets(t: str) -> tuple[str, str]:
    n = 2
    while "]" + "=" * n + "]" in t:
        n += 1
    return "[" + "=" * n + "[", "]" + "=" * n + "]"


def bloc(t: str) -> str:
    a, b = crochets(t)
    return a + "\n" + t + b


def main() -> None:
    commit, sortie = sys.argv[1], pathlib.Path(sys.argv[2])
    fichiers = sys.argv[3:]
    if not fichiers:
        modifies = git("diff", "--name-only", "--diff-filter=AM", "--relative", commit, "--", "src").decode().split("\n")
        nouveaux = git("ls-files", "--others", "--exclude-standard", "--", "src").decode().split("\n")
        fichiers = sorted({f for f in modifies + nouveaux if f.endswith(".luau")})
    blocs = []
    for f in fichiers:
        nom, classe = chemin(f)
        neuf = lf((RACINE / f).read_bytes())
        r = subprocess.run(["git", "show", f"{commit}:./{f}"], cwd=RACINE, capture_output=True)
        if r.returncode != 0:  # nouveau script
            t = neuf.decode("utf-8")
            blocs.append(f'N("{nom}","{classe}",{h(neuf)},{bloc(t)})')
            continue
        vieux = lf(r.stdout)
        if vieux == neuf:
            continue
        d = lf(git("diff", "--minimal", "-U0", "--relative", commit, "--", f)).decode("utf-8")
        ln = neuf.decode("utf-8").split("\n")
        H = []
        for m in re.finditer(r"^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", d, re.M):
            a, na, c, nc = int(m[1]), int(m[2] or 1), int(m[3]), int(m[4] or 1)
            if na == 0:
                a += 1  # insertion APRÈS la ligne a
            t = "\n".join(ln[c - 1 : c - 1 + nc])
            H.append(f"{{{a},{na}}}" if nc == 0 else f"{{{a},{na},{h(t.encode())},{bloc(t)}}}")
        blocs.append(f'P("{nom}",{h(vieux)},{h(neuf)},{{\n' + ",\n".join(H) + "})")
    sortie.mkdir(parents=True, exist_ok=True)
    for v in sortie.glob("sync_*.luau"):
        v.unlink()
    paquets, cours = [], ""
    for b in blocs:
        if cours and len(cours) + len(b) > TAILLE:
            paquets.append(cours)
            cours = ""
        cours += b + "\n"
    if cours:
        paquets.append(cours)
    for i, p in enumerate(paquets):
        (sortie / f"sync_{i + 1}.luau").write_text(p, encoding="utf-8", newline="\n")
        print(f"sync_{i + 1}.luau : {len(p)} caractères, {p.count(chr(10))} lignes")
    print(len(blocs), "scripts ; en-tête à placer avant chaque paquet :", AIDE.name)


main()
