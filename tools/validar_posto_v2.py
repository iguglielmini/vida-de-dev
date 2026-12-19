#!/usr/bin/env python3
"""Validador do candidato V2: arte, cobertura, quadros, composição modular.
Python 3.10+, Pillow. Não roda os testes internos do jogo.
"""
from pathlib import Path
from hashlib import sha256
from PIL import Image, ImageChops
from itertools import product
import argparse,json
from visualizar_posto_v2 import M,BASE,ROOTS,configure,load,render,scene
parser=argparse.ArgumentParser()
parser.add_argument('--v1-root',type=Path)
parser.add_argument('--v2a-root',type=Path)
args=parser.parse_args();configure(args.v1_root,args.v2a_root)
SEX=['m','f']; PHYS=['magro','medio','musculoso','gordo']; ALT=['baixo','medio','alto']; CLOTH=['camiseta','moletom','social']; HAIR=['careca','curto','cacheado','longo']; FR=['base','digitar_esq','digitar_dir']
N=['pele','cabelo','roupa','calca','calcado']; seen=set()
def check_png(root,rel,size,allow_empty=False):
    p=ROOTS[root]/rel
    assert p.resolve().is_relative_to(ROOTS[root].resolve()) and p.is_file(),(root,rel)
    if root=='posto_v2':seen.add(rel)
    with Image.open(p) as img:
        assert img.mode=='RGBA' and img.format=='PNG' and img.size==size,(root,rel,img.mode,img.size)
        a=img.getchannel('A')
        assert set(a.tobytes())<={0,255}
        assert a.getbbox() or allow_empty,(root,rel,'vazio')
    return load(root,rel)
def mask_ok(root,rel,im):
    m=check_png(root,rel,im.size)
    assert m.getchannel('A').tobytes()==im.getchannel('A').tobytes(),rel
    assert m.getchannel('R').getbbox() is None and m.getchannel('B').getbbox() is None
    assert set(m.getchannel('G').tobytes())<={0,64,96,128,144},rel
    return m
def bbox_diff(a,b):
    boxes=[box for box in (ImageChops.difference(a,b).convert('RGB').getbbox(),ImageChops.difference(a.getchannel('A'),b.getchannel('A')).getbbox()) if box]
    return (min(b[0] for b in boxes),min(b[1] for b in boxes),max(b[2] for b in boxes),max(b[3] for b in boxes)) if boxes else None
def verify_feet(im,ctx):
    assert im.getchannel('A').getbbox()[3]==245,ctx
    p=im.getchannel('A').crop((0,233,128,256)).getbbox()
    assert abs((p[0]+p[2]-1)/2-64)<=2.5,(ctx,p)
def digest(p):return sha256(p.read_bytes()).hexdigest()
assert M['canvas_personagem']==[128,256] and M['ancora_pes']==[64,244] and M['escala_runtime']==1 and M['filtro']=='nearest'
assert set(M['poses'])=={'_'.join(v) for v in product(SEX,PHYS,ALT,CLOTH)}
legacy=0
for id,p in M['poses'].items():
    assert id=='_'.join(p[a] for a in ['sexo','fisico','altura','roupa'])
    assert p['ancora_pes']==[64,244] and p['posicao_top_left']==[52,0]
    assert set(p['frames'])==set(FR)
    if 'legado' in p:
        legacy+=1;old=p['legado'];jpath=ROOTS[old['raiz']]/'manifesto.json'
        assert digest(jpath)==old['manifesto_sha256']
        oldp=json.loads(jpath.read_text())['poses'][old['pose_id']]
        for fid,f in p['frames'].items():
            assert f['raiz']==old['raiz']
            assert all(f[k]==oldp['frames'][fid][k] for k in ['sprite','camadas','mascaras'])
        assert all(oldp[k]==p[k] for k in ['sexo','fisico','altura','roupa'])
    base=None
    for fid in FR:
        f=p['frames'][fid];root=f['raiz'];sprite=check_png(root,f['sprite'],(128,256))
        verify_feet(sprite,(id,fid))
        assert len(sprite.getcolors(128*256))<=49,(id,fid,'paleta')
        assert set(f['camadas'])==set(N) and set(f['mascaras'])==set(N)-{'calcado'}
        rebuilt=Image.new('RGBA',(128,256))
        for n in N:
            a=check_png(root,f['camadas'][n],(128,256)); rebuilt.alpha_composite(a)
            if n in f['mascaras']:mask_ok(root,f['mascaras'][n],a)
        assert rebuilt.tobytes()==sprite.tobytes(),(id,fid,'Pintada')
        skin=check_png('posto_v2',f['pele_sem_cabeca'],(128,256));mask_ok('posto_v2',f['pele_sem_cabeca_mapa'],skin)
        assert render(id,fid).tobytes()==sprite.tobytes(),(id,fid,'default')
        if fid=='base':base=sprite
        else:
            dif=bbox_diff(sprite,base)
            assert dif and dif[0]>=48 and dif[2]<=96 and dif[1]>=138 and dif[3]<=171,(id,fid,dif)
