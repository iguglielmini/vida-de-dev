#!/usr/bin/env python3
"""Gera os cliques originais da digitação do terminal.

Não baixa sample. Cada WAV é um transiente curto, mono, 22050 Hz, 16 bits.
Uso: python3 tools/gerar_digitacao.py
"""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
PASTA = RAIZ / "assets" / "audio" / "digitacao"
TAXA = 22050


def _envelope(i: int, n: int, ataque: int, queda: float) -> float:
	if i < ataque:
		return i / float(max(ataque, 1))
	t = (i - ataque) / float(TAXA)
	return math.exp(-t * queda)


def _amostra_tecla(semente: int, hz: float, duracao: float, ganho: float) -> list[int]:
	rng = random.Random(semente)
	n = int(TAXA * duracao)
	ataque = max(1, int(TAXA * 0.0015))
	saida: list[int] = []
	for i in range(n):
		t = i / float(TAXA)
		env = _envelope(i, n, ataque, 78.0)
		ruido = (rng.random() * 2.0 - 1.0) * 0.28
		corpo = math.sin(2.0 * math.pi * hz * t) * 0.42
		clique = math.sin(2.0 * math.pi * hz * 2.4 * t) * math.exp(-t * 160.0) * 0.55
		valor = (ruido + corpo + clique) * env * ganho
		valor = max(-1.0, min(1.0, valor))
		saida.append(int(valor * 32767.0))
	return saida


def _gravar(caminho: Path, amostras: list[int]) -> None:
	caminho.parent.mkdir(parents=True, exist_ok=True)
	with wave.open(str(caminho), "w") as wav:
		wav.setnchannels(1)
		wav.setsampwidth(2)
		wav.setframerate(TAXA)
		wav.writeframes(b"".join(struct.pack("<h", a) for a in amostras))


def main() -> None:
	pecas = [
		("tecla_1.wav", 11, 1680.0, 0.036, 0.72),
		("tecla_2.wav", 29, 1920.0, 0.034, 0.68),
		("tecla_3.wav", 47, 1540.0, 0.038, 0.70),
		("tecla_4.wav", 83, 2100.0, 0.032, 0.64),
		("espaco.wav", 101, 980.0, 0.042, 0.48),
	]
	for nome, semente, hz, duracao, ganho in pecas:
		_gravar(PASTA / nome, _amostra_tecla(semente, hz, duracao, ganho))
		print(PASTA / nome)


if __name__ == "__main__":
	main()
