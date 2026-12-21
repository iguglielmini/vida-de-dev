#!/usr/bin/env python3
"""Confere os WAV integrados do jogo. Não altera arquivo. Recusa o clique Mellau."""

from __future__ import annotations

import sys
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
AUDIO = RAIZ / "assets" / "audio"

ESPERADOS = {
	"digitacao/tecla_1.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"digitacao/tecla_2.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"digitacao/tecla_3.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"digitacao/tecla_4.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"digitacao/espaco.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"ui/clique.wav": {"canais": 1, "taxa": 44100, "min_s": 0.03, "max_s": 0.12},
	"ui/erro.wav": {"canais": 2, "taxa": 44100, "min_s": 1.5, "max_s": 2.5},
	"musica/titulo.wav": {"canais": 2, "taxa": 44100, "min_s": 15.0, "max_s": 17.0},
	"celular/vibracao.wav": {"canais": 2, "taxa": 44100, "min_s": 1.2, "max_s": 1.5},
	"trabalho/bug.wav": {"canais": 1, "taxa": 44100, "min_s": 0.3, "max_s": 0.5},
	"trabalho/escritorio.wav": {"canais": 1, "taxa": 22050, "min_s": 110.0, "max_s": 130.0},
}


def main() -> int:
	falhas = 0
	for relativo, regra in ESPERADOS.items():
		caminho = AUDIO / relativo
		if not caminho.is_file():
			print("ausente:", caminho)
			falhas += 1
			continue
		with wave.open(str(caminho), "r") as wav:
			if wav.getnchannels() != regra["canais"]:
				print(relativo, "canais", wav.getnchannels())
				falhas += 1
			if wav.getsampwidth() != 2:
				print(relativo, "precisa ser 16 bits")
				falhas += 1
			if wav.getframerate() != regra["taxa"]:
				print(relativo, "taxa", wav.getframerate())
				falhas += 1
			duracao = wav.getnframes() / float(wav.getframerate())
			if duracao < regra["min_s"] or duracao > regra["max_s"]:
				print(relativo, "duração", round(duracao, 3))
				falhas += 1
	proibidos = list(AUDIO.rglob("*mellau*")) + list(AUDIO.rglob("*button-click-1*"))
	if proibidos:
		print("clique NC não pode entrar no jogo:", ", ".join(str(p) for p in proibidos))
		falhas += 1
	if falhas:
		print(falhas, "falhas")
		return 1
	print(len(ESPERADOS), "WAVs, saída 0")
	return 0


if __name__ == "__main__":
	sys.exit(main())
