#!/usr/bin/env python3
"""Gera a identidade visual do Linkadão: logos das empresas fictícias, marca e ícones.

Pixel art feita por código, determinística. Rode de novo depois de mudar o catálogo:
    python3 tools/gerar_identidade_linkadao.py
Saída: assets/art/linkadao/ (PNG + .import) e data/linkadao/identidade_v1.json.
"""
import hashlib, json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

R = Path(__file__).resolve().parents[1]
EMPRESAS = json.loads((R / 'data/linkadao/empresas_v1.json').read_text(encoding='utf-8'))['empresas']
INTEG = json.loads((R / 'data/linkadao/integracao_v1.json').read_text(encoding='utf-8'))
FONTE = ImageFont.truetype(str(R / 'assets/fonts/PressStart2P-Regular.ttf'), 8)
SAIDA = R / 'assets/art/linkadao'
TINTA = (26, 20, 35, 255); PAPEL = (246, 241, 228, 255); AMARELO = (255, 209, 102, 255)
AMARELO_ESCURO = (224, 176, 64, 255); VERMELHO = (224, 71, 90, 255); VERDE = (94, 224, 160, 255)
ROSA = (239, 111, 143, 255); AZUL_FOCO = (124, 196, 240, 255); LILAS = (138, 138, 184, 255)
CORES = ['3f6fc4', 'e0475a', '2b9a68', '8e5bd6', 'e07a2a', 'c99a2e', '2a9d8f', 'c0652a', '5a4aa8', '1f7a8c', 'b8325a', '3f8f4a']

# Glifos 9×9 do setor ('#' = cor clara, '.' = vazio)
GLIFOS = {
 'moeda':     ["..#####..", ".#.....#.", "#...#...#", "#..###..#", "#...#...#", "#..###..#", "#...#...#", ".#.....#.", "..#####.."],
 'sacola':    ["...###...", "..#...#..", "..#...#..", "#########", "#.......#", "#.......#", "#.......#", "#.......#", "#########"],
 'carrinho':  ["##.......", ".#.......", ".########", ".#......#", ".#.....#.", ".#######.", ".........", "..#...#..", ".###.###."],
 'nuvem':     [".........", "...###...", "..#...#..", ".#.....##", "#.......#", "#.......#", ".#######.", ".........", "........."],
 'play':      ["#########", "#.......#", "#..#....#", "#..###..#", "#..####.#", "#..###..#", "#..#....#", "#.......#", "#########"],
 'controle':  [".........", ".#######.", "#.......#", "#.#...#.#", "###..#.##", "#.#...#.#", "#.......#", ".##...##.", "........."],
 'chip':      [".#.#.#.#.", "#########", ".#.....#.", "##.###.##", ".#.###.#.", "##.###.##", ".#.....#.", "#########", ".#.#.#.#."],
 'antena':    ["#.......#", ".#..#..#.", "..#.#.#..", "....#....", "...###...", "...#.#...", "..#...#..", "..#...#..", ".#.....#."],
 'prancheta': ["...###...", "#########", "#.......#", "#.#####.#", "#.......#", "#.####..#", "#.......#", "#.#####.#", "#########"],
 'lupa':      ["..####...", ".#....#..", "#......#.", "#......#.", "#......#.", ".#....#..", "..####...", "......##.", ".......##"],
 'balao':     [".#######.", "#.......#", "#.#.#.#.#", "#.......#", ".#######.", "..#......", ".#.......", ".........", "........."],
 'pino':      ["..#####..", ".#.....#.", "#...#...#", "#..###..#", "#...#...#", ".#.....#.", "..#...#..", "...#.#...", "....#...."],
 'pincel':    [".......##", "......###", ".....###.", "....###..", "...###...", "..#.#....", ".###.....", "####.....", "##......."],
 'livro':     ["####.####", "#...#...#", "#.#.#.#.#", "#...#...#", "#.#.#.#.#", "#...#...#", "#.#.#.#.#", "#...#...#", "####.####"],
 'raio':      ["....###..", "...###...", "..###....", ".#######.", "....###..", "...###...", "..###....", ".##......", "#........"],
 'escudo':    ["#########", "#.......#", "#...#...#", "#..###..#", "#...#...#", ".#.....#.", "..#...#..", "...#.#...", "....#...."],
 'chave':     [".###.....", "#...#....", "#...#....", ".###.#...", ".....#...", "......#..", ".....###.", "......#.#", "........#"],
 'engrenagem':["...#.#...", ".#######.", "..#...#..", "##.....##", ".#..#..#.", "##.....##", "..#...#..", ".#######.", "...#.#..."],
}

