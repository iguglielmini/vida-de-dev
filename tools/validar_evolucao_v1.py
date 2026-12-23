#!/usr/bin/env python3
# Cópia do validador do pacote Evolução V1, apontada para o layout do repositório.
from pathlib import Path
import json
from PIL import Image
R=Path(__file__).resolve().parents[1]
A=R/'assets/art/ui/evolucao_v1'
def load(p):return json.loads(p.read_text())
n=0
def check(cond,label):
 global n
 assert cond,label
 n+=1
cat=load(A/'catalogo.json')
for id,a in cat.items():
 p=R/a['arquivo'];check(p.is_file(),id)
 with Image.open(p) as im:
  check(im.mode=='RGBA',id+' alpha mode')
  check(list(im.size)==a['tamanho'],id+' size')
  check(im.getbbox() is not None,id+' nonempty')
  if id!='preenchimento_xp':check(im.getchannel('A').getextrema()[0]==0,id+' transparency')
  if a['tipo']=='9patch':
   l,t,r,b=a['margens_9patch'];check(l+r<im.width and t+b<im.height,id+' 9patch')
def contains(a,b):
 x,y,w,h=a;xx,yy,ww,hh=b
 return w>0 and h>0 and x>=xx and y>=yy and x+w<=xx+ww and y+h<=yy+hh
def intersects(a,b):
 x,y,w,h=a;xx,yy,ww,hh=b
 return max(x,xx)<min(x+w,xx+ww) and max(y,yy)<min(y+h,yy+hh)
g=load(A/'layout.json')
for name in ('inicial','evolucao'):
 a=g[name];check(contains(a['painel'],[0,0,*g['viewport']]),name+' painel')
 check(contains(a['area_util'],[0,0,a['painel'][2],a['painel'][3]]),name+' safe area')
 if name=='evolucao':check(not intersects(a['painel'],a['telefone']),'phone overlap')
 items=[(key,r) for key,r in a.items() if isinstance(r,list) and key not in ('painel','telefone','area_util')]
 for i,(k,r) in enumerate(items):
  check(contains(r,a['area_util']),name+' '+k)
  for kk,rr in items[i+1:]:check(not intersects(r,rr),name+' '+k+' intersects '+kk)
 inner=a['grupo_interno'];first=inner['primeira_linha']
 for typ,count in [('grupo_hard',5),('grupo_pessoal',3)]:
  r=a[typ];bounds=[0,0,r[2],r[3]]
  check(contains(inner['titulo'],bounds),typ+' title')
  for j in range(count):
   row=[first[0],first[1]+j*inner['passo'],first[2],first[3]]
   check(contains(row,bounds),typ+' row '+str(j))
   check(not intersects(row,inner['titulo']),typ+' title overlap')
   check(row[3]>=g['regras_ui']['alvo_plus_minimo'][1],typ+' click height')
  check(inner['passo']>=first[3],typ+' rows disjoint')
d=load(R/'referencia/evolucao/v1/progressao-candidata.json')
check(d['nivel']['min']==1 and d['nivel']['max']==100,'level cap')
check(d['habilidade']=={'min':1,'max':100,'redistribuicao':False},'skill cap')
check(len(d['atributos'])==len({a['id'] for a in d['atributos']})==8,'unique')
check(sum(a['grupo']=='tecnico' for a in d['atributos'])==5,'technical')
check(all(a['icone'] in cat for a in d['atributos']),'icons')
check(sum(k*100 for k in range(1,100))==d['nivel']['xp_total_maximo'],'total XP')
for i in range(1,100):check(50*(i+1)*i-50*i*(i-1)==100*i,'threshold '+str(i))
for k,o in d['origens'].items():
 budget=o['pontos_livres']+2*(100-o['level_inicial'])
 check(budget in (200,202),k+' budget')
print(f'OK: {n} verificações estáticas; {len(cat)} PNGs, 2 layouts, 8 atributos.')
