#!/usr/bin/env python3
"""Validação do patch isolado; não carrega as cenas do jogo."""
from pathlib import Path
from PIL import Image
import json
R=Path(__file__).resolve().parent.parent/'assets/art/personagem/paper/cabelos_frontais_v2'
J=json.loads((R/'manifesto.json').read_text())
assert J['canvas']==[128,256]
assert {(v['sexo'],v['cabelo']) for v in J['entradas']}=={(s,c) for s in ['m','f'] for c in ['longo','cacheado']}
seen=set(); tested=0
for p in J['entradas']:
    layers=[]
    for n in ['traseira','frente']:
        a=R/p['camadas'][n];b=R/p['camadas'][n+'_mapa']
        assert a.resolve().is_relative_to(R.resolve()) and b.resolve().is_relative_to(R.resolve())
        assert a not in seen and b not in seen
        seen.update([a,b])
        with Image.open(a) as im,Image.open(b) as ma:
            assert im.mode==ma.mode=='RGBA' and im.size==ma.size==(128,256)
            assert im.getbbox() is not None
            assert set(im.getchannel('A').tobytes())=={0,255}
            assert im.getchannel('A').tobytes()==ma.getchannel('A').tobytes()
            assert set(ma.getchannel('G').tobytes())<={0,64,96,128,144}
            assert ma.getchannel('R').getbbox() is None and ma.getchannel('B').getbbox() is None
            assert len(im.getcolors(32768))<=16
            assert all(a==255 or r==g==b==0 for r,g,b,a in (im.get_flattened_data() if hasattr(im,'get_flattened_data') else im.getdata()))
            layers.append(im.copy())
    assert not any(a and b for a,b in zip(layers[0].getchannel('A').tobytes(),layers[1].getchannel('A').tobytes()))
    union=Image.alpha_composite(*layers);bbox=union.getbbox()
    assert list(bbox)==p['bbox']
    # Existing front-head vertical shifts and +/−1 breathing offset stay in canvas.
    for delta in [-14,0,14]:
        for breath in [0,-1]:
            assert bbox[1]+delta+breath>=0 and bbox[3]+delta+breath<=256
            tested+=1
    for x,y in p['pupilas']:
        assert layers[1].getpixel((x,y))[3]==0,(p['sexo'],p['cabelo'],x,y)
    print(f"OK {p['sexo']}/{p['cabelo']}: {bbox}; 2 camadas + 2 mapas; pupilas livres.")
assert seen==set(R.rglob('*.png'))
print(f"OK: {len(seen)} PNGs, 4 cortes, {tested} deslocamentos de altura/respiração sem recorte.")
print("A validação técnica não é aceite visual dentro do jogo.")
