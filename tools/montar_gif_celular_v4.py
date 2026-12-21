#!/usr/bin/env python3
"""Monta o GIF do fluxo do Celular V4 a partir dos quadros reais do Godot.

Entrada: _arquivo_local/relatorios_validacao/celular_v4/quadros/quadro_NNNN.png
         (gerados por `godot -s tests/capturar_celular_v4.gd`)
Saída:   _arquivo_local/relatorios_validacao/celular_v4/fluxo_celular_v4.gif

Uso: python3 tools/montar_gif_celular_v4.py [--ms 60]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
PASTA = RAIZ / "_arquivo_local" / "relatorios_validacao" / "celular_v4"


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--ms", type=int, default=60)
    a = p.parse_args()
    quadros = sorted((PASTA / "quadros").glob("quadro_*.png"))
    if not quadros:
        print("sem quadros: rode godot -s tests/capturar_celular_v4.gd", file=sys.stderr)
        return 1
    imagens = [Image.open(q).convert("RGB").quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE) for q in quadros]
    saida = PASTA / "fluxo_celular_v4.gif"
    duracoes = [a.ms] * len(imagens)
    duracoes[-1] = 1500
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=duracoes, loop=0, disposal=1)
    print(f"{saida.relative_to(RAIZ)}: {len(imagens)} quadros")
    return 0


if __name__ == "__main__":
    sys.exit(main())
