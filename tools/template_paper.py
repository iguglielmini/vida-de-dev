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
	regioes = MANIFESTO["regioes"]
	desenho.rectangle((0, 0, w - 1, h - 1), outline=ANCORA)
	for nome in ("cabeca_m", "tronco_m", "pernas"):
		caixa = regioes[nome]
		desenho.rectangle((caixa[0], caixa[1], caixa[2], caixa[3]), outline=REGIAO)
	legendas = {
		"cabeca": (2, 2, "cabeca"),
		"olho_esquerdo": (2, 12, "olho e"),
		"olho_direito": (84, 12, "olho d"),
		"nariz": (2, 40, "nariz"),
		"boca": (70, 40, "boca"),
		"pescoco": (2, 64, "pescoco"),
		"ombro_esquerdo": (2, 100, "omb e"),
		"ombro_direito": (90, 100, "omb d"),
		"quadril": (2, 168, "quadril"),
		"mao_esquerda": (2, 180, "mao e"),
		"mao_direita": (70, 180, "mao d"),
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
	ampliado = im.resize((w * 4, h * 4), Image.NEAREST)
	destino_4x = RAIZ / "template_medio_4x.png"
	ampliado.save(destino_4x)
	print(destino, im.size)
	print(destino_4x, ampliado.size)


if __name__ == "__main__":
	main()
