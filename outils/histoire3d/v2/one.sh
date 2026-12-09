#!/bin/bash
# usage: one.sh N  → rendu + étalonnage + QC
cd "$(dirname "$0")"; n=$1
./make.sh $n ../s$n/final.mp4 > ../s$n/make.log 2>&1 && python3 ../py/grade.py ../s$n/final.mp4 ../s$n/final_g.mp4 > ../s$n/grade.log 2>&1 && python3 ../py/qc.py ../s$n/final_g.mp4 ../s$n/spec.json > ../s$n/qc_g.json 2>&1; echo "fini $n $?" >> ../render.log
