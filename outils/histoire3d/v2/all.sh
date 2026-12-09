#!/bin/bash
cd "$(dirname "$0")"
for n in 1 2 3 4 5; do
  ./make.sh $n ../s$n/final.mp4 > ../s$n/make.log 2>&1
  python3 ../py/qc.py ../s$n/final.mp4 ../s$n/spec.json > ../s$n/qc.json 2>&1
  echo "done $n" >> ../all.log
done
