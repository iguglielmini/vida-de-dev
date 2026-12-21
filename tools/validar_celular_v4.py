"""Verifica integridade dos arquivos e contrato geométrico. Requer Pillow.
Roda no pacote extraído (layout original) ou no repositório (copy em data/linkadao,
tema em ui/celular_v4/tema_celular_v4.gd com class_name)."""
import json, hashlib
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[1]
ui=root/'assets/art/ui/celular_v4'
m=json.loads((ui/'manifesto.json').read_text())
_copy=root/'dados/frases-candidaturas-v4.json'
if not _copy.is_file():
    _copy=root/'data/linkadao/frases_candidaturas_v4.json'
copy=json.loads(_copy.read_text())
n=0
def check(value,label):
    global n
    assert value,label
    n+=1
def inside(a,b):
    x,y,w,h=a; X,Y,W,H=b
    return w>0 and h>0 and x>=X and y>=Y and x+w<=X+W and y+h<=Y+H
def separate(a,b):
    x,y,w,h=a; X,Y,W,H=b
    return x+w<=X or X+W<=x or y+h<=Y or Y+H<=y
files=list(ui.rglob('*.png'))
check(len(files)==29,'29 PNGs')
check(len(m['arquivos'])==len(files),'manifesto completo')
for f in m['arquivos']:
    p=root/f['caminho']
    check(p.is_file(),str(p))
    check(hashlib.sha256(p.read_bytes()).hexdigest()==f['sha256'],p.name+' hash')
    with Image.open(p) as i:
        check(i.mode=='RGBA',p.name+' RGBA')
        check(list(i.size)==f['tamanho'],p.name+' dimensão')
        alpha=i.getchannel('A')
        check(alpha.getextrema()[0]==0 and alpha.getextrema()[1]>=250,p.name+' alpha')
        check(list(alpha.getbbox())==f['bbox_alpha'],p.name+' bbox')
        if p.parent.name=='glifos': check(i.size==(32,32),p.name+' tamanho glifo')
        if p.parent.name=='icones': check(i.size==(44,44),p.name+' tamanho app')
p=m['painel']; t=m['telefone']
for node in [p,t]:
    check(inside(node['rect'],[0,0,*m['canvas']]),node['arquivo']+' viewport')
    check(inside(node['area_segura'],[0,0,*node['rect'][2:]]),node['arquivo']+' área segura')
    for key in ['cabecalho','abas','busca_filtro','scroll_lista','scroll_detalhe','rodape','app_legado','grade','paginacao','fechar']:
        if key in node: check(inside(node[key],node['area_segura']),node['arquivo']+' '+key)
check(separate(p['rect'],t['rect']),'painel e telefone não se sobrepõem')
check(p['rect'][0]+p['rect'][2]<t['rect'][0],'painel à esquerda')
check(p['app_legado'][2:]==[548,204],'área legado preservada')
for section in ['cabecalho','abas','busca_filtro','scroll_lista']:
    check(separate(p[section],p['rodape']),section+' rodapé')
check(separate(p['scroll_detalhe'],p['rodape']),'detalhe e rodapé')
check(separate(p['scroll_lista'],p['busca_filtro']),'lista e busca')
check(t['grade'][2:]==[t['celula'][0]*3,t['celula'][1]*3],'grade 3x3')
active={a['id']:a['rotulo'] for a in m['apps'] if a['status']=='ativo'}
check(active=={'vagas':'Linkadão','empregos':'Contratos','banco':'Banco','mensagens':'Mensagens','agenda':'Agenda','saude':'Saúde','trabalho':'Expediente','transporte':'Garagem'},'mapeamento de rotas')
check([sum(a['pagina']==i for a in m['apps']) for i in [0,1]]==[9,5],'duas páginas')
for a in m['apps']: check((ui/a['icone']).is_file(),a['rotulo'])
check(set(copy['grupos'])=={'aguardando','nao_selecionado','proxima_etapa','contratado'},'4 grupos')
for name,c in copy['grupos'].items():
    check((ui/'glifos'/f'{c["glifo"]}.png').is_file(),name+' glifo')
    check(len(c['frases'])>=8,name+' frases')
    check(len(set(c['frases']))==len(c['frases']),name+' sem duplicatas')
    check(all(isinstance(s,str) and len(s.strip())>0 for s in c['frases']),name+' strings')
if (root/'prova_godot/tema_v4.gd').is_file():
    check((ui/'tema_v4.gd').read_bytes()==(root/'prova_godot/tema_v4.gd').read_bytes(),'tema idêntico')
else:
    _tema=(root/'ui/celular_v4/tema_celular_v4.gd').read_text()
    check('class_name TemaCelularV4' in _tema and 'static func aplicar' in _tema,'tema integrado')
for p in ['01-vagas.png','02-detalhe-vaga.png','03-candidaturas.png']:
    check((root/'referencia/celular/v4'/p).is_file(),p)
print(f'{n} verificações OK; {len(files)} PNGs, {len(active)} rotas, {sum(len(c["frases"]) for c in copy["grupos"].values())} frases principais e {sum(len(c) for c in copy["contextuais"].values())} contextuais.')
