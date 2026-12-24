#!/usr/bin/env python3
"""Monta o GIF do fluxo do Celular V4 a partir dos quadros reais do Godot.

Entrada: _arquivo_local/relatorios_validacao/celular_v4/quadros/quadro_NNNN.png
         (gerados por `godot -s tests/capturar_celular_v4.gd`)
Saída:   _arquivo_local/relatorios_validacao/celular_v4/fluxo_celular_v4.gif

Uso: python3 tools/montar_gif_celular_v4.py [--ms 60]

Correção do Celular V4 (entrada real, tests/verificar_celular_v4_interacao.gd):
  python3 tools/montar_gif_celular_v4.py --entrada celular_v4_correcao/2x/quadros \\
      --saida celular_v4_correcao/fluxo_candidatura.gif --ms 33 --reduzir 2
`--entrada` e `--saida` são relativos a _arquivo_local/relatorios_validacao/.
`--reduzir 2` divide o tamanho por 2 com vizinho mais próximo (pixel art nítido).
"""
import argparse
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
BASE = RAIZ / "_arquivo_local" / "relatorios_validacao"
PASTA = BASE / "celular_v4"


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--ms", type=int, default=60)
    p.add_argument("--entrada", default="")
    p.add_argument("--saida", default="")
    p.add_argument("--reduzir", type=int, default=1)
    a = p.parse_args()
    pasta_quadros = BASE / a.entrada if a.entrada else PASTA / "quadros"
    quadros = sorted(pasta_quadros.glob("quadro_*.png"))
    if not quadros:
        print(f"sem quadros em {pasta_quadros}", file=sys.stderr)
        return 1
    imagens = []
    for q in quadros:
        im = Image.open(q).convert("RGB")
        if a.reduzir > 1:
            im = im.resize((im.width // a.reduzir, im.height // a.reduzir), Image.Resampling.NEAREST)
        imagens.append(im.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
    saida = BASE / a.saida if a.saida else PASTA / "fluxo_celular_v4.gif"
    saida.parent.mkdir(parents=True, exist_ok=True)
    duracoes = [a.ms] * len(imagens)
    duracoes[-1] = 1500
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=duracoes, loop=0, disposal=1)
    print(f"{saida.relative_to(RAIZ)}: {len(imagens)} quadros")
    return 0


if __name__ == "__main__":
    sys.exit(main())
