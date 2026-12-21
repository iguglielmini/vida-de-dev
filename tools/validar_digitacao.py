#!/usr/bin/env python3
"""Confere os WAV da digitação do terminal. Não altera arquivo."""

from __future__ import annotations

import sys
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
PASTA = RAIZ / "assets" / "audio" / "digitacao"
ESPERADOS = ["tecla_1.wav", "tecla_2.wav", "tecla_3.wav", "tecla_4.wav", "espaco.wav"]


def main() -> int:
	falhas = 0
	for nome in ESPERADOS:
		caminho = PASTA / nome
		if not caminho.is_file():
			print("ausente:", caminho)
			falhas += 1
			continue
		with wave.open(str(caminho), "r") as wav:
			if wav.getnchannels() != 1:
				print(nome, "precisa ser mono")
				falhas += 1
			if wav.getsampwidth() != 2:
				print(nome, "precisa ser 16 bits")
				falhas += 1
			if wav.getframerate() != 44100:
				print(nome, "precisa ser 44100 Hz")
				falhas += 1
			n = wav.getnframes()
			if n < 800 or n > 5300:
				print(nome, "duração fora do clique curto:", n)
				falhas += 1
	if falhas:
		print(falhas, "falhas")
		return 1
	print(len(ESPERADOS), "WAVs, saída 0")
	return 0


if __name__ == "__main__":
	sys.exit(main())
