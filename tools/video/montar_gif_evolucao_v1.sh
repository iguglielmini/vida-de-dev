#!/usr/bin/env bash
# GIF do fluxo Evolução V1 a partir da gravação do Movie Maker (precisa de ffmpeg).
set -euo pipefail
cd "$(dirname "$0")/../.."
P=_arquivo_local/relatorios_validacao/evolucao_v1
[ -f "$P/fluxo.avi" ] || { echo "falta $P/fluxo.avi"; exit 1; }
ffmpeg -y -v error -i "$P/fluxo.avi" -vf "fps=15,scale=844:-1:flags=neighbor,palettegen=stats_mode=diff" "$P/paleta.png"
ffmpeg -y -v error -i "$P/fluxo.avi" -i "$P/paleta.png" -lavfi "fps=15,scale=844:-1:flags=neighbor[x];[x][1:v]paletteuse=dither=none" "$P/tmp_fluxo.gif"
mv "$P/tmp_fluxo.gif" "$P/fluxo_evolucao_v1.gif"
ls -la "$P/fluxo_evolucao_v1.gif"
