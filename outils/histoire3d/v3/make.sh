#!/bin/bash
# usage: make.sh N out.mp4
set -e; N=$1; OUT=$2; D=../s$N; cd "$(dirname "$0")"
F=$(python3 -c "import json;print(round(json.load(open('$D/spec.json'))['dur']*30))"); q=$((F/4+1))
[ -z "$SKIP" ] && for k in 0 1 2 3; do a=$((k*q)); b=$(((k+1)*q)); [ $b -gt $F ] && b=$F; S=$N node render.mjs video $D/part$k.mp4 $a $b > $D/log$k.txt 2>&1 & done; wait
grep -h "ERR" $D/log*.txt | head -5 || true
printf "file 'part0.mp4'\nfile 'part1.mp4'\nfile 'part2.mp4'\nfile 'part3.mp4'\n" > $D/list.txt
DUR=$(python3 -c "import json;print(json.load(open('$D/spec.json'))['dur'])")
ffmpeg -y -loglevel error -stream_loop -1 -i /tmp/claude-0/s/047975074569/scratchpad/aud/music.mp3 -t $DUR -af "afade=t=in:d=0.3,afade=t=out:st=$(python3 -c "print($DUR-1.5)"):d=1.5" $D/music.wav
ffmpeg -y -loglevel error -i $D/voice.wav -i $D/music.wav -filter_complex "[0]aformat=channel_layouts=stereo,aresample=44100,asplit[v1][v2];[1]aresample=44100,volume=1.3[m];[m][v1]sidechaincompress=threshold=0.15:ratio=1.6:attack=20:release=300[d];[v2][d]amix=inputs=2:normalize=0,acompressor=threshold=-24dB:ratio=1.6:attack=5:release=150:makeup=1,alimiter=limit=0.89,loudnorm=I=-14:TP=-1[a]" -map "[a]" -ar 44100 $D/mix.wav
ffmpeg -y -loglevel error -f concat -safe 0 -i $D/list.txt -i $D/mix.wav -map 0:v -map 1:a -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart $OUT
ffprobe -v error -show_entries format=duration -of csv=p=0 $OUT
