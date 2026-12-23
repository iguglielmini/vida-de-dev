#!/usr/bin/env python3
from pathlib import Path
from PIL import Image
import json,random
R=Path(__file__).resolve().parents[1]
A=R/'assets/art/ui/entrevista_v2'
n=0
def check(cond,msg):
 global n
 assert cond,msg
 n+=1
def read(p): return json.loads(p.read_text())
ui=read(A/'catalogo_ui.json')
for name,item in ui.items():
 p=R/item['arquivo']
 check(p.is_file(),name)
 with Image.open(p) as im:
  check(im.size==tuple(item['tamanho']),name+' tamanho')
  check(im.mode=='RGBA',name+' RGBA')
  check(im.getchannel('A').getextrema()[0]==0 or item['tipo']=='fill',name+' alpha')
  if item['tipo']=='9patch':
   l,t,r,b=item['margens_9patch'];check(l+r<im.width and t+b<im.height,name+' margens')
with Image.open(A/'ui/notebook.png') as im:
 check(im.getpixel((422,200))[3]==0,'vidro transparente')
 check(im.getpixel((20,200))[3]==255,'carcaça opaca')
with Image.open(A/'ui/videomoldura.png') as im:
 check(im.getpixel((32,20))[3]==0,'webcam transparente')
for file in ['escritorio.png','quitinete.png']:
 with Image.open(A/'cenarios'/file) as im:
  check(im.size==(1536,1024),'resolução cenário')
  check(im.mode=='RGB','cenário opaco')
l=read(A/'layout.json')
def within(r,s):
 x,y,w,h=r; a,b,c,d=s
 return w>0 and h>0 and x>=a and y>=b and x+w<=a+c and y+h<=b+d
def overlap(a,b):
 return min(a[0]+a[2],b[0]+b[2])>max(a[0],b[0]) and min(a[1]+a[3],b[1]+b[3])>max(a[1],b[1])
check(within(l['area_util'],[0,0,*l['viewport']]),'área útil')
for mode in ['introducao','conversa','encerramento']:
 rects=[(k,r) for k,r in l[mode].items() if isinstance(r,list)]
 rects.extend((k,l['comum'][k]) for k in ['cabecalho','rodape'])
 for i,(k,r) in enumerate(rects):
  check(within(r,l['area_util']),mode+'/'+k+' fora')
  for o,s in rects[i+1:]: check(not overlap(r,s),mode+'/'+k+' sobrepõe '+o)
for k in ['microfone','camera','encerrar','acao']:
 check(within(l['comum'][k],l['comum']['rodape']),k+' fora rodapé')
for i,k in enumerate(['microfone','camera','encerrar','acao']):
 for o in ['microfone','camera','encerrar','acao'][i+1:]:check(not overlap(l['comum'][k],l['comum'][o]),k+' sobreposição')
check(4*l['conversa']['altura_min_resposta']+3*l['conversa']['separacao_respostas']<=l['conversa']['respostas'][3],'quatro respostas')
d=read(R/'dados/entrevistas-piloto.json'); levels=set();tech=set(); total=0; reachable_edges=0
graph_ids=set()
for g in d['entrevistas']:
 check(g['id'] not in graph_ids,'id árvore'); graph_ids.add(g['id'])
 levels.update(g['senioridades']);tech.add(g['especializacao'])
 nodes={i['id']:i for i in g['nos']}
 check(len(nodes)==len(g['nos']),'ids de nós únicos')
 check(g['inicio'] in nodes,'raiz')
 seen=set(); options=set()
 def traverse(id,path):
  global total
  if id is None:return
  check(id in nodes,'destino existe')
  check(id not in path,'ciclo inesperado')
  if id in seen:return
  seen.add(id)
  node=nodes[id];choices=node['opcoes']
  check(3<=len(choices)<=4,'quantidade')
  check(len(set(a['texto'] for a in choices))==len(choices),'alternativas únicas')
  for a in choices:
   total+=1
   check(a['id'] not in options,'id opção');options.add(a['id'])
   check(isinstance(a['impressao'],int) and -3<=a['impressao']<=5,'delta')
   check(bool(a['texto'].strip()) and bool(a['reacao'].strip()),'texto/reação')
   traverse(a['proximo'],path|{id})
  mapping={a['id']:(a['impressao'],a['proximo']) for a in choices}
  for seed in range(3):
   c=choices.copy();random.Random(seed).shuffle(c)
   check({a['id']:(a['impressao'],a['proximo']) for a in c}==mapping,'embaralhamento preserva valor')
 traverse(g['inicio'],set())
 check(seen==set(nodes),'nó inacessível')
 check(len({x['proximo'] for x in nodes[g['inicio']]['opcoes']})>=2,'ramificação')
check(levels=={'estagiario','junior','pleno','senior'},'níveis piloto')
check(tech==set(d['especializacoes']),'áreas piloto')
print(f'OK: {n} verificações; {len(ui)} PNG UI + 2 cenários; {len(graph_ids)} árvores, {total} respostas.')
print('Verificação estática; não prova UI/input/gameplay no jogo real.')
