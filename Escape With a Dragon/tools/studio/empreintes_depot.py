"""Empreintes des scripts du dépôt, comparables à celles de Studio (tools/studio/empreintes_studio.luau).
python tools/studio/empreintes_depot.py            -> une empreinte par dossier + l'empreinte totale (fichiers actuels)
python tools/studio/empreintes_depot.py <commit>   -> idem pour un commit
python tools/studio/empreintes_depot.py --detail   -> une ligne par script
Même calcul des deux côtés : x = (x * 31 + octet) mod 1000000007, départ 7. Totaux égaux = Studio et GitHub identiques."""
import pathlib, subprocess, sys

RACINE = pathlib.Path(__file__).resolve().parents[2]
args = [a for a in sys.argv[1:] if not a.startswith("--")]
commit = args[0] if args else None


def h(b: bytes) -> int:
    x = 7
    for o in b:
        x = (x * 31 + o) % 1000000007
    return x


def nom(rel: str) -> str:
    p = rel.split("/")[1:]
    n = p[-1]
    for suf in (".server.luau", ".client.luau", ".luau"):
        if n.endswith(suf):
            n = n[: -len(suf)]
            break
    return ".".join(p[:-1] + [n])


if commit:
    liste = subprocess.run(["git", "ls-tree", "-r", "--name-only", commit, "--", "src"], cwd=RACINE, capture_output=True, check=True)
    fichiers = [f for f in liste.stdout.decode().split("\n") if f.endswith(".luau")]
    lire = lambda f: subprocess.run(["git", "show", f"{commit}:./{f}"], cwd=RACINE, capture_output=True, check=True).stdout
else:
    fichiers = [p.relative_to(RACINE).as_posix() for p in (RACINE / "src").rglob("*.luau")]
    lire = lambda f: (RACINE / f).read_bytes()

lignes = []
for f in fichiers:
    b = lire(f).replace(b"\r\n", b"\n")
    lignes.append((nom(f), len(b), h(b)))
lignes.sort(key=lambda l: l[0].encode())
if "--detail" in sys.argv:
    for l in lignes:
        print(*l, sep="\t")
dossiers = {}
for n, t, e in lignes:
    dossiers.setdefault(n.rsplit(".", 1)[0], []).append(f"{n}\t{t}\t{e}")
for d in sorted(dossiers, key=lambda s: s.encode()):
    print(d, len(dossiers[d]), h("\n".join(dossiers[d]).encode()), sep="\t")
print("TOTAL", len(lignes), h("\n".join(f"{n}\t{t}\t{e}" for n, t, e in lignes).encode()), sep="\t")
