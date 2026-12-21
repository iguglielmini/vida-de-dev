#!/usr/bin/env python3
"""Validação dos assets e contrato V1.2. Não substitui suíte local do jogo."""
from pathlib import Path
import hashlib,json
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
A=ROOT/'assets/art/moradias/v1/objetos_revisao_v12'
M=json.loads((A/'manifesto.json').read_text())
N=0
def ck(v,msg):
    global N
    N+=1
    if not v: raise AssertionError(msg)
def dentro(p, poly):
    return all((b[0]-a[0])*(p[1]-a[1])-(b[1]-a[1])*(p[0]-a[0])>=-0.01 for a,b in zip(poly,poly[1:]+poly[:1]))
def piso_y(x):
    # Parede/piso da quitinete de referência V1. Validar novamente na cena real.
    return 373-(36*x/90) if x<90 else 337
o=M['objetos']
ck(len(o)==5,'cinco objetos')
ck(set(o)=={'cama/01_colchao','mesa/01_simples','cadeira/01_madeira','computador/01_notebook','decoracao/caneca'},'IDs')
ck(M['canvas_fonte']==[1024,474] and M['canvas_jogo']==[844,390],'resolucoes')
ck(not M['escopo']['revisao_upgrade'] and not M['escopo']['poses_interacao'],'escopo honesto')
for k,d in o.items():
    p=ROOT/d['arquivo']; im=Image.open(p); a=im.getchannel('A')
    ck(im.mode=='RGBA',k)
    ck(list(im.size)==d['canvas'],k)
    ck(list(a.getbbox())==d['bbox_alpha'],k)
    ck(set(a.tobytes())=={0,255},'alpha binário '+k)
    ck(hashlib.sha256(p.read_bytes()).hexdigest()==d['sha256'],'hash '+k)
    ck(d['mapeia']==k,'mesmo ID '+k)
    x,y=d['pos']; w,h=d['canvas']
    ck(x>=0 and y>=0 and x+w<=1024 and y+h<=474,'obj dentro do canvas '+k)
    ax,ay=d['ancora']
    ck(0<=ax<w and 0<=ay<h,'ancora '+k)
    if 'contatos_piso_locais' in d:
        for cx,cy in d['contatos_piso_locais']:
            ck(a.getpixel((cx,cy))==255,'contato visível '+k)
            ck(cy>=max(i for i in range(h) if a.getpixel((cx,i))>0)-1,'contato no fundo '+k)
            ck(y+cy>=piso_y(x+cx),'pé no piso '+k)
        sx,sy,rx,ry=d['sombra']
        ck(sy-ry>=piso_y(sx-rx)-1,'sombra no piso '+k)
    if 'pai' in d:
        pai=o[d['pai']]
        local=[x+ax-pai['pos'][0],y+ay-pai['pos'][1]]
        ck(local==pai['slots_locais'][d['slot']],'slot '+k)
        for cx,cy in d['contato_base_local']:
            q=[x+cx-pai['pos'][0], y+cy-pai['pos'][1]]
            ck(dentro(q,pai['tampo_poligono_local']),'base no tampo '+k)
# Potes antigos são 55 px de largura visível cada na fonte.
ck(abs(M['potes']['agua'][0]-M['potes']['comida'][0])>=65,'potes separados')
ck(M['potes']['agua'][1]==M['potes']['comida'][1],'potes no mesmo plano')
for per in ['manha','dia','tarde','noite']:
    p=ROOT/f'referencia/moradias/v12/quitinete-prova-{per}.png'
    ck(Image.open(p).size==(844,390),'preview '+per)
# Apenas arquivos listados pelo manifesto na pasta de sprites.
ck(set(A.rglob('*.png'))=={ROOT/e['arquivo'] for e in o.values()},'assets exatos')
print(f'{N} verificações, 0 falhas. Moradias V1.2 candidata.')