# Ícones de interface 12×12
ICONES = {
 'busca':      ["...####.....", "..#....#....", ".#......#...", ".#......#...", ".#......#...", ".#......#...", "..#....#....", "...####.#...", "........#...", ".........#..", "..........#.", "............"],
 'filtro':     ["############", ".#........#.", "..#......#..", "...#....#...", "....#..#....", ".....##.....", ".....##.....", ".....##.....", ".....##.....", ".....###....", ".....####...", "............"],
 'local':      ["....####....", "...#....#...", "..#..##..#..", "..#.#..#.#..", "..#..##..#..", "...#....#...", "...#....#...", "....#..#....", "....#..#....", ".....##.....", "............", "..########.."],
 'maleta':     ["....####....", "...#....#...", "############", "#..........#", "#..........#", "######.#####", "#....#.#...#", "#..........#", "#..........#", "#..........#", "############", "............"],
 'dinheiro':   ["############", "#..........#", "#.##....##.#", "#....##....#", "#...#..#...#", "#...#..#...#", "#....##....#", "#.##....##.#", "#..........#", "############", "............", "............"],
 'relogio':    ["...######...", "..#......#..", ".#...#....#.", "#....#.....#", "#....#.....#", "#....####..#", "#..........#", "#..........#", ".#........#.", "..#......#..", "...######...", "............"],
 'check':      ["............", "...........#", "..........##", ".........##.", "........##..", "#......##...", "##....##....", ".##..##.....", "..####......", "...##.......", "............", "............"],
 'xis':        ["............", "##........##", ".##......##.", "..##....##..", "...##..##...", "....####....", "....####....", "...##..##...", "..##....##..", ".##......##.", "##........##", "............"],
 'voltar':     ["............", ".....#......", "....##......", "...##.......", "..##########", ".###########", "..##########", "...##.......", "....##......", ".....#......", "............", "............"],
 'estrela':    [".....##.....", ".....##.....", "....####....", "############", ".##########.", "..########..", "...######...", "..###..###..", "..##....##..", ".##......##.", "............", "............"],
 'pessoa':     ["....####....", "...######...", "...######...", "...######...", "....####....", "............", "..########..", ".##########.", ".##########.", ".##########.", ".##########.", "............"],
 'novo':       ["............", ".....##.....", "....####....", "...######...", "..########..", ".##########.", ".##########.", "..########..", "...######...", "....####....", ".....##.....", "............"],
}

CONE = [  # estado sem resultados, 24×24: cone de manutenção
 "...........##...........", "..........####..........", "..........####..........", ".........#....#.........",
 ".........######.........", ".........######.........", "........#......#........", "........########........",
 "........########........", ".......##########.......", ".......#..........#.....", ".......############.....",
 "......##############....", "......##############....", "......#..............#..", "......################..",
 ".....##################.", ".....##################.", "..######################", ".#######################",
 "........................", "........................", "........................", "........................"]


