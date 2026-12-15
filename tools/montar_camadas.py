"""Recorta os corpos pintados em camadas recoloríveis.

Cada arquivo de cor guarda o pixel original. O mapa guarda a camada no
vermelho e o tom no verde (128 é o tom médio). A barba não fica na cor:
os pixels do queixo continuam pele, e a camada 7 só marca onde a barba
pode ser ligada.
"""

from collections import Counter
from pathlib import Path
from PIL import Image
import statistics

ORIGEM = Path("/Users/italoguglielmini/.cursor/projects/Users-italoguglielmini-workspace-pessoal-vida-de-dev/assets")
DESTINO = Path("/Users/italoguglielmini/workspace/pessoal/vida-de-dev/assets/art/personagem/camadas")
PARES = {
	"m_magro": "corpo-m-magro.jpg",
	"m_medio": "corpo-m.jpg",
	"m_gordo": "corpo-m-gordo.jpg",
	"m_musculoso": "corpo-m-musculoso.jpg",
	"f_magro": "corpo-f-magro.jpg",
	"f_medio": "corpo-f.jpg",
	"f_gordo": "corpo-f-gordo.jpg",
	"f_musculoso": "corpo-f-musculoso.jpg",
}


def reduzir(caminho: Path) -> Image.Image:
	im = Image.open(caminho).convert("RGB")
	w, h = im.size
	px = im.load()
	s, ox, oy = 5, 2, 2
	nw, nh = (w - ox) // s, (h - oy) // s
	out = Image.new("RGB", (nw, nh), (255, 255, 255))
	op = out.load()
	for by in range(nh):
		for bx in range(nw):
			bloco = Counter()
			x0, y0 = ox + bx * s, oy + by * s
			for y in range(y0, y0 + s):
				for x in range(x0, x0 + s):
					bloco[px[x, y]] += 1
			op[bx, by] = bloco.most_common(1)[0][0]
	xs, ys = [], []
	for y in range(nh):
		for x in range(nw):
			r, g, b = op[x, y]
			if r < 248 or g < 248 or b < 248:
				xs.append(x)
				ys.append(y)
	return out.crop((min(xs), min(ys), max(xs) + 1, max(ys) + 1))


def classificar(im: Image.Image, homem: bool):
	w, h = im.size
	px = im.load()
	grid = [[0] * w for _ in range(h)]
	for y in range(h):
		for x in range(w):
			r, g, b = px[x, y]
			if r > 246 and g > 246 and b > 246:
				k = 0
			elif r + g + b < 55:
				k = 1
			elif int(h * 0.10) < y < int(h * 0.22) and r < 40 and g > 28 and b > 28 and abs(g - b) < 30:
				k = 4
			elif y > int(h * 0.88):
				k = 9
			elif b > r + 12 and b > g - 8 and b > 70 and y > int(h * 0.48):
				k = 8
			elif r > 170 and g > 150 and b > 130 and r - g < 45 and 0 <= g - b < 50 and int(h * 0.26) < y < int(h * 0.62):
				k = 6
			elif r > 160 and g > 95 and b > 40 and g > b + 30 and r - g < 130:
				k = 2
			elif r < 150 and g < 120 and b < 100 and r > b and r - g < 55 and y < int(h * 0.58) and r + g + b > 70:
				k = 3
			elif y > int(h * 0.22) and r > 90 and r > g + 30 and r > b + 20 and g < 150:
				k = 5
			elif y < int(h * 0.34):
				k = 3
			else:
				k = 5
			grid[y][x] = k
	for y in range(1, h - 1):
		for x in range(1, w - 1):
			if grid[y][x] != 4:
				continue
			for dy in (-1, 0, 1):
				for dx in (-1, 0, 1):
					r, g, b = px[x + dx, y + dy]
					if r > 200 and g > 200 and b > 190:
						grid[y + dy][x + dx] = 4
	_barba(grid, w, h, homem)
	return grid


def _barba(grid, w, h, homem: bool) -> None:
	if not homem:
		return
	olhos = [(x, y) for y in range(h) for x in range(w) if grid[y][x] == 4]
	if len(olhos) < 6:
		return
	ys = [y for _, y in olhos]
	xs = [x for x, _ in olhos]
	y0 = max(ys) + 1
	y1 = y0 + max(10, int(h * 0.06))
	x0 = min(xs) - 2
	x1 = max(xs) + 3
	for y in range(y0, min(h, y1)):
		for x in range(max(0, x0), min(w, x1)):
			if grid[y][x] == 3:
				grid[y][x] = 7


