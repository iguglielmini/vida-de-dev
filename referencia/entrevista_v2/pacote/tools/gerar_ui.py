"""Gera arte geométrica original da interface em resolução lógica. Não edita os mockups."""
from pathlib import Path
from PIL import Image, ImageDraw
import json
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/art/ui/entrevista_v2/ui'; OUT.mkdir(parents=True,exist_ok=True)
def color(s): return s if isinstance(s,tuple) else '#'+s.strip('#')
def poly(d,box,c,fill):
    x,y,w,h=box; d.polygon([(x+c,y),(x+w-1-c,y),(x+w-1,y+c),(x+w-1,y+h-1-c),(x+w-1-c,y+h-1),(x+c,y+h-1),(x,y+h-1-c),(x,y+c)],fill=color(fill))
def bevel(w,h,outer,edge,inner,bg,c=6):
    im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im)
    poly(d,(0,0,w,h),c,outer); poly(d,(1,1,w-2,h-2),max(1,c-1),edge)
    poly(d,(2,2,w-4,h-4),max(1,c-2),inner)
    poly(d,(3,3,w-6,h-6),max(1,c-3),bg)
    if h>=20:
        d.line((c+1,1,w-c-2,1),fill=color(edge)); d.line((c+1,h-2,w-c-2,h-2),fill=color(outer))
    return im
entries={}
def save(name,im,kind='texture',margins=None):
    p=OUT/(name+'.png'); im.save(p)
    entries[name]={'arquivo':str(p.relative_to(ROOT)),'tamanho':list(im.size),'tipo':kind}
    if margins: entries[name]['margens_9patch']=margins
    return p
# Notebook with true transparent display: body only, controls rendered separately.
im=Image.new('RGBA',(844,390)); d=ImageDraw.Draw(im)
poly(d,(14,1,816,377),13,'12121B');poly(d,(16,2,812,374),12,'78648F');poly(d,(18,4,808,370),10,'34303F');poly(d,(21,7,802,365),8,'282635');poly(d,(27,17,790,352),5,'10111A')
d.rectangle((31,21,812,365),fill=(0,0,0,0))
d.ellipse((418,7,425,14),fill='#13121A',outline='#625577');d.point((421,9),fill='#8B84CD')
poly(d,(1,376,842,13),5,'211A2B');d.rectangle((5,376,838,377),fill='#9B86B8');d.rectangle((8,378,835,381),fill='#665878');d.rectangle((14,382,829,385),fill='#393145');d.rectangle((350,377,493,379),fill='#2B2536')
save('notebook',im)
save('painel',bevel(64,40,'332943','8872AD','443853','1B1B2B'), '9patch',[7,7,7,7])
save('caixa_dialogo',bevel(64,40,'3D304A','B09AC7','554665','242130'),'9patch',[7,7,7,7])
save('videomoldura',bevel(64,40,'30242A','C3A075','5E4953',(0,0,0,0)), '9patch',[7,7,7,7])
# Clear entire centre of frame, not just overwrite via translucent blend.
# Distinct state textures; normal options do not signal reward.
for n,p in {
 'botao_normal':('30273D','8F76AD','4B3B61','252438'),
 'botao_hover':('42354E','C0A4D7','78638D','302B45'),
 'botao_pressionado':('53422F','D4A14F','8A643C','32293A'),
 'botao_desabilitado':('2C2834','655F6C','4A4551','201E2A'),
 'botao_acao':('84512B','FFE1A0','C3833D','E5A347'),
 'botao_acao_hover':('9E6531','FFF0B4','DBA04A','F3BD60'),
 'botao_acao_pressionado':('62432C','E4B46A','AB743F','C38A42'),
 'botao_encerrar':('512D3D','F48B91','AB444E','BE4B56'),
}.items(): save(n,bevel(64,28,*p,c=5),'9patch',[6,6,6,6])
f=Image.new('RGBA',(64,28)); d=ImageDraw.Draw(f); poly(d,(0,0,64,28),5,'FFCF71');poly(d,(2,2,60,24),3,(0,0,0,0));save('foco',f,'9patch',[6,6,6,6])
save('barra_trilho',bevel(40,12,'655576','E8D8BB','151622','10141E',c=3),'9patch',[4,4,4,4])
for n,a,b in [('barra_impressao','2D9F72','58CD99'),('barra_nervoso','B64465','EF7892')]:
    im=Image.new('RGBA',(16,8));d=ImageDraw.Draw(im);d.rectangle((0,0,15,7),fill=color(a));d.rectangle((0,0,15,5),fill=color(b));save(n,im,'fill')
# Pixel icons (24x24); strokes at integer coordinates; consistent cream shade.
cream='#F4E3BC'; shadow='#9A83B0'
def glyph(name,draw):
    im=Image.new('RGBA',(24,24));draw(ImageDraw.Draw(im));save(name,im,'icone')
def mic(d):
    d.rounded_rectangle((9,3,14,13),radius=2,fill=cream)
    d.line([(5,10),(5,14),(7,17),(12,18),(16,17),(18,14),(18,10)],fill=cream,width=2)
    d.rectangle((11,17,12,21),fill=cream);d.rectangle((7,21,16,22),fill=cream)
def cam(d):
    d.rectangle((3,7,14,17),fill=cream);d.polygon([(15,10),(21,6),(21,18),(15,14)],fill=cream)
def end(d):
    d.polygon([(3,10),(6,7),(17,7),(21,10),(21,16),(15,16),(15,12),(9,12),(9,16),(3,16)],fill=cream)
def laptop(d):
    d.rectangle((4,4,19,15),outline=cream,width=2);d.polygon([(4,16),(19,16),(22,20),(1,20)],fill=cream);d.rectangle((9,18,14,18),fill=shadow)
glyph('icone_microfone',mic);glyph('icone_camera',cam);glyph('icone_encerrar',end);glyph('icone_notebook',laptop)
for n,base in [('icone_microfone_off',mic),('icone_camera_off',cam)]:
    def draw(d,base=base): base(d);d.line((3,3,20,20),fill='#E87587',width=3)
    glyph(n,draw)
glyph('icone_ao_vivo',lambda d:d.ellipse((7,7,16,16),fill='#E86A79',outline='#FDA0A1'))
glyph('icone_voltar',lambda d:d.polygon([(5,12),(11,5),(11,9),(20,9),(20,15),(11,15),(11,19)],fill=cream))
(ROOT/'assets/art/ui/entrevista_v2/catalogo_ui.json').write_text(json.dumps(entries,ensure_ascii=False,indent=2)+'\n')
print(f'{len(entries)} PNGs de UI gerados')