assert legacy==10
assert set(M['cabecas'])=={'_'.join(v) for v in product(SEX,HAIR)}
for key,h in M['cabecas'].items():
    assert h['ancora']==[32,52]
    p=check_png('posto_v2',h['pele'],(64,64));mask_ok('posto_v2',h['pele_mapa'],p)
    if key.endswith('careca'):assert h['cabelo'] is None
    else:
        c=check_png('posto_v2',h['cabelo'],(64,64));mask_ok('posto_v2',h['cabelo_mapa'],c)
assert len(M['acessorios'])==5
for key,a in M['acessorios'].items():
    assert a['ancora']==[32,52] and set(a['deslocamento_por_cabelo'])==set(HAIR)
    im=check_png('posto_v2',a['sprite'],(64,64))
    if 'mapa' in a:mask_ok('posto_v2',a['mapa'],im)
assert seen=={str(p.relative_to(BASE)) for p in BASE.rglob('*.png')},'PNG não referenciado'
v1=json.loads((ROOTS['posto_v1']/'manifesto.json').read_text())
assert M['ordem_composicao']==v1['ordem_composicao']
assert M['animacao']==v1['animacao']
for n,item in M['mobilia'].items():
    assert digest(ROOTS['posto_v1']/item['arquivo'])==item['sha256']
    assert all(item[k]==v1['mobilia'][n][k] for k in ['arquivo','posicao_top_left','tamanho','ordem'])
# Todas as 72 geometrias: cabeça e acessórios em cada variante sem alterar pés/mãos.
total=0;frames=0
for key,p in M['poses'].items():
    options=product(HAIR,['sem','curta','longa'],[False,True],[False,True]) if p['sexo']=='m' else product(HAIR,['sem'],[False],[False,True])
    for h,b,m,g in options:
        total+=1; base=None
        for fid in FR:
            im=render(key,fid,hair=h,beard=b,moustache=m,glasses=g)
            verify_feet(im,(key,h,b,m,g,fid))
            assert im.getchannel('A').getbbox()[0]>=0
            if fid=='base':base=im
            else:
                # Head and accessories remain unchanged during animation.
                dif=bbox_diff(im,base);assert dif and dif[0]>=48 and dif[2]<=96 and dif[1]>=138 and dif[3]<=171,(key,h,b,m,g,fid,dif)
            frames+=1
        # Check modules and color mappings with alpha unchanged.
        recol=render(key,hair=h,beard=b,moustache=m,glasses=g,colors={'pele':(140,91,60),'cabelo':(80,56,40),'roupa':(50,130,110),'calca':(45,55,75)})
        assert recol.getchannel('A').tobytes()==base.getchannel('A').tobytes()
# Three heights preserve hands, feet and lower body of medium exactly.
for s,ph,c in product(SEX,PHYS,CLOTH):
    medium=render(f'{s}_{ph}_medio_{c}')
    top=medium.getchannel('A').getbbox()[1]
    for a,dy in [('baixo',7),('alto',-7)]:
        im=render(f'{s}_{ph}_{a}_{c}')
        assert im.getchannel('A').getbbox()[1]==top+dy
        assert im.crop((0,139,128,256)).tobytes()==medium.crop((0,139,128,256)).tobytes()
print(f'OK: 72 geometrias, 10 legados exatos, 62 novas geometrias; 216 quadros default.')
print(f'OK: {len(seen)} PNGs novos catalogados; 6 hashes de mobília V1; 8 cabeças e 5 itens.')
print(f'OK: {total} combinações teóricas do contrato modular, {frames} quadros compostos; recoloração sem mudança de alpha.')
print('OK: alturas sentadas ±7px na parte superior; mãos, pernas e pés preservados.')
print('Validação estrutural offline; não substitui aceite visual ou testes do projeto Godot.')
