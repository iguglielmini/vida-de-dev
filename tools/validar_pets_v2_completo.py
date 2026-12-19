#!/usr/bin/env python3
"""Valida os 18 PNGs estáticos, 183 animados e preservação dos estados V2."""
from pathlib import Path
from PIL import Image
import json, hashlib, subprocess, sys

root=Path(__file__).resolve().parents[1]
a=root/'assets/art/pets/v2_anim'
m=json.loads((a/'manifesto.json').read_text())
old=json.loads((root/'referencia/pets/v2_completo/manifesto-anim-v2-anterior.json').read_text())
assert m['canvas']==[128,112] and m['ancora']==[64,104] and m['sem_pet'] is None
assert m['props']==old['props']
assert set(m['pets'])==set(old['pets'])
files=set();states=0;entries=0
def verificar(rec,stage=True):
 p=a/rec['arquivo'];assert p.is_file(),p
 assert hashlib.sha256(p.read_bytes()).hexdigest()==rec['sha256'],p
 with Image.open(p) as im:
  assert im.format=='PNG' and im.mode=='RGBA' and list(im.size)==rec['tamanho'],p
  alpha=im.getchannel('A');bbox=alpha.getbbox()
  assert bbox and list(bbox)==rec['bbox'] and alpha.getextrema()==(0,255),p
  if stage:
   assert im.size==(128,112) and bbox[3]==104 and 0<=bbox[0]<bbox[2]<=128,p
 files.add(p.resolve())
for id,p in m['pets'].items():
 assert p['sha256_base_v2']==old['pets'][id]['sha256_base_v2']
 acts=p['animacoes'];previous=old['pets'][id]['animacoes']
 assert all(acts[k]==v for k,v in previous.items()), (id,'estado anterior alterado')
 assert set(acts)==set(previous)|({'dormir'} if p['especie']!='peixe' else set())
 assert (a/p['sprite_frames']).is_file()
 for k,st in acts.items():
  frames=st['quadros'];seq=st['sequencia'];times=st['duracoes_ms']
  assert len(seq)==len(times) and set(seq)==set(range(len(frames))) and all(t>0 for t in times)
  assert len({x['sha256'] for x in frames})==len(frames), (id,k)
  for rec in frames:verificar(rec)
  if k=='dormir':
   assert len(frames)==2 and seq==[0,1] and times==[1050,1050] and st['loop'],id
   b0,b1=[x['bbox'] for x in frames]
   assert abs(b0[0]-b1[0])<=2 and abs(b0[2]-b1[2])<=2 and abs(b0[1]-b1[1])<=3,(id,b0,b1)
  states+=1;entries+=len(seq)
for rec in m['props'].values():verificar(rec,False)
assert files=={p.resolve() for p in a.rglob('*.png')}
assert len(files)==183 and states==76 and entries==195
subprocess.run([sys.executable,str(root/'tools/validar_pets_v2.py')],check=True)
print('Pets V2 completo: 18 PNGs estáticos + 183 animados; 76 estados, 195 entradas; 167 PNGs anteriores preservados por hash.')