def _uniformizar_queixo(im: Image.Image, grid) -> None:
	w, h = im.size
	px = im.load()
	bochecha = []
	for y in range(h):
		for x in range(w):
			if grid[y][x] == 2 and y < int(h * 0.22):
				bochecha.append(px[x, y])
	if not bochecha:
		return
	bochecha.sort()
	cor = bochecha[len(bochecha) // 2]
	for y in range(h):
		for x in range(w):
			if grid[y][x] == 2 and int(h * 0.16) < y < int(h * 0.32):
				r, g, b = px[x, y]
				if 0.3 * r + 0.59 * g + 0.11 * b < 120:
					px[x, y] = cor


def gravar(nome: str, im: Image.Image, grid) -> None:
	w, h = im.size
	px = im.load()
	_uniformizar_queixo(im, grid)
	px = im.load()
	vals = [[] for _ in range(10)]

	def lum(r, g, b):
		return 0.3 * r + 0.59 * g + 0.11 * b

	for y in range(h):
		for x in range(w):
			k = grid[y][x]
			if k in (2, 3, 5, 6, 7, 8):
				vals[k].append(lum(*px[x, y]))
	med = {k: (statistics.median(v) if v else 1) for k, v in enumerate(vals)}
	cor = Image.new("RGBA", (w, h), (0, 0, 0, 0))
	mapa = Image.new("RGBA", (w, h), (0, 0, 0, 0))
	cq, mq = cor.load(), mapa.load()
	for y in range(h):
		for x in range(w):
			k = grid[y][x]
			if k == 0:
				continue
			r, g, b = px[x, y]
			cq[x, y] = (r, g, b, 255)
			shade = 128
			if k in (2, 3, 5, 6, 7, 8) and med[k]:
				shade = max(0, min(255, int(lum(r, g, b) / med[k] * 128)))
			mq[x, y] = (k, shade, 0, 255)
	DESTINO.mkdir(parents=True, exist_ok=True)
	cor.save(DESTINO / f"{nome}.png")
	mapa.save(DESTINO / f"{nome}_mapa.png")
	largura = sum(1 for x in range(w) if any(grid[y][x] for y in range(h)))
	print(f"{nome:16} {w:3}x{h:<3} tinta {largura:3}  barba {len(vals[7]):4}  cabelo {len(vals[3]):4}  roupa {len(vals[5]):4}")


def _centro_olhos(grid):
	pontos = [(x, y) for y, linha in enumerate(grid) for x, k in enumerate(linha) if k == 4]
	if not pontos:
		return None
	return (sum(x for x, _ in pontos) / len(pontos), sum(y for _, y in pontos) / len(pontos))


def _extrair_barba(im: Image.Image, grid, centro):
	px = im.load()
	cx, cy = centro
	return [(x - cx, y - cy, px[x, y]) for y, linha in enumerate(grid) for x, k in enumerate(linha) if k == 7]


def _carimbar(im: Image.Image, grid, centro, barba) -> None:
	if centro is None:
		return
	px = im.load()
	w, h = im.size
	cx, cy = centro
	for dx, dy, cor in barba:
		x = int(round(cx + dx))
		y = int(round(cy + dy))
		if 0 <= x < w and 0 <= y < h and grid[y][x] in (2, 3, 7):
			grid[y][x] = 7
			px[x, y] = cor


def main() -> None:
	pecas = {}
	for nome, arquivo in PARES.items():
		im = reduzir(ORIGEM / arquivo)
		pecas[nome] = (im, classificar(im, nome.startswith("m_")))
	modelo = pecas["m_medio"]
	barba = _extrair_barba(modelo[0], modelo[1], _centro_olhos(modelo[1]))
	for nome, (im, grid) in pecas.items():
		if nome.startswith("m_") and nome != "m_medio":
			_carimbar(im, grid, _centro_olhos(grid), barba)
		gravar(nome, im, grid)


if __name__ == "__main__":
	main()
