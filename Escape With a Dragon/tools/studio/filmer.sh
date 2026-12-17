#!/usr/bin/env bash
# Filme la fenêtre Studio de la place privée AVEC le son (mixage stéréo), sans la déplacer.
# Usage : tools/studio/filmer.sh <sortie.mp4> <secondes>   (en arrière-plan pendant que le jeu tourne)
# À n'utiliser qu'avec l'accord du propriétaire (Studio au premier plan, PC libre).
set -e
SORTIE="$1"; DUREE="${2:-60}"
ffmpeg -hide_banner -loglevel error -y \
  -filter_complex "gfxcapture=window_title=EWAD:max_framerate=30,hwdownload,format=bgra,scale=1280:-2,format=yuv420p[v]" \
  -f dshow -i "audio=Mixage stéréo (Realtek(R) Audio)" \
  -map "[v]" -map 0:a -t "$DUREE" -c:v libx264 -preset veryfast -crf 25 -c:a aac -b:a 128k "$SORTIE"
echo "filmé : $SORTIE"
