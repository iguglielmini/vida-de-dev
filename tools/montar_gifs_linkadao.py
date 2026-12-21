#!/usr/bin/env python3
"""Monta os GIFs do Linkadão a partir dos quadros reais capturados no Godot.

    godot -s tests/capturar_linkadao_gifs.gd
    python3 tools/montar_gifs_linkadao.py

Lê _arquivo_local/relatorios_validacao/linkadao/gif_quadros/ e grava os GIFs na pasta acima.
Não desenha nada: só junta os PNGs que o jogo gravou.
"""
from pathlib import Path
from PIL import Image

R = Path(__file__).resolve().parents[1]
BASE = R / '_arquivo_local/relatorios_validacao/linkadao'
QUADROS = BASE / 'gif_quadros'
# Sequências que viram um GIF só, na ordem.
GIFS = {
    'abrir-celular-e-linkadao': ['01-abrir-celular', '01-abrir-celular-anim', '02-abrir-linkadao'],
    'selecao-destacada': ['03-selecao'],
    'lista-detalhe-lista': ['04-lista-para-detalhe', '05-detalhe-para-lista'],
    'candidatura-enviada': ['06-candidatura', '06-candidatura-enviada', '07-popup-fecha'],
    'filtros-sem-resultado': ['08-filtros', '09-sem-resultado'],
    'guardar-celular': ['10-guardar-celular'],
    'reduzir-movimento': ['11-reduzir-movimento'],
}


def main():
    feitos = 0
    for nome, sequencias in GIFS.items():
        quadros = []
        for seq in sequencias:
            quadros += [Image.open(p).convert('RGB') for p in sorted((QUADROS / seq).glob('*.png'))]
        if not quadros:
            print('sem quadros para', nome)
            continue
        quadros[0].save(BASE / f'linkadao-{nome}.gif', save_all=True, append_images=quadros[1:], duration=60, loop=0)
        feitos += 1
    print(feitos, 'GIFs em', BASE)


if __name__ == '__main__':
    main()
