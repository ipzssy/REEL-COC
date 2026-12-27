#!/bin/bash
# lots_aide.sh : tranches en retard reprises par une machine qui a fini (liste fixe ; SUB=nom de la machine, SID=sa session). Relançable : les tranches déjà poussées sont sautées.
cd "$(dirname "$0")/.."
case "$SUB" in
  a08) JOB=6 SCRIPT=r2bl/ms.py bash transfer/setup7.sh ms aa2:1-48 ab2:1-29 || exit 1; exec env JOB=6 SCRIPT=r2bl/vg.py bash transfer/setup7.sh ia ic3:1-22 ic2:1-29 ic1:1-34;;
  *) echo "rien pour $SUB"; exit 1;;
esac
