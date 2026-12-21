#!/usr/bin/env python3
"""Gera a caminhada V3B.1 para outra combinação de físico e altura, a partir da arte aprovada
como candidata do preset médio/médio (barba longa, óculos, camiseta, cabelo curto, Pintada).

    python3 tools/gerar_caminhada_v3b_variante.py gordo alto

Como funciona (pixel art, sem filtro, vizinho mais próximo):
- Vertical: as medidas vêm das variantes corporais da coleção aprovada (expansao_corpos.json).
  Cabeça sobe o deslocamento da altura; tronco e pernas esticam por trechos; os pés ficam no chão.
- Horizontal: o tronco e as pernas alargam a partir do centro do corpo, com uma faixa central
  protegida para o rosto e a barba não esticarem.
Saída: assets/art/personagem/paper/caminhada_v3b_<corpo>_<altura>/ com a mesma estrutura,
manifesto e cobertura. Resultado candidato: precisa de revisão visual do proprietário.
"""
import hashlib, json, shutil, sys
from pathlib import Path
from PIL import Image

R = Path(__file__).resolve().parents[1]
PAPER = R / 'assets/art/personagem/paper'
BASE = PAPER / 'caminhada_v3b'
COLECAO = PAPER / 'colecao_aprovada'
W, H, PE = 128, 256, 244


def silhueta(im):
    px = im.load()
    linhas = {}
    for y in range(H):
        xs = [x for x in range(W) if px[x, y][3] > 0]
        if xs:
            linhas[y] = (min(xs), max(xs))
    return linhas


def composto(pasta):
    im = Image.new('RGBA', (W, H))
    for k in ['corpo', 'calca', 'calcado', 'roupa']:
        im.alpha_composite(Image.open(pasta / f'{k}.png').convert('RGBA'))
    return im


def marcos(pasta):
    """Topo do pescoço, barra da camiseta, início do calçado e largura média do tronco e pernas."""
    roupa = Image.open(pasta / 'roupa.png').getbbox()
    calcado = Image.open(pasta / 'calcado.png').getbbox()
    lin = silhueta(composto(pasta))
    topo = min(lin)
    tronco = [lin[y][1] - lin[y][0] + 1 for y in range(roupa[1] + 8, roupa[3] - 4) if y in lin]
    pernas = [lin[y][1] - lin[y][0] + 1 for y in range(roupa[3] + 8, calcado[1] - 4) if y in lin]
    return {'topo': topo, 'barra': roupa[3], 'calcado': calcado[1],
            'tronco': sum(tronco) / len(tronco), 'pernas': sum(pernas) / len(pernas)}


def mapa_vertical(origem, destino):
    """Linha do destino → linha da origem, por trechos."""
    def f(y):
        if y < destino['topo']:
            return y + (origem['topo'] - destino['topo'])
        if y < destino['barra']:
            t = (y - destino['topo']) / (destino['barra'] - destino['topo'])
            return origem['topo'] + t * (origem['barra'] - origem['topo'])
        if y < destino['calcado']:
            t = (y - destino['barra']) / (destino['calcado'] - destino['barra'])
            return origem['barra'] + t * (origem['calcado'] - origem['barra'])
        return y
    return f


def escala_horizontal(origem, destino, lateral):
    """(faixa protegida, escala) para cada linha da origem."""
    k_tronco = 13
    s_tronco = max(1.0, (destino['tronco'] / 2 - 6) / max(1.0, origem['tronco'] / 2 - 6))
    s_pernas = max(1.0, destino['pernas'] / origem['pernas'])
    if lateral:
        s_pernas = 1.0 + (s_pernas - 1.0) * 0.6

    def g(sy):
        if sy < origem['topo'] + 3:
            return (W, 1.0)
        if sy < origem['barra']:
            t = (sy - origem['topo']) / (origem['barra'] - origem['topo'])
            barriga = 1.0 - abs(t - 0.6) / 0.6  # mais largo na barriga
            k = k_tronco if t < 0.4 else 6
            return (k, 1.0 + (s_tronco - 1.0) * (0.55 + 0.45 * barriga))
        if sy < origem['calcado']:
            return (2, s_pernas)
        return (2, 1.0 + (s_pernas - 1.0) * 0.4)
    return g


def deformar(im, fv, gh):
    src = im.load()
    lin = silhueta(im)
    centros = [(lin[y][0] + lin[y][1]) / 2 for y in range(100, 136) if y in lin]
    cx = sum(centros) / len(centros) if centros else W / 2
    out = Image.new('RGBA', (W, H))
    dst = out.load()
    for y in range(H):
        sy = int(round(fv(y)))
        if sy < 0 or sy >= H:
            continue
        k, s = gh(sy)
        for x in range(W):
            dx = x - cx
            ad = abs(dx)
            sdx = dx if ad <= k else (1 if dx > 0 else -1) * (k + (ad - k) / s)
            sx = int(round(cx + sdx))
            if 0 <= sx < W:
                dst[x, y] = src[sx, sy]
    return out


def main():
    corpo, altura = sys.argv[1], sys.argv[2]
    destino_pasta = COLECAO / f'variantes/m/{corpo}/{altura}/camiseta'
    origem = marcos(COLECAO / 'conjuntos/m/camiseta')
    destino = marcos(destino_pasta)
    fv = mapa_vertical(origem, destino)
    saida = PAPER / f'caminhada_v3b_{corpo}_{altura}'
    manifesto = json.loads((BASE / 'manifesto.json').read_text(encoding='utf-8'))
    arquivos = {}
    for png in sorted(BASE.rglob('*.png')):
        rel = png.relative_to(BASE).as_posix()
        lateral = rel.startswith(('direita', 'esquerda', 'contato')) or rel.endswith(('direita.png', 'esquerda.png'))
        novo = deformar(Image.open(png).convert('RGBA'), fv, escala_horizontal(origem, destino, lateral))
        alvo = saida / rel
        alvo.parent.mkdir(parents=True, exist_ok=True)
        novo.save(alvo)
        imp = png.with_name(png.name + '.import')
        if imp.exists():
            linhas = [l for l in imp.read_text(encoding='utf-8').splitlines()
                      if not l.startswith(('uid=', 'path=', 'dest_files='))]
            texto = '\n'.join(linhas).replace(f'caminhada_v3b/{rel}', f'caminhada_v3b_{corpo}_{altura}/{rel}')
            alvo.with_name(alvo.name + '.import').write_text(texto + '\n', encoding='utf-8')
        arquivos[rel] = {'sha256': hashlib.sha256(alvo.read_bytes()).hexdigest(), 'canvas': [W, H]}
    manifesto['status'] = 'candidato_nao_aprovado'
    manifesto['aparencia_exata'] = dict(manifesto.get('aparencia_exata', {}), fisico=corpo, altura=altura)
    manifesto['alias'] = f'm_{corpo}_{altura}_camiseta_curto_barba_longa_oculos_pintada'
    manifesto['origem'] = 'derivada de caminhada_v3b por tools/gerar_caminhada_v3b_variante.py'
    manifesto['marcos'] = {'origem': origem, 'destino': destino}
    manifesto['arquivos'] = arquivos
    (saida / 'manifesto.json').write_text(json.dumps(manifesto, ensure_ascii=False, indent=2), encoding='utf-8')
    if (BASE / 'cobertura.json').exists():
        shutil.copy(BASE / 'cobertura.json', saida / 'cobertura.json')
    print(len(arquivos), 'quadros em', saida.relative_to(R), origem, destino)


if __name__ == '__main__':
    main()
