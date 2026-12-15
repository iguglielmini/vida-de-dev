"""Desenha o template de produção. Não é um personagem."""

import json
from pathlib import Path
from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1] / "assets/art/personagem/paper"
MANIFESTO = json.loads((RAIZ / "prova.json").read_text())

FUNDO = (20, 16, 32, 255)
GRADE = (42, 36, 58, 255)
REGIAO = (80, 210, 160, 255)
ANCORA = (255, 209, 102, 255)
PE = (255, 90, 110, 255)
TEXTO = (246, 241, 228, 255)


def main() -> None:
	w = int(MANIFESTO["largura"])
	h = int(MANIFESTO["altura"])
	im = Image.new("RGBA", (w, h), FUNDO)
	px = im.load()
	for x in range(0, w, 8):
		for y in range(h):
			px[x, y] = GRADE
	for y in range(0, h, 8):
		for x in range(w):
			px[x, y] = GRADE
	desenho = ImageDraw.Draw(im)
	cabeca = MANIFESTO["ancora_base"]["cabeca"]
	quadril = MANIFESTO["ancora_base"]["quadril"]
	pescoco = MANIFESTO["ancora_base"]["pescoco"]
	desenho.rectangle((0, 0, w - 1, h - 1), outline=ANCORA)
	desenho.rectangle((cabeca[0] - 16, cabeca[1] - 22, cabeca[0] + 16, cabeca[1] + 22), outline=REGIAO)
	desenho.rectangle((36, pescoco[1], 92, quadril[1]), outline=REGIAO)
	desenho.rectangle((48, quadril[1], 80, MANIFESTO["pes"][1]), outline=REGIAO)
	legendas = {
		"cabeca": (2, 2, "cabeca"),
		"olho_esquerdo": (2, 12, "olho e"),
		"olho_direito": (84, 12, "olho d"),
		"pescoco": (2, 76, "pescoco"),
		"ombro_esquerdo": (2, 118, "omb e"),
		"ombro_direito": (90, 118, "omb d"),
		"quadril": (2, 176, "quadril"),
		"mao_esquerda": (2, 188, "mao e"),
		"mao_direita": (70, 188, "mao d"),
		"pes": (72, 246, "pes"),
	}
	for nome, ponto in MANIFESTO["ancora_base"].items():
		x, y = int(ponto[0]), int(ponto[1])
		cor = PE if nome == "pes" else ANCORA
		for dx in range(-3, 4):
			if 0 <= x + dx < w:
				px[x + dx, y] = cor
		for dy in range(-3, 4):
			if 0 <= y + dy < h:
				px[x, y + dy] = cor
		lx, ly, texto = legendas[nome]
		desenho.text((lx, ly), texto, fill=TEXTO)
	destino = RAIZ / "template_medio.png"
	im.save(destino)
	print(destino, im.size)


if __name__ == "__main__":
	main()
