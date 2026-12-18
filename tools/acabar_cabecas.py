"""Acaba as cabeças da referência no canvas do contrato, sem redimensionar.

A grade lógica é a da vida-de-dev-cabecas-previa.png (bloco de 12 px).
Cada pixel lógico vira um pixel do PNG. Não estica, não duplica coluna.
"""

import json
from collections import Counter
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[1]
REFERENCIA = RAIZ / "referencia/personagens/vida-de-dev-cabecas-previa.png"
DESTINO = RAIZ / "assets/art/personagem/paper/cabecas"
LARGURA = 128
ALTURA = 256
ESCALA = 12
ORIGEM = (-3, -11)

# Recortes medidos na grade alinhada. Inclusivos.
CORTES = {
	"m": (7, 16, 44, 67),
	"f": (104, 17, 141, 67),
}


def extrair() -> Image.Image:
	src = Image.open(REFERENCIA).convert("RGB")
	sp = src.load()
	sw, sh = src.size
	ox, oy = ORIGEM
	lw = (sw - ox) // ESCALA
	lh = (sh - oy) // ESCALA
	im = Image.new("RGB", (lw, lh), (184, 176, 184))
	ip = im.load()
	for ly in range(lh):
		for lx in range(lw):
			cols = []
			x0 = ox + lx * ESCALA
			y0 = oy + ly * ESCALA
			for y in range(y0 + 3, y0 + 9):
				for x in range(x0 + 3, x0 + 9):
					if 0 <= x < sw and 0 <= y < sh:
						cols.append(sp[x, y])
			if not cols:
				continue
			q = [((r // 8) * 8, (g // 8) * 8, (b // 8) * 8) for r, g, b in cols]
			ip[lx, ly] = Counter(q).most_common(1)[0][0]
	return im


def fundo(cor: tuple[int, int, int]) -> bool:
	r, g, b = cor
	if max(cor) - min(cor) > 28:
		return False
	return 150 <= r <= 210 and abs(r - g) < 22 and abs(g - b) < 22


def recortar(grade: Image.Image, caixa: tuple[int, int, int, int]) -> Image.Image:
	x0, y0, x1, y1 = caixa
	im = Image.new("RGBA", (x1 - x0 + 1, y1 - y0 + 1), (0, 0, 0, 0))
	gp = grade.load()
	ip = im.load()
	for y in range(im.height):
		for x in range(im.width):
			cor = gp[x0 + x, y0 + y]
			if not fundo(cor):
				ip[x, y] = (cor[0], cor[1], cor[2], 255)
	return im


def classe(cor: tuple[int, int, int], x: int, y: int, sexo: str, altura: int) -> str:
	r, g, b = cor
	if max(cor) < 52:
		return "contorno"
	faixa_olho = 18 <= y <= 28
	if faixa_olho and b > r + 8 and b > 80 and g > 60:
		return "olho"
	if faixa_olho and min(cor) > 176 and r > 180:
		return "olho"
	if 14 <= y <= 24 and r < 130 and g < 100 and b < 90 and r > b:
		return "sobrancelha"
	# Só a linha da boca. Pele do queixo e do pescoço continua recolorível.
	if altura - 20 <= y <= altura - 15 and 14 <= x <= 24 and max(cor) < 180 and g < 130:
		return "boca"
	if sexo == "f" and 26 <= y <= 36 and r > g + 18 and r > b + 10 and x < 14 or (
		sexo == "f" and 26 <= y <= 36 and r > g + 18 and r > b + 10 and x > 24
	):
		return "blush"
	return "pele"


def quantizar(pares: list[tuple[tuple[int, int, int], str]], limite: dict[str, int]) -> dict[tuple[int, int, int], tuple[int, int, int]]:
	grupos: dict[str, list[tuple[int, int, int]]] = {}
	for cor, nome in pares:
		grupos.setdefault(nome, []).append(cor)
	mapa = {}
	for nome, cores in grupos.items():
		unicas = list(dict.fromkeys(cores))
		n = min(limite[nome], len(unicas))
		if n <= 1:
			media = (
				sum(c[0] for c in cores) // len(cores),
				sum(c[1] for c in cores) // len(cores),
				sum(c[2] for c in cores) // len(cores),
			)
			for cor in unicas:
				mapa[cor] = media
			continue
		lado = max(1, int(len(cores) ** 0.5))
		amostra = Image.new("RGB", (lado, lado), cores[0])
		px = amostra.load()
		for i, cor in enumerate(cores[: lado * lado]):
			px[i % lado, i // lado] = cor
		q = amostra.quantize(colors=n, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
		paleta = q.getpalette()
		for cor in unicas:
			ind = q.getpixel(cor) if False else None
		# Mapeia cada cor única pelo pixel quantizado da amostra original.
		origem = {}
		for i, cor in enumerate(cores[: lado * lado]):
			origem.setdefault(cor, q.getpixel((i % lado, i // lado)))
		for cor in unicas:
			if cor not in origem:
				# Cor que sobrou da amostra: cola na paleta mais próxima já vista.
				melhor = min(
					((sum((a - b) ** 2 for a, b in zip(cor, outra)), outra) for outra in origem),
					key=lambda item: item[0],
				)[1]
				indice = origem[melhor]
			else:
				indice = origem[cor]
			mapa[cor] = tuple(paleta[indice * 3:indice * 3 + 3])
	return mapa


def aplicar_paleta(im: Image.Image, sexo: str) -> tuple[Image.Image, Image.Image]:
	px = im.load()
	pares = []
	for y in range(im.height):
		for x in range(im.width):
			cor = px[x, y]
			if cor[3] == 0:
				continue
			pares.append((cor[:3], classe(cor[:3], x, y, sexo, im.height)))
	limite = {"contorno": 1, "olho": 6, "sobrancelha": 2, "boca": 3, "blush": 2, "pele": 6}
	mapa = quantizar(pares, limite)
	saida = im.copy()
	sp = saida.load()
	classes = {}
	for y in range(im.height):
		for x in range(im.width):
			cor = px[x, y]
			if cor[3] == 0:
				continue
			nome = classe(cor[:3], x, y, sexo, im.height)
			classes[(x, y)] = nome
			nova = mapa[cor[:3]]
			sp[x, y] = (nova[0], nova[1], nova[2], 255)
	return saida, classes


def tapar_buracos(im: Image.Image) -> int:
	"""Fecha furo cercado. No olho, o furo vira o reflexo branco que o fundo comeu."""
	px = im.load()
	w, h = im.size
	alvos = []
	for y in range(h):
		for x in range(w):
			if px[x, y][3] != 0:
				continue
			vizinhos = []
			for dy in (-1, 0, 1):
				for dx in (-1, 0, 1):
					if dx == 0 and dy == 0:
						continue
					nx, ny = x + dx, y + dy
					if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] == 255:
						vizinhos.append(px[nx, ny])
			if len(vizinhos) < 6:
				continue
			alvos.append((x, y, vizinhos))
	for x, y, vizinhos in alvos:
		claros = [cor for cor in vizinhos if min(cor[:3]) > 160 or cor[2] > cor[0] + 8]
		if 16 <= y <= 30 and claros:
			px[x, y] = (246, 241, 228, 255)
		else:
			px[x, y] = Counter(vizinhos).most_common(1)[0][0]
	return len(alvos)


def ligar_isolados(im: Image.Image) -> int:
	"""Pixel sem vizinho ortogonal cola no cotovelo do vizinho diagonal, ou sai."""
	px = im.load()
	w, h = im.size
	mudou = 0
	opacos = [(x, y) for y in range(h) for x in range(w) if px[x, y][3] == 255]
	for x, y in opacos:
		if any(
			0 <= x + dx < w and 0 <= y + dy < h and px[x + dx, y + dy][3] == 255
			for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
		):
			continue
		diagonais = []
		for dx, dy in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
			nx, ny = x + dx, y + dy
			if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] == 255:
				diagonais.append((dx, dy))
		if not diagonais:
			px[x, y] = (0, 0, 0, 0)
			mudou += 1
			continue
		dx, dy = diagonais[0]
		cotovelo = (x + dx, y)
		if not (0 <= cotovelo[0] < w and px[cotovelo[0], cotovelo[1]][3] == 0):
			cotovelo = (x, y + dy)
		if 0 <= cotovelo[0] < w and 0 <= cotovelo[1] < h and px[cotovelo][3] == 0:
			px[cotovelo] = px[x, y]
			mudou += 1
	return mudou


def mapa_de(im: Image.Image, classes: dict[tuple[int, int], str]) -> Image.Image:
	px = im.load()
	peles = [px[x, y][:3] for (x, y), nome in classes.items() if nome == "pele" and px[x, y][3] == 255]
	base = Counter(peles).most_common(1)[0][0]
	base_lum = 0.299 * base[0] + 0.587 * base[1] + 0.114 * base[2]
	mascara = Image.new("RGBA", im.size, (0, 0, 0, 0))
	mp = mascara.load()
	passos = (64, 96, 128, 144)
	alvos = (0.5, 0.75, 1.0, 1.125)
	for (x, y), nome in classes.items():
		cor = px[x, y]
		if cor[3] == 0:
			continue
		if nome != "pele" and nome != "blush":
			mp[x, y] = (0, 0, 0, 255)
			continue
		lum = 0.299 * cor[0] + 0.587 * cor[1] + 0.114 * cor[2]
		razao = lum / base_lum if base_lum else 1
		g = passos[min(range(4), key=lambda i: abs(alvos[i] - razao))]
		mp[x, y] = (0, g, 0, 255)
	return mascara


def pupilas(im: Image.Image) -> list[tuple[int, int]]:
	px = im.load()
	candidatos = []
	for y in range(im.height):
		for x in range(im.width):
			cor = px[x, y]
			r, g, b = cor[:3]
			if cor[3] == 0:
				continue
			if b > r + 12 and b > 90 and g > 70 and r < 180:
				candidatos.append((x, y))
	if len(candidatos) < 4:
		return []
	xs = sorted({c[0] for c in candidatos})
	cortes = [xs[i] for i in range(len(xs) - 1) if xs[i + 1] - xs[i] > 3]
	if not cortes:
		return []
	limite = cortes[0]
	lados = [[c for c in candidatos if c[0] <= limite], [c for c in candidatos if c[0] > limite]]
	centros = []
	for lado in lados:
		cx = round(sum(c[0] for c in lado) / len(lado))
		cy = round(sum(c[1] for c in lado) / len(lado))
		centros.append((cx, cy))
	return centros


def encaixar(sprite: Image.Image, mapa: Image.Image, centros: list[tuple[int, int]]) -> tuple[Image.Image, Image.Image, dict]:
	(lx, ly), (rx, ry) = centros
	olho_y = round((ly + ry) / 2)
	meio = (lx + rx) / 2
	esquerda = int(round(64 - meio))
	topo = 48 - olho_y
	tela = Image.new("RGBA", (LARGURA, ALTURA), (0, 0, 0, 0))
	tela_mapa = Image.new("RGBA", (LARGURA, ALTURA), (0, 0, 0, 0))
	tela.paste(sprite, (esquerda, topo), sprite)
	tela_mapa.paste(mapa, (esquerda, topo), mapa)
	opacos = [(x, y) for y in range(ALTURA) for x in range(LARGURA) if tela.getpixel((x, y))[3] == 255]
	xs = [p[0] for p in opacos]
	ys = [p[1] for p in opacos]
	info = {
		"olho_esquerdo": [esquerda + lx, topo + ly],
		"olho_direito": [esquerda + rx, topo + ry],
		"caixa": [min(xs), min(ys), max(xs), max(ys)],
		"cores": len({tela.getpixel((x, y))[:3] for x, y in opacos}),
	}
	return tela, tela_mapa, info


def main() -> None:
	grade = extrair()
	DESTINO.mkdir(parents=True, exist_ok=True)
	relatorio = {}
	for sexo, caixa in CORTES.items():
		bruto = recortar(grade, caixa)
		acabado, classes = aplicar_paleta(bruto, sexo)
		for _ in range(4):
			if ligar_isolados(acabado) == 0:
				break
		tapar_buracos(acabado)
		px = acabado.load()
		for y in range(acabado.height):
			for x in range(acabado.width):
				if px[x, y][3] != 255 or (x, y) in classes:
					continue
				cor = px[x, y][:3]
				if min(cor) > 180 or cor[2] > cor[0] + 8:
					classes[(x, y)] = "olho"
				elif max(cor) < 52:
					classes[(x, y)] = "contorno"
				else:
					classes[(x, y)] = "pele"
		mascara = mapa_de(acabado, classes)
		centros = pupilas(bruto) or pupilas(acabado)
		tela, tela_mapa, info = encaixar(acabado, mascara, centros)
		info["pupilas_no_sprite"] = centros
		info["isolados"] = sum(
			1
			for y in range(ALTURA)
			for x in range(LARGURA)
			if tela.getpixel((x, y))[3] == 255
			and not any(
				0 <= x + dx < LARGURA
				and 0 <= y + dy < ALTURA
				and tela.getpixel((x + dx, y + dy))[3] == 255
				for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
			)
		)
		tela.save(DESTINO / f"{sexo}.png")
		tela_mapa.save(DESTINO / f"{sexo}_mapa.png")
		zoom = Image.new("RGBA", (acabado.width * 8, acabado.height * 8), (188, 182, 188, 255))
		zoom.alpha_composite(acabado.resize((acabado.width * 8, acabado.height * 8), Image.NEAREST))
		zoom.convert("RGB").save(f"/tmp/acabado-{sexo}-8x.png")
		relatorio[sexo] = info
		print(sexo, json.dumps(info))


if __name__ == "__main__":
	main()
