#!/usr/bin/env python3
"""Compositor de referência offline, não é código de jogo. Pillow apenas."""
import json
from pathlib import Path
from functools import lru_cache
from PIL import Image
ROOT=Path(__file__).resolve().parent.parent
REL=Path('assets/art/personagem/paper')
BASE=ROOT/REL/'posto_v2'
M=json.loads((BASE/'manifesto.json').read_text())
ROOTS={key:ROOT/REL/key for key in M['raizes']}
def configure(v1=None,v2a=None):
    if v1:ROOTS['posto_v1']=Path(v1)
    if v2a:ROOTS['posto_v2a']=Path(v2a)
    load.cache_clear()
@lru_cache(maxsize=4096)
def load(root,rel):return Image.open(ROOTS[root]/rel).convert('RGBA')
def colored(img,mask,color):
    if color is None or mask is None:return img
    # PIL point LUT per channel; G=0 means retain original RGB.
    g=mask.getchannel('G'); enabled=g.point(lambda x:255 if x else 0)
    channels=[g.point([min(255,round(c*v/128)) for v in range(256)]) for c in color]
    r=Image.merge('RGBA',tuple(channels)+(img.getchannel('A'),))
    return Image.composite(r,img,enabled)
def render(pose_id,frame='base',hair=None,beard='sem',moustache=False,glasses=False,colors=None):
    p=M['poses'][pose_id];f=p['frames'][frame];root=f['raiz'];s=p['sexo'];colors=colors or {}
    hair=hair or p['cabelo_padrao']
    default=hair==p['cabelo_padrao'] and beard=='sem' and not moustache and not glasses
    if default and not colors:return load(root,f['sprite']).copy()
    out=Image.new('RGBA',(128,256))
    def add(root,im,ma=None,color=None,pos=(0,0)):
        out.alpha_composite(colored(load(root,im),load(root,ma) if ma else None,colors.get(color)),tuple(pos))
    if default:
        for n in ['pele','cabelo','roupa','calca','calcado']:
            add(root,f['camadas'][n],f['mascaras'].get(n),n)
        return out
    if s=='f' and (beard!='sem' or moustache):raise ValueError('Acessório não previsto no catálogo feminino.')
    pos=[p['ancora_pescoco'][0]-32,p['ancora_pescoco'][1]-52]
    add('posto_v2',f['pele_sem_cabeca'],f['pele_sem_cabeca_mapa'],'pele')
    for n in ['roupa','calca','calcado']:
        add(root,f['camadas'][n],f['mascaras'].get(n),n)
    h=M['cabecas'][s+'_'+hair]
    add('posto_v2',h['pele'],h['pele_mapa'],'pele',pos)
    if h['cabelo']:add('posto_v2',h['cabelo'],h['cabelo_mapa'],'cabelo',pos)
    opts=[]
    if beard!='sem':opts.append(f'm_barba_{beard}')
    if moustache and beard!='longa':opts.append('m_bigode_bigode')
    if glasses:opts.append(f'{s}_oculos_oculos')
    for key in opts:
        a=M['acessorios'][key];off=a['deslocamento_por_cabelo'][hair];add('posto_v2',a['sprite'],a.get('mapa'),'cabelo' if a['tipo']!='oculos' else None,(pos[0]+off[0],pos[1]+off[1]))
    return out
def scene(pose_id,frame='base',bg=(169,166,177,255),**kwargs):
    out=Image.new('RGBA',(240,256),bg)
    for n in M['ordem_composicao']:
        if n=='personagem':out.alpha_composite(render(pose_id,frame,**kwargs),(52,0))
        else:
            item=M['mobilia'][n];out.alpha_composite(load('posto_v1',item['arquivo']),tuple(item['posicao_top_left']))
    return out
