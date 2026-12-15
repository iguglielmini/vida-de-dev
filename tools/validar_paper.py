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
	for item in ruins:
		print(f"erro {item}")
	return 1 if ruins else 0


if __name__ == "__main__":
	sys.exit(main())
