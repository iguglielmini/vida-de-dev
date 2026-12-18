"""Valida PNGs do paper doll. Não altera arte e não recorta pintura."""

import json
import sys
from collections import Counter
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[1] / "assets/art/personagem/paper"
MANIFESTO = json.loads((RAIZ / "prova.json").read_text())


def validar(caminho: Path) -> list[str]:
	erros = []
	im = Image.open(caminho)
	if im.size != (int(MANIFESTO["largura"]), int(MANIFESTO["altura"])):
		erros.append(f"tamanho {im.size}")
	if im.mode != "RGBA":
		erros.append(f"modo {im.mode}")
		return erros
	alfa = Counter(px[3] for px in im.getdata())
	ruins = [valor for valor in alfa if valor not in (0, 255)]
	if ruins:
		erros.append(f"alpha intermediário {ruins[:4]}")
	cores = {px[:3] for px in im.getdata() if px[3] == 255}
	if len(cores) > 48:
		erros.append(f"paleta com {len(cores)} cores opacas")
	isolado = 0
	px = im.load()
	for y in range(im.height):
		for x in range(im.width):
			if px[x, y][3] == 0:
				continue
			vizinho = False
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
				nx, ny = x + dx, y + dy
				if 0 <= nx < im.width and 0 <= ny < im.height and px[nx, ny][3] == 255:
					vizinho = True
					break
			if not vizinho:
				isolado += 1
	if isolado:
		erros.append(f"{isolado} pixels isolados")
	return erros


def validar_mapa(cor: Path, mapa: Path) -> list[str]:
	erros = validar(mapa)
	imagem = Image.open(cor)
	mascara = Image.open(mapa)
	if imagem.size != mascara.size:
		erros.append(f"tamanho {mascara.size} diferente de {imagem.size}")
		return erros
	if mascara.mode != "RGBA":
		return erros
	pixels = list(zip(imagem.getdata(), mascara.getdata()))
	if any(a[3] != b[3] for a, b in pixels):
		erros.append("alpha diferente do PNG")
	tons = {px[1] for _cor, px in pixels if px[3] == 255}
	fora = sorted(tom for tom in tons if tom not in (0, 64, 96, 128, 144))
	if fora:
		erros.append(f"G fora do contrato {fora[:6]}")
	if any(px[0] != 0 or px[2] != 0 for _cor, px in pixels if px[3] == 255):
		erros.append("R ou B diferente de zero")
	return erros


def main() -> int:
	largura = int(MANIFESTO["largura"])
	altura = int(MANIFESTO["altura"])
	faltam = []
	ruins = []
	vistos = {}
	for relativo in MANIFESTO["obrigatorios"]:
		caminho = RAIZ / relativo
		if not caminho.exists():
			faltam.append(relativo)
			continue
		chave = caminho.read_bytes()
		if chave in vistos:
			ruins.append(f"{relativo} repete {vistos[chave]}")
		vistos[chave] = relativo
		for erro in validar(caminho):
			ruins.append(f"{relativo}: {erro}")
		mapa = caminho.with_name(caminho.stem + "_mapa.png")
		if mapa.exists():
			for erro in validar_mapa(caminho, mapa):
				ruins.append(f"{mapa.name}: {erro}")
	template = RAIZ / "template_medio.png"
	if not template.exists():
		ruins.append("template_medio.png ausente")
	else:
		im = Image.open(template)
		if im.size != (largura, altura) or im.mode != "RGBA":
			ruins.append(f"template {im.size} {im.mode}")
	print(f"canvas {largura}x{altura}")
	print(f"obrigatórios presentes: {len(MANIFESTO['obrigatorios']) - len(faltam)}/{len(MANIFESTO['obrigatorios'])}")
	for item in faltam:
		print(f"ausente {item}")
	for item in MANIFESTO.get("preparados", []):
		caminho = RAIZ / item
		estado = "presente" if caminho.exists() else "sem arquivo"
		print(f"preparado {estado} {item}")
	colecao = RAIZ / "colecao_aprovada"
	vistos_colecao = 0
	if colecao.exists():
		for caminho in sorted(colecao.rglob("*.png")):
			if caminho.name.endswith("_mapa.png"):
				continue
			vistos_colecao += 1
			relativo = str(caminho.relative_to(RAIZ))
			for erro in validar(caminho):
				ruins.append(f"{relativo}: {erro}")
			mapa = caminho.with_name(caminho.stem + "_mapa.png")
			if mapa.exists():
				for erro in validar_mapa(caminho, mapa):
					ruins.append(f"{relativo} mapa: {erro}")
		print(f"coleção aprovada: {vistos_colecao} sprites")
	for item in ruins:
		print(f"erro {item}")
	return 1 if ruins else 0


if __name__ == "__main__":
	sys.exit(main())
