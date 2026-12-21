#!/usr/bin/env python3
"""Auditoria de arte candidata; não substitui os testes do jogo."""
from pathlib import Path
from hashlib import sha256
from PIL import Image
import json, sys
root = Path(__file__).resolve().parents[1]
m = json.loads((root/'assets/art/moradias/v1/manifesto.json').read_text())
checks = failures = 0
def check(ok, msg):
    global checks, failures
    checks += 1
    if not ok:
        print('FALHA:', msg); failures += 1
def asset(entry, alpha=False):
    p = root/entry['arquivo']
    check(p.is_file(), str(p))
    if not p.is_file(): return
    check(sha256(p.read_bytes()).hexdigest()==entry['sha256'], str(p)+' hash')
    with Image.open(p) as im:
        check(im.format=='PNG',str(p)+' PNG')
        check(list(im.size)==entry['canvas'],str(p)+' canvas')
        if alpha:
            check(im.mode=='RGBA',str(p)+' RGBA')
            if im.mode!='RGBA':return
            a=im.getchannel('A'); bb=a.getbbox()
            check(bb is not None,str(p)+' não vazio')
            check(set(a.get_flattened_data() if hasattr(a, "get_flattened_data") else a.getdata()).issubset({0,255}),str(p)+' alpha binário')
            if bb:
                check(bb[0]>=0 and bb[1]>=0 and bb[2]<=im.width and bb[3]<=im.height,str(p)+' bbox')
                ax,ay=entry['ancora']
                check(0<=ax<im.width and 0<=ay<im.height,str(p)+' âncora')
                check(abs((bb[3]-1)-ay)<=2,str(p)+' apoio vertical')
def rect_in(r, size):
    x,y,w,h=r;return x>=0 and y>=0 and w>0 and h>0 and x+w<=size[0] and y+h<=size[1]
check(set(m['estruturas'])=={'quitinete','apartamento','casa'},'3 estruturas')
check(len(m['objetos'])==32,'32 objetos/quadros de portas')
check(len(m['dev_piloto_referencia'])==20,'20 quadros de referência, 4 espelhados')
check(m['pronto_paper_doll']==0,'não afirmar suporte de caminhada a geometrias')
for id,s in m['estruturas'].items():
    asset(s)
    for j in s['janelas']:
        r=j['panorama']
        check(rect_in(r,s['canvas']),id+' panorama')
        for v in j['vidros']:
            check(rect_in([v[0]-r[0],v[1]-r[1],v[2],v[3]],r[2:]),id+' vidro')
    check(rect_in(s['entrada']['vao'],s['canvas']),id+' vão')
    for name,xy in s['slots'].items():
        check(0<=xy[0]<s['canvas'][0] and 0<=xy[1]<s['canvas'][1],id+' slot '+name)
    for xy in s['piso']:
        check(0<=xy[0]<s['canvas'][0] and 0<=xy[1]<s['canvas'][1],id+' piso preliminar')
check(set(m['paisagens'])=={'paraiba','sao_paulo','amazonas'},'regiões candidatas')
for reg,views in m['paisagens'].items():
    check(set(views)=={'manha','dia','tarde','noite'},reg+' horários')
    for v in views.values():asset(v)
for e in m['objetos'].values():asset(e,True)
for e in m['dev_piloto_referencia'].values():
    asset(e,True)
    check(e['canvas']==[128,256] and e['ancora']==[64,244],'piloto canvas e âncora nominal')
for cat in ['cama','computador','geladeira','cadeira']:
    entries=[e for k,e in m['objetos'].items() if k.startswith(cat+'/')]
    check(len(entries)==4,cat+' níveis')
    check(len({tuple(e['canvas']) for e in entries})==1,cat+' canvas comum')
    check(len({tuple(e['ancora']) for e in entries})==1,cat+' âncora comum')
prev=root/'referencia/moradias/v1/previas'
for file,n in [('entrada-dev-pug-piloto.gif',20),('ociosidade-piloto.gif',4),('janela-ciclo.gif',4),('andar-lateral-piloto.gif',4)]:
    with Image.open(prev/file) as im: check(im.n_frames==n,file+' frames')
for name in ['quitinete-manha','quitinete-dia','quitinete-tarde','quitinete-noite','quitinete-melhorada','apartamento-melhorada','casa-melhorada']:
    with Image.open(prev/(name+'.png')) as im:check(im.size==(844,390),name+' preview')
print(f'Validação do pacote: {checks} verificações, {failures} falhas')
sys.exit(bool(failures))
