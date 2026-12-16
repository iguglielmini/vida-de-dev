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


LEGENDAS = {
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


def ancoras_do(sexo: str) -> dict:
	pontos = {nome: [int(p[0]), int(p[1])] for nome, p in MANIFESTO["ancora_base"].items()}
	for nome, ponto in MANIFESTO.get("por_sexo", {}).get(sexo, {}).items():
		pontos[nome] = [int(ponto[0]), int(ponto[1])]
	centro = int(pontos["pes"][0])
	ombro = int(MANIFESTO["ombro_do_corpo"]["medio"])
	if sexo == "f":
		ombro -= 2
	y = int(MANIFESTO["ancora_base"]["ombro_esquerdo"][1])
	pontos["ombro_esquerdo"] = [centro - ombro, y]
	pontos["ombro_direito"] = [centro + ombro, y]
	return pontos


def desenhar(sexo: str, regioes: tuple, nome: str) -> None:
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
	desenho.rectangle((0, 0, w - 1, h - 1), outline=ANCORA)
	for chave in regioes:
		caixa = MANIFESTO["regioes"][chave]
		desenho.rectangle((caixa[0], caixa[1], caixa[2], caixa[3]), outline=REGIAO)
	for chave, ponto in ancoras_do(sexo).items():
		x, y = ponto
		cor = PE if chave == "pes" else ANCORA
		for dx in range(-3, 4):
			if 0 <= x + dx < w:
				px[x + dx, y] = cor
		for dy in range(-3, 4):
			if 0 <= y + dy < h:
				px[x, y + dy] = cor
		lx, ly, texto = LEGENDAS[chave]
		desenho.text((lx, ly), texto, fill=TEXTO)
	destino = RAIZ / f"template_{nome}.png"
	im.save(destino)
	ampliado = im.resize((w * 4, h * 4), Image.NEAREST)
	destino_4x = RAIZ / f"template_{nome}_4x.png"
	ampliado.save(destino_4x)
	print(destino, im.size)
	print(destino_4x, ampliado.size)


def main() -> None:
	desenhar("m", ("cabeca_m", "tronco_m", "pernas"), "medio")
	desenhar("f", ("cabeca_f", "tronco_f", "pernas"), "feminino")


if __name__ == "__main__":
	main()
