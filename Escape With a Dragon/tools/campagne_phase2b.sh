#!/bin/bash
# Préparation phase 2, deuxième campagne : 8 configurations P2_* × 4 profils × 100 graines (paquets de 25).
# À lancer Studio FERMÉ (la première campagne a fait planter Studio par manque de mémoire).
cd "$(dirname "$0")/.."
export SIM_OUT=CAPTURES/phase2_preparation/economie/sim2
mkdir -p "$SIM_OUT"
JOBS=()
for p in ${PROFILS:-base occasionnel prudent explorateur}; do
 for m in ${SEULES:-P2_R0_M7 P2_A_V123 P2_B_V123_rb_plein P2_C_V123_rb_reduit P2_D_V123_rb_minimal P2_E_V123_rb_reduit_etoiles2 P2_F_V123_niveaux_20 P2_G_V123_niveaux_composes}; do
  for s in 1 26 51 76; do [ -f "$SIM_OUT/${m}_${p}_${s}_resume.csv" ] || JOBS+=("$p $s $((s+24)) $m"); done
 done
done
echo "${#JOBS[@]} paquets"
printf '%s\n' "${JOBS[@]}" | xargs -P ${PARALLELE:-7} -L 1 sh -c 'lune run tools/analyse_cq_eco.luau $0 $1 $2 $3'
echo FIN $(date +%T)
