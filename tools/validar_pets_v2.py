#!/usr/bin/env python3
"""Validação independente dos assets estáticos Pets V2, requer Pillow."""
from pathlib import Path
from PIL import Image
import json, hashlib

base=Path(__file__).resolve().parents[1]/'assets/art/pets/v2'
m=json.loads((base/'manifesto.json').read_text())
keys=['caramelo','pug','golden','salsicha','laranja','frajola','siames','persa','peixinho']
assert list(m['pets'])==keys
assert m['canvas_sprite']==[128,112] and m['canvas_icone']==[80,80]
assert m['ancora_sprite']==[64,104]
assert m['sem_pet'] is None
total=0
digests=set()
for key,entry in m['pets'].items():
    for tipo,size in [('sprite',(128,112)),('icone',(80,80))]:
        record=entry[tipo]; path=base/record['arquivo']
        assert path.is_file()
        assert hashlib.sha256(path.read_bytes()).hexdigest()==record['sha256'], path
        digests.add(record['sha256'])
        with Image.open(path) as im:
            assert im.mode=='RGBA' and im.format=='PNG' and im.size==size, path
            alpha=im.getchannel('A'); bbox=alpha.getbbox()
            assert bbox and list(bbox)==record['bbox'], path
            assert alpha.getextrema()==(0,255), path
            if tipo=='sprite':
                assert bbox[3]==104 and bbox[0]>=4 and bbox[2]<=124 and bbox[1]>=4, (path,bbox)
                assert abs((bbox[0]+bbox[2])/2-64)<=1, (path,bbox)
            else:
                assert bbox[0]>=8 and bbox[1]>=8 and bbox[2]<=72 and bbox[3]<=72, (path,bbox)
        total+=1
assert total==18 and len(digests)==18 and len(list(base.rglob('*.png')))==18
print('Pets V2: 9 pets, 18 PNGs, dimensões, alpha, âncoras e hashes válidos.')
