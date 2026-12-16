"""Calcul reproductible des coûts, conditions et bonus des 12 stades de Rebirth (PRÉPARATION, 2026-12-16).

Reprend EXACTEMENT les formules actives du jeu (F4) :
  - coût de la Renaissance r+1 quand on en a fait r : 25 000 × Π_{i<r} (1,15 + 5,85 × 0,76^i)
    (GameConfig.Rebirth : BaseCost 25 000, CostGrowth 7, MinCostGrowth 1,15, CostGrowthDecay 0,76 ;
     Economy.rebirthCost, ECONOMY.md) ;
  - emplacements exigés : min(21, 6 + 2 r) ;
  - multiplicateur de vente permanent : 1 + 0,5 × r.
Les bonus de stade PROPOSÉS (README §2) sont ajoutés pour montrer leur poids réel à côté du multiplicateur.
Aucune valeur du jeu n'est modifiée. Usage : python PREPARATION/REBIRTH_VORTEX/calcul_stades.py
"""
import json
from pathlib import Path

BASE, G0, GMIN, DECAY = 25_000, 7.0, 1.15, 0.76
SLOTS_BASE, SLOTS_PER, SLOTS_MAX = 6, 2, 21
MULT_PER = 0.5

# Bonus PROPOSÉS par stade (stade n = état après la n-ième Renaissance)
INCUB = {4, 8}  # +1 couveuse (base 3)
LIZ = {3, 6, 9}  # +1 lézard actif
VOL = {5, 10}  # +1 % de vitesse de vol des dragons
INCUB_BASE = 3


def cout(r: int) -> float:
    """Prix de la Renaissance suivante quand on en a déjà fait r (formule du jeu)."""
    c = BASE
    for i in range(r):
        c *= GMIN + (G0 - GMIN) * DECAY**i
    return c


def court(x: float) -> str:
    for s, u in ((1e12, " T"), (1e9, " B"), (1e6, " M"), (1e3, " k")):
        if x >= s:
            return f"{x / s:.3g}{u}".replace(".", ",")
    return f"{x:.0f}"


def main() -> None:
    import sys
    sys.stdout.reconfigure(encoding="utf-8")
    lignes = []
    print("| Stade | Renaissance n° | Coût (formule F4) | Palier ×  | Emplacements exigés | Multiplicateur après | Gain relatif du multiplicateur | Couveuses | Lézards actifs en + | Vol + % |")
    print("|---|---|---|---|---|---|---|---|---|---|")
    for n in range(1, 13):
        r = n - 1  # Renaissances déjà faites avant ce stade
        c = cout(r)
        palier = c / cout(r - 1) if r >= 1 else float("nan")
        slots = min(SLOTS_MAX, SLOTS_BASE + SLOTS_PER * r)
        m_av, m_ap = 1 + MULT_PER * r, 1 + MULT_PER * n
        gain = m_ap / m_av - 1
        incub = INCUB_BASE + sum(1 for k in INCUB if n >= k)
        liz = sum(1 for k in LIZ if n >= k)
        vol = sum(1 for k in VOL if n >= k)
        lignes.append(
            dict(stade=n, cout=c, palier=None if r == 0 else palier, emplacements=slots,
                 mult_avant=m_av, mult_apres=m_ap, gain_mult=gain, couveuses=incub, lezards_bonus=liz, vol_pct=vol)
        )
        pal = "—" if r == 0 else f"×{palier:.2f}".replace(".", ",")
        print(f"| {n} | {n} | {court(c)} | {pal} | {slots} | ×{m_ap:g} | +{gain * 100:.0f} % | {incub} | +{liz} | +{vol} % |".replace(".", ","))
    # Contrôles (assertions reproductibles)
    assert abs(cout(0) - 25_000) < 1e-6 and abs(cout(1) - 175_000) < 1e-6, "1re et 2e Renaissance = 25 000 / 175 000 (ECONOMY.md)"
    assert abs(cout(2) / 979_000 - 1) < 0.01, "3e Renaissance ≈ 979 k (ECONOMY.md)"
    assert min(SLOTS_MAX, SLOTS_BASE + SLOTS_PER * 11) == 21
    # Poids des bonus de stade comparés au multiplicateur : la vitesse de vol +2 % au plus contre ×7 de multiplicateur
    print("\nContrôles : coûts identiques à ECONOMY.md (25 000 / 175 000 / ≈979 k) ; plafond d'emplacements 21 atteint au stade 9.")
    print("Poids maximal des bonus de stade : +2 % de vitesse de vol, +2 couveuses, +3 lézards actifs (effets bornés, non multiplicatifs).")
    Path(__file__).with_name("calcul_stades.json").write_text(json.dumps(lignes, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()
