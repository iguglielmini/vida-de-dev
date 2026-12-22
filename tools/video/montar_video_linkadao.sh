#!/usr/bin/env bash
# Monta os vídeos do Linkadão a partir da gravação do Movie Maker do Godot.
#   entrada: _arquivo_local/video_linkadao/bruto.avi
#   saída:   linkadao_largo.mp4 (tela do jogo) e linkadao_quadrado.mp4 (1080×1080, feed do LinkedIn)
set -euo pipefail
cd "$(dirname "$0")/../.."
PASTA=_arquivo_local/video_linkadao
BRUTO=$PASTA/bruto.avi
FONTE=assets/fonts/VT323-Regular.ttf
[ -f "$BRUTO" ] || { echo "falta $BRUTO"; exit 1; }
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$BRUTO")
FIM=$(python3 -c "print(max(0.0, $DUR - 0.6))")
TEM_AUDIO=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$BRUTO" | head -1)
AUDIO=(-an)
if [ -n "$TEM_AUDIO" ]; then
  AUDIO=(-c:a aac -b:a 160k -af "afade=t=in:d=0.5,afade=t=out:st=$FIM:d=0.6")
fi
printf 'VIDA DE DEV' > $PASTA/t1.txt
printf 'um simulador satírico da carreira dev' > $PASTA/t2.txt
printf 'No Linkadão, cada vaga mostra o lado bom...' > $PASTA/t3.txt
printf 'e o lado B.' > $PASTA/t4.txt

ffmpeg -y -v error -i "$BRUTO" \
  -vf "fps=30,fade=t=in:d=0.5,fade=t=out:st=$FIM:d=0.6,format=yuv420p" \
  -c:v libx264 -crf 18 -preset veryfast -pix_fmt yuv420p -movflags +faststart "${AUDIO[@]}" \
  $PASTA/tmp_largo.mp4 && mv $PASTA/tmp_largo.mp4 $PASTA/linkadao_largo.mp4

ffmpeg -y -v error -i "$BRUTO" -filter_complex "\
[0:v]fps=30,scale=1080:-2:flags=lanczos,pad=1080:1080:0:(oh-ih)/2+20:color=0x0C1426,\
drawtext=fontfile=$FONTE:textfile=$PASTA/t1.txt:expansion=none:fontsize=84:fontcolor=0xF8BC45:x=(w-tw)/2:y=96,\
drawtext=fontfile=$FONTE:textfile=$PASTA/t2.txt:expansion=none:fontsize=40:fontcolor=0xF4E4BE:x=(w-tw)/2:y=186,\
drawtext=fontfile=$FONTE:textfile=$PASTA/t3.txt:expansion=none:fontsize=44:fontcolor=0xF4E4BE:x=(w-tw)/2:y=850,\
drawtext=fontfile=$FONTE:textfile=$PASTA/t4.txt:expansion=none:fontsize=52:fontcolor=0xF27F99:x=(w-tw)/2:y=910,\
fade=t=in:d=0.5,fade=t=out:st=$FIM:d=0.6,format=yuv420p[v]" \
  -map "[v]" $( [ -n "$TEM_AUDIO" ] && echo "-map 0:a" ) \
  -c:v libx264 -crf 18 -preset veryfast -pix_fmt yuv420p -movflags +faststart "${AUDIO[@]}" \
  $PASTA/tmp_quadrado.mp4 && mv $PASTA/tmp_quadrado.mp4 $PASTA/linkadao_quadrado.mp4

ls -la $PASTA/*.mp4
