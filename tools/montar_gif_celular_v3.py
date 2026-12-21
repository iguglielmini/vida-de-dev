#!/usr/bin/env python3
"""Monta o GIF do Celular V3 a partir dos quadros reais capturados no Godot.

    godot -s tests/capturar_celular_v3.gd
    python3 tools/montar_gif_celular_v3.py
"""
from pathlib import Path
from PIL import Image

R = Path(__file__).resolve().parents[1]
BASE = R / "_arquivo_local/relatorios_validacao/celular_v3"
QUADROS = BASE / "gif_quadros"
ORDEM = ["abrir", "linkadao", "detalhe", "banco", "fechar"]


def main() -> None:
	quadros = []
	for seq in ORDEM:
		quadros += [Image.open(p).convert("RGB") for p in sorted((QUADROS / seq).glob("*.png"))]
	if not quadros:
		print("sem quadros em", QUADROS)
		return
	saida = BASE / "celular-v3-abrir-linkadao-banco-fechar.gif"
	quadros[0].save(saida, save_all=True, append_images=quadros[1:], duration=70, loop=0)
	print("GIF", saida, "quadros", len(quadros))


if __name__ == "__main__":
	main()
