#!/usr/bin/env python3
"""Monta o GIF da HUD temporal a partir dos PNG de captura."""
from pathlib import Path
from PIL import Image

PASTA = Path("_arquivo_local/relatorios_validacao/hud_relogio")
QUADROS = [
    "hud-1x.png",
    "rapido-1x.png",
    "muito-rapido-1x.png",
    "pausa-1x.png",
    "retomada-1x.png",
]


def main() -> None:
    imagens = []
    for nome in QUADROS:
        caminho = PASTA / nome
        if not caminho.exists():
            raise SystemExit("faltou %s" % caminho)
        imagens.append(Image.open(caminho).convert("P", palette=Image.ADAPTIVE))
    saida = PASTA / "hud-relogio.gif"
    imagens[0].save(saida, save_all=True, append_images=imagens[1:], duration=700, loop=0)
    print(saida)


if __name__ == "__main__":
    main()
