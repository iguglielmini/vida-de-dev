#!/usr/bin/env python3
"""Copia e prepara os áudios autorizados de Documents/trilha-sonora.

Não baixa nada. Recusa o clique Mellau (CC BY-NC). Fatia a digitação e
um pulso da vibração. Converte 24 bits para 16 bits PCM.

Uso:
  python3 tools/importar_audio_freesound.py
  python3 tools/importar_audio_freesound.py /caminho/da/pasta
"""

from __future__ import annotations

import math
import struct
import sys
import wave
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[1]
ORIGEM_PADRAO = Path.home() / "Documents" / "trilha-sonora"
DESTINO = RAIZ / "assets" / "audio"

ARQUIVOS = {
	"teclado": "744993__aalorv__keyboard-typing-yellow-switches.wav",
	"musica": "691654__guillermochicasonido__videogame-title-screen-music.wav",
	"vibracao": "256160__mrauralization__cell-phone-vibration-long-pulses.wav",
	"erro": "372201__original_sound__error-bleep-5.mp3",
	"bug": "35640__sandyrb__bug-04.wav",
	"escritorio": "876329__smkoski02__people_talking_event_2.wav",
}


def _ler_wav(caminho: Path) -> tuple[int, int, list[float]]:
	with wave.open(str(caminho), "r") as wav:
		canais = wav.getnchannels()
		taxa = wav.getframerate()
		largura = wav.getsampwidth()
		n = wav.getnframes()
		bruto = wav.readframes(n)
	amostras: list[float] = []
	if largura == 2:
		vals = struct.unpack("<" + "h" * (len(bruto) // 2), bruto)
		amostras = [v / 32768.0 for v in vals]
	elif largura == 3:
		for i in range(0, len(bruto), 3):
			v = int.from_bytes(bruto[i : i + 3], "little", signed=True)
			amostras.append(v / 8388608.0)
	else:
		raise SystemExit(f"{caminho.name}: largura {largura} não suportada")
	if canais == 2:
		mono_ou_stereo = amostras
	elif canais == 1:
		mono_ou_stereo = amostras
	else:
		raise SystemExit(f"{caminho.name}: {canais} canais")
	return taxa, canais, mono_ou_stereo


def _escrever_wav(caminho: Path, taxa: int, canais: int, amostras: list[float]) -> None:
	caminho.parent.mkdir(parents=True, exist_ok=True)
	pcm = bytearray()
	for v in amostras:
		s = max(-1.0, min(1.0, v))
		pcm += struct.pack("<h", int(s * 32767.0))
	with wave.open(str(caminho), "w") as wav:
		wav.setnchannels(canais)
		wav.setsampwidth(2)
		wav.setframerate(taxa)
		wav.writeframes(bytes(pcm))


def _mono(amostras: list[float], canais: int) -> list[float]:
	if canais == 1:
		return amostras
	return [(amostras[i] + amostras[i + 1]) * 0.5 for i in range(0, len(amostras), 2)]


def _fatiar_teclas(origem: Path) -> None:
	taxa, canais, amostras = _ler_wav(origem)
	mono = _mono(amostras, canais)
	janela = max(1, int(taxa * 0.012))
	rms: list[float] = []
	pico = max((abs(x) for x in mono), default=1.0) or 1.0
	for i in range(0, len(mono), janela):
		bloco = mono[i : i + janela]
		rms.append(math.sqrt(sum(x * x for x in bloco) / len(bloco)) / pico)
	limiar = 0.09
	onsets: list[int] = []
	armado = True
	for i, v in enumerate(rms):
		if armado and v >= limiar:
			onsets.append(i * janela)
			armado = False
		elif v < limiar * 0.4:
			armado = True
	dur = int(taxa * 0.085)
	pre = int(taxa * 0.008)
	fatias: list[list[float]] = []
	for inicio in onsets:
		a = max(0, inicio - pre)
		b = min(len(mono), a + dur)
		fatia = mono[a:b]
		if len(fatia) < int(taxa * 0.03):
			continue
		energia = math.sqrt(sum(x * x for x in fatia) / len(fatia))
		if energia < 0.02:
			continue
		fatias.append(fatia)
		if len(fatias) >= 8:
			break
	if len(fatias) < 4:
		raise SystemExit("digitação: poucas teclas isoladas no WAV")
	pasta = DESTINO / "digitacao"
	for i, fatia in enumerate(fatias[:4], start=1):
		_escrever_wav(pasta / f"tecla_{i}.wav", taxa, 1, fatia)
	# Espaço: a fatia mais grave (menor cruzamento por zero relativo).
	melhor = fatias[0]
	melhor_zc = 1e9
	for fatia in fatias:
		zc = 0
		for i in range(1, len(fatia)):
			if fatia[i - 1] == 0:
				continue
			if (fatia[i - 1] < 0) != (fatia[i] < 0):
				zc += 1
		if zc < melhor_zc:
			melhor_zc = zc
			melhor = fatia
	_escrever_wav(pasta / "espaco.wav", taxa, 1, melhor)
	_escrever_wav(DESTINO / "ui" / "clique.wav", taxa, 1, fatias[1] if len(fatias) > 1 else fatias[0])


def _converter_wav(origem: Path, destino: Path, canais_saida: int | None = None, taxa_saida: int | None = None) -> None:
	taxa, canais, amostras = _ler_wav(origem)
	if canais_saida == 1 and canais == 2:
		amostras = _mono(amostras, 2)
		canais = 1
	if taxa_saida and taxa_saida != taxa:
		razao = taxa / float(taxa_saida)
		n = int(len(amostras) / canais / razao)
		novo: list[float] = []
		for i in range(n):
			src = int(i * razao) * canais
			for c in range(canais):
				novo.append(amostras[min(src + c, len(amostras) - 1)])
		amostras = novo
		taxa = taxa_saida
	_escrever_wav(destino, taxa, canais, amostras)


def _normalizar(amostras: list[float], pico_alvo: float = 0.75) -> list[float]:
	pico = max((abs(x) for x in amostras), default=0.0)
	if pico <= 0.0:
		return amostras
	ganho = pico_alvo / pico
	return [x * ganho for x in amostras]


def _fatiar_vibracao(origem: Path) -> None:
	taxa, canais, amostras = _ler_wav(origem)
	# Primeiro pulso longo: ~0.0 a 1.35 s. O original é baixo; sobe o pico.
	fim = int(taxa * 1.35) * canais
	_escrever_wav(DESTINO / "celular" / "vibracao.wav", taxa, canais, _normalizar(amostras[:fim]))


def _converter_mp3(origem: Path, destino: Path) -> None:
	# macOS afconvert lê MP3 e grava WAV PCM 16 bits.
	import subprocess

	destino.parent.mkdir(parents=True, exist_ok=True)
	subprocess.check_call(
		["afconvert", "-f", "WAVE", "-d", "LEI16", str(origem), str(destino)]
	)


def main() -> int:
	origem = Path(sys.argv[1]) if len(sys.argv) > 1 else ORIGEM_PADRAO
	if not origem.is_dir():
		print("pasta ausente:", origem)
		return 1
	faltando = [nome for nome in ARQUIVOS.values() if not (origem / nome).is_file()]
	if faltando:
		print("arquivos ausentes:", ", ".join(faltando))
		return 1
	_fatiar_teclas(origem / ARQUIVOS["teclado"])
	_converter_wav(origem / ARQUIVOS["musica"], DESTINO / "musica" / "titulo.wav")
	_fatiar_vibracao(origem / ARQUIVOS["vibracao"])
	_converter_mp3(origem / ARQUIVOS["erro"], DESTINO / "ui" / "erro.wav")
	_converter_wav(origem / ARQUIVOS["bug"], DESTINO / "trabalho" / "bug.wav")
	_converter_wav(
		origem / ARQUIVOS["escritorio"],
		DESTINO / "trabalho" / "escritorio.wav",
		canais_saida=1,
		taxa_saida=22050,
	)
	_pcm_nos_imports()
	print("áudio importado em", DESTINO)
	return 0


def _pcm_nos_imports() -> None:
	for caminho in DESTINO.rglob("*.wav.import"):
		texto = caminho.read_text()
		novo = texto.replace("compress/mode=2", "compress/mode=0")
		if novo != texto:
			caminho.write_text(novo)


if __name__ == "__main__":
	sys.exit(main())