def cor_hex(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def misturar(c, alvo, t):
    return tuple(int(c[i] + (alvo[i] - c[i]) * t) for i in range(3)) + (255,)


def cor_da_empresa(id_):
    return CORES[int(hashlib.md5(id_.encode()).hexdigest(), 16) % len(CORES)]


def iniciais(nome):
    caps = [c for c in nome if c.isalpha() and c.isupper()]
    if len(caps) >= 2:
        return (caps[0] + caps[1]).upper()
    letras = [c for c in nome if c.isalpha()]
    return (letras[0] + (caps[0] if caps and caps[0] != letras[0].upper() else letras[1])).upper()


def bitmap(d, x, y, linhas, cor):
    for j, linha in enumerate(linhas):
        for i, ch in enumerate(linha):
            if ch == '#':
                d.point((x + i, y + j), fill=cor)


def logo(id_, nome, glifo):
    base = cor_hex(cor_da_empresa(id_))
    im = Image.new('RGBA', (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # selo com cantos cortados em pixel, contorno escuro, luz em cima e sombra embaixo
    d.rectangle((2, 1, 29, 30), fill=TINTA); d.rectangle((1, 2, 30, 29), fill=TINTA)
    d.rectangle((3, 2, 28, 29), fill=base); d.rectangle((2, 3, 29, 28), fill=base)
    d.rectangle((3, 3, 28, 4), fill=misturar(base, PAPEL, 0.35))
    d.rectangle((3, 26, 28, 28), fill=misturar(base, TINTA, 0.35))
    texto = iniciais(nome)
    w = FONTE.getlength(texto)
    x = int((32 - w) / 2)
    d.fontmode = '1'
    d.text((x + 1, 7), texto, font=FONTE, fill=TINTA)
    d.text((x, 6), texto, font=FONTE, fill=PAPEL)
    bitmap(d, 12, 17, GLIFOS[glifo], misturar(base, PAPEL, 0.7))
    return im, texto


def marca():
    # A fonte espreme o til do Ã na altura das maiúsculas, então o til é desenhado à mão.
    texto = 'LINKADAO'
    w = int(FONTE.getlength(texto)) + 4
    im = Image.new('RGBA', (w, 15), (0, 0, 0, 0))
    d = ImageDraw.Draw(im); d.fontmode = '1'
    x_a = 1 + int(FONTE.getlength('LINKAD'))
    til = ['.##..#', '#..##.']
    for dx, dy, cor in ((1, 2, VERMELHO), (2, 2, VERMELHO), (2, 1, VERMELHO), (0, 0, AMARELO)):
        d.text((1 + dx, 4 + dy), texto, font=FONTE, fill=cor)
        bitmap(d, x_a + 1 + dx, 1 + dy, til, cor)
    px = im.load()
    for y in range(8, 13):  # degradê de cima para baixo no amarelo
        for x in range(w):
            if px[x, y] == AMARELO:
                px[x, y] = AMARELO_ESCURO
    return im


def icone(linhas, cor):
    n = len(linhas)
    im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    bitmap(ImageDraw.Draw(im), 0, 0, linhas, cor)
    return im


IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://{rel}"

[params]

compress/mode=0
mipmaps/generate=false
process/fix_alpha_border=false
process/premult_alpha=false
process/size_limit=0
detect_3d/compress_to=0
"""


def salvar(im, rel):
    caminho = R / rel
    caminho.parent.mkdir(parents=True, exist_ok=True)
    im.save(caminho)
    imp = caminho.with_name(caminho.name + '.import')
    if not imp.exists():  # o Godot completa uid e destino na primeira importação
        imp.write_text(IMPORT.format(rel=rel), encoding='utf-8')


def main():
    identidade = {}
    for e in EMPRESAS:
        glifo = INTEG['setor_glifo'].get(e['setor'], 'engrenagem')
        im, texto = logo(e['id_proposto'], e['nome_ficticio'], glifo)
        rel = 'assets/art/linkadao/logos/%s.png' % e['id_proposto']
        salvar(im, rel)
        identidade[e['id_proposto']] = {'cor': cor_da_empresa(e['id_proposto']), 'iniciais': texto, 'glifo': glifo, 'logo': 'res://' + rel}
    salvar(marca(), 'assets/art/linkadao/ui/marca.png')
    cores = {'busca': LILAS, 'filtro': AMARELO, 'local': AZUL_FOCO, 'maleta': AMARELO, 'dinheiro': AMARELO, 'relogio': AZUL_FOCO,
             'check': VERDE, 'xis': ROSA, 'voltar': PAPEL, 'estrela': AMARELO, 'pessoa': PAPEL, 'novo': VERDE}
    for nome, linhas in ICONES.items():
        assert all(len(l) == 12 for l in linhas) and len(linhas) == 12, nome
        salvar(icone(linhas, cores[nome]), 'assets/art/linkadao/ui/icone_%s.png' % nome)
    cone = Image.new('RGBA', (24, 24), (0, 0, 0, 0)); dc = ImageDraw.Draw(cone)
    bitmap(dc, 0, 0, CONE, (224, 122, 42, 255))
    for y in (4, 5, 12, 13):
        dc.line((9, y, 18, y), fill=PAPEL)
    salvar(cone, 'assets/art/linkadao/ui/vazio_cone.png')
    for g, linhas in GLIFOS.items():
        assert len(linhas) == 9 and all(len(l) == 9 for l in linhas), g
    saida = {'versao': 'linkadao-identidade-v1', 'gerado_por': 'tools/gerar_identidade_linkadao.py', 'empresas': identidade}
    (R / 'data/linkadao/identidade_v1.json').write_text(json.dumps(saida, ensure_ascii=False, indent=1), encoding='utf-8')
    print(len(identidade), 'logos,', len(ICONES), 'ícones, marca e cone')


if __name__ == '__main__':
    main()
