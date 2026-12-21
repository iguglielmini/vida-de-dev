#!/usr/bin/env python3
"""Monta os GIFs da introdução a partir dos quadros reais do Godot.

Entrada: _arquivo_local/relatorios_validacao/introducao/<caso>/quadro_NNNN.png
         (gerados por `godot -s tests/capturar_introducao.gd`)
Saída:   _arquivo_local/relatorios_validacao/introducao/<caso>.gif

Uso: python3 tools/montar_gif_introducao.py [--ms 50] [--largura 844]
"""
import argparse
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
PASTA = RAIZ / "_arquivo_local" / "relatorios_validacao" / "introducao"


def montar(caso: Path, ms: int, largura: int) -> Path | None:
    quadros = sorted(caso.glob("quadro_*.png"))
    if not quadros:
        return None
    imagens = []
    for q in quadros:
        img = Image.open(q).convert("RGB")
        if img.width != largura:
            alt = round(img.height * largura / img.width)
            img = img.resize((largura, alt), Image.NEAREST)
        imagens.append(img.quantize(colors=255, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE))
    saida = caso.with_suffix(".gif")
    duracoes = [ms] * len(imagens)
    duracoes[-1] = 1500
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=duracoes, loop=0, disposal=1)
    return saida


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--ms", type=int, default=50)
    p.add_argument("--largura", type=int, default=844)
    a = p.parse_args()
    if not PASTA.exists():
        print("sem quadros: rode godot -s tests/capturar_introducao.gd", file=sys.stderr)
        return 1
    feitos = 0
    for caso in sorted(d for d in PASTA.iterdir() if d.is_dir()):
        gif = montar(caso, a.ms, a.largura)
        if gif:
            feitos += 1
            print(f"{gif.relative_to(RAIZ)}: {len(list(caso.glob('quadro_*.png')))} quadros")
    return 0 if feitos else 1


if __name__ == "__main__":
    sys.exit(main())
