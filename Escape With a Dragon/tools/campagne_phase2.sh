#!/bin/bash
# Validation conditionnelle phase 1 : variantes économiques V1 à V7 (M7 = référence, 100 graines × 4 profils déjà faite).
# Variantes : 50 graines pour le profil « base », 25 pour les trois autres (temps de calcul : ~1 h 10 sur 8 cœurs).
cd "$(dirname "$0")/.."
export SIM_OUT=CAPTURES/phase2_preparation/economie/sim
mkdir -p "$SIM_OUT"
JOBS=()
for m in V1_toutes_tailles V2_force_adoucie V3_deux_dragons V4a_niveaux_x1_25 V4b_niveaux_x1_30 V5_niveaux_progressifs V6_combinee V7_combinee_rebirth; do
 for s in 1 26; do [ -f "$SIM_OUT/${m}_base_${s}_resume.csv" ] || JOBS+=("base $s $((s+24)) $m"); done
 for p in prudent occasionnel explorateur; do [ -f "$SIM_OUT/${m}_${p}_1_resume.csv" ] || JOBS+=("$p 1 25 $m"); done
done
echo "${#JOBS[@]} parties à lancer"
printf '%s\n' "${JOBS[@]}" | xargs -P 8 -L 1 sh -c 'lune run tools/analyse_cq_eco.luau $0 $1 $2 $3'
echo FIN $(date +%T)
