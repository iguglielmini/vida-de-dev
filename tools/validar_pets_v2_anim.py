#!/usr/bin/env python3
"""Validação de assets, sem executar gameplay. Dependência: Pillow."""
from pathlib import Path
from PIL import Image
import json, hashlib

root=Path(__file__).resolve().parents[1]/'assets/art/pets/v2_anim'
m=json.loads((root/'manifesto.json').read_text())
assert m['canvas']==[128,112] and m['ancora']==[64,104]
assert m['sem_pet'] is None and m['filtro']=='nearest'
assert list(m['pets'])==['caramelo','pug','golden','salsicha','laranja','frajola','siames','persa','peixinho']
files=set();states=0;active=0
def check(rec,stage=True):
    path=root/rec['arquivo'];assert path.is_file(),path
    assert hashlib.sha256(path.read_bytes()).hexdigest()==rec['sha256'],path
    with Image.open(path) as im:
        assert im.mode=='RGBA' and im.format=='PNG' and list(im.size)==rec['tamanho'],path
        a=im.getchannel('A');b=a.getbbox();assert b and list(b)==rec['bbox'] and a.getextrema()==(0,255),path
        if stage:
            assert im.size==(128,112) and b[3]==104 and b[0]>=0 and b[2]<=128 and b[1]>=0, (path,b)
    files.add(path.resolve())
for id,e in m['pets'].items():
    acts=e['animacoes']; voice='latir' if e['especie']=='cachorro' else 'miar'
    if e['especie']=='peixe':
        expected={'parado':1,'nadar':12,'comer':8,'observar':6}
    else:
        expected={'parado':1,'andar':4,voice:2,'comer':2,'comer_sem_pote':2,'beber':2,'beber_sem_pote':2,'carinho':2,'dormir':2}
    assert set(acts)==set(expected), (id,acts.keys())
    assert (root/e['sprite_frames']).is_file()
    for name,n in expected.items():
        state=acts[name];st=state['quadros']
        assert len(st)==n
        assert len(state['sequencia'])==len(state['duracoes_ms']) and all(x>0 for x in state['duracoes_ms'])
        assert set(state['sequencia'])==set(range(n))
        assert all(isinstance(i,int) for i in state['sequencia'])
        assert len({x['sha256'] for x in st})==n,(id,name,'repeated source frames')
        for rec in st:check(rec)
        if name=='parado':assert st[0]['sha256']==e['sha256_base_v2']
        if name in ('andar','nadar','beber','beber_sem_pote','comer_sem_pote','dormir') or name=='comer' and e['especie']!='peixe': assert state['loop']
        if name in ('latir','miar','carinho','observar') or name=='comer' and e['especie']=='peixe':assert not state['loop']
        if e['especie']!='peixe' and name in ('andar','latir','miar','carinho','beber_sem_pote','comer_sem_pote'):
            assert all(rec['bbox'][0]>=4 and rec['bbox'][2]<=124 for rec in st), (id,name)
        states+=1
        if name!='parado' and not name.endswith('_sem_pote'): active+=1
for key,rec in m['props'].items():check(rec,False)
assert files=={p.resolve() for p in root.rglob('*.png')}
print(f'Pets V2 anim: 9 pets; {len(files)} PNGs; {states} estados ({active} ações principais); hashes, limites, âncoras e sequência OK.')
