#!/usr/bin/env python3
"""Validação dos assets independentes da abertura; execute a partir do projeto."""
import json
from pathlib import Path
from PIL import Image, ImageChops

root = Path(__file__).resolve().parents[1] / 'assets/art/menu/inicial_v2'
m = json.loads((root / 'manifesto.json').read_text())
assert m['canvas'] == [844, 390]
expected = {'fundo':1, 'livros':1, 'caneca':1, 'dev':4, 'gato_corpo':1, 'gato_rabo':8, 'cafe_fumaca':12}
assert [c['id'] for c in m['camadas']] == list(expected)
count=0; images={}
for c in m['camadas']:
    cid=c['id']; files=c['quadros']; ds=c['duracoes_ms']; pos=c['posicao']; size=c['tamanho']
    assert len(files)==len(ds)==expected[cid], cid
    assert all(isinstance(n,int) and n>=0 for n in pos+size), cid
    assert all(pos[i]+size[i]<=m['canvas'][i] for i in range(2)), cid
    assert (all(isinstance(n,int) and n>0 for n in ds) if len(ds)>1 else ds==[0]), cid
    seq=[]
    for f in files:
        p=root/f; assert p.is_file(), p
        with Image.open(p) as i:
            assert i.format=='PNG' and list(i.size)==size, p
            rgba=i.convert('RGBA'); rgba.load()
        alpha=rgba.getchannel('A')
        assert alpha.getbbox(), p
        if cid!='fundo':
            assert alpha.getextrema()[0]==0, p
        else:
            assert alpha.getextrema()==(255,255), p
        seq.append(rgba)
        count+=1
    if len(seq)>1:
        assert len({i.tobytes() for i in seq})>=4, cid
        assert all(a.tobytes()!=b.tobytes() for a,b in zip(seq,seq[1:])), cid
    images[cid]=seq
def diff(a,b):
    # getbbox RGBA would ignore color-only changes on some Pillow versions
    return ImageChops.difference(a.convert('RGB'),b.convert('RGB')).getbbox()
# A digitação não redesenha o corpo/cabelo/contorno externo.
dev=images['dev']
for im in dev[1:]:
    assert im.getchannel('A').tobytes()==dev[0].getchannel('A').tobytes()
    x0,y0,x1,y1=diff(dev[0],im)
    assert x0>=97 and y0>=108 and x1<=157 and y1<=140, (x0,y0,x1,y1)
# Cauda contém pixels animados e prende-se à base fixa.
body=images['gato_corpo'][0]
tails=images['gato_rabo']
assert all(im.size==body.size for im in tails)
assert all(im.crop((0,0,44,92)).tobytes()==tails[0].crop((0,0,44,92)).tobytes() for im in tails)
# As duas peças da UI são decoração, sem dados do save.
for k in ('logo','painel'):
    e=m['ui'][k]
    with Image.open(root/e['arquivo']) as i:
        assert list(i.size)==e['tamanho'] and i.format=='PNG'
        assert i.mode=='RGBA' and i.getchannel('A').getextrema()[0]==0
    count+=1
assert len(list(root.rglob('*.png')))==count
print(f'{count} PNGs, 7 camadas, 3 trilhas independentes; validação OK.')
