"""Affiche le code Luau (côté Client) qui cadre une prise du plan tools/visite/prises.luau.
Usage : python tools/visite/prise.py <id> [argument]   |   python tools/visite/prise.py liste   |   ... liberer"""
import os, sys
src = open(os.path.join(os.path.dirname(__file__), "prises.luau"), encoding="utf-8").read()
corps = src.replace("--!nocheck", "", 1).rsplit("return P", 1)[0]
cmd = sys.argv[1] if len(sys.argv) > 1 else "liste"
if cmd == "liste":
    appel = "return P.liste()"
elif cmd == "liberer":
    appel = "return P.liberer()"
else:
    arg = f'"{sys.argv[2]}"' if len(sys.argv) > 2 else "nil"
    appel = f'return P.cadrer("{cmd}", {arg})'
sys.stdout.reconfigure(encoding="utf-8")
print(corps + appel)
