#!/usr/bin/env bash
# filmer.sh <fenêtre> <nom> [secondes] : la fenêtre de Studio seule, sans son ni curseur, dans un fichier local
# <fenêtre> : MainWindowHandle du programme RobloxStudioBeta. Demander l'accord du propriétaire AVANT d'afficher Studio.
exec ffmpeg -hide_banner -loglevel warning -y -f lavfi -i "gfxcapture=hwnd=$1:capture_cursor=0:display_border=0:max_framerate=30" \
  -vf "hwdownload,format=bgra,format=yuv420p" -t "${3:-600}" -c:v h264_nvenc -preset p4 -rc vbr -cq 19 -b:v 0 -g 60 "$2.mkv" < /dev/null
