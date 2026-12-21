#!/usr/bin/env python3
"""Valida os dados e a arte do Linkadão V1 integrados ao jogo.

    python3 tools/validar_linkadao.py

Inclui as verificações estruturais do validador do pacote (validar_catalogo_linkadao.py)
com os caminhos do repositório, mais a ligação com o jogo e a identidade visual.
Não testa direito de marca: os nomes continuam sujeitos à revisão do proprietário.
"""
import collections, csv, json, sys
from pathlib import Path
from PIL import Image

R = Path(__file__).resolve().parents[1]
n = 0
falhas = []


def ck(ok, desc):
    global n
    n += 1
    if not ok:
        falhas.append(desc)


j = json.loads((R / 'data/linkadao/empresas_v1.json').read_text(encoding='utf-8'))
integ = json.loads((R / 'data/linkadao/integracao_v1.json').read_text(encoding='utf-8'))
ident = json.loads((R / 'data/linkadao/identidade_v1.json').read_text(encoding='utf-8'))['empresas']
textos = json.loads((R / 'data/linkadao/textos_v1.json').read_text(encoding='utf-8'))
ref = list(csv.DictReader((R / 'referencia/linkadao/inspiracao_empresas.tsv').open(encoding='utf-8'), delimiter='|'))
e = j['empresas']

# Estrutura do pacote (mesmas regras do validador original)
ck(j['total'] == len(e) == len(ref) == 60, 'total')
ck(len(set(x['id_proposto'] for x in e)) == len(e), 'ids')
ck(len(set(x['nome_ficticio'] for x in e)) == len(e), 'nomes')
ck(set(x['regiao_proposta'] for x in e) == set(j['regioes_proposta']), 'regioes')
ck(sum(x['estado_regiao'] == 'mapear_catalogo_atual' for x in e) == 37, '37 nas regiões atuais')
for x, r in zip(e, ref):
    ck(x['id_proposto'] == r['id'], 'id ' + x['id_proposto'])
    ck(x['nome_ficticio'] == r['nome'] and x['nome_ficticio'].casefold() != r['referencia_criativa'].casefold(), 'sátira ' + x['id_proposto'])
    ck('referencia_criativa' not in x, 'marca fora do jogo ' + x['id_proposto'])
    ck(len(x['vantagens']) == len(x['onus']) == 2, '2x2 ' + x['id_proposto'])
    ck(all(isinstance(v, str) and v.strip() for v in x['vantagens'] + x['onus']) and x['frase_recrutamento'].strip(), 'texto ' + x['id_proposto'])
    ck(len(x['perfis_propostos']) >= 2, 'perfis ' + x['id_proposto'])
    ck(x['efeitos_habilitados'] is False, 'sem efeito ' + x['id_proposto'])
    ck(x['estado_regiao'] == ('mapear_catalogo_atual' if x['regiao_proposta'] in j['regioes_iniciais_a_mapear'] else 'expansao_futura'), 'gate região ' + x['id_proposto'])

# Ligação com o jogo
grupos = {'brasil', 'latam', 'eua', 'europa'}
tipos = {'startup', 'banco', 'consultoria', 'bigtech', 'agencia', 'agro'}
stacks = {'front', 'back', 'mobile', 'devops', 'dados'}
ck(set(integ['regiao_grupo']) == set(j['regioes_iniciais_a_mapear']), 'regiões jogáveis mapeadas')
ck(set(integ['regiao_grupo'].values()) == grupos, 'grupos existentes do jogo')
for x in e:
    ck(integ['setor_tipo'].get(x['setor']) in tipos, 'tipo do setor ' + x['setor'])
    ck(any(integ['perfil_stack'].get(p) in stacks for p in x['perfis_propostos']), 'stack de ' + x['id_proposto'])
    for p in x['perfis_propostos']:
        ck(p in integ['perfil_stack'] or p in integ['perfis_sem_stack'], 'perfil conhecido ' + p)

# Identidade visual
for x in e:
    i = ident.get(x['id_proposto'], {})
    ck(bool(i), 'identidade ' + x['id_proposto'])
    caminho = R / i.get('logo', '').replace('res://', '')
    ck(caminho.exists(), 'logo ' + x['id_proposto'])
    if caminho.exists():
        im = Image.open(caminho)
        ck(im.size == (32, 32) and im.mode == 'RGBA', 'logo 32x32 RGBA ' + x['id_proposto'])
    ck((caminho.parent / (caminho.name + '.import')).exists(), '.import do logo ' + x['id_proposto'])
for nome in ['marca', 'vazio_cone'] + ['icone_' + k for k in ['busca', 'filtro', 'local', 'maleta', 'dinheiro', 'relogio', 'check', 'xis', 'voltar', 'estrela', 'pessoa', 'novo']]:
    ck((R / f'assets/art/linkadao/ui/{nome}.png').exists(), 'arte de interface ' + nome)

# Textos centralizados, sem marcas reais nos dados do jogo
for pid in ['candidatura_enviada', 'candidatura_duplicada', 'bloqueada', 'sem_resultado', 'vaga_encerrada']:
    p = textos['popups'].get(pid, {})
    ck(p.get('tipo') in {'erro', 'alerta', 'informacao', 'sucesso'} and p.get('titulo') and p.get('mensagem'), 'popup ' + pid)
ck(len(textos['caracteristicas_rpg_propostas']) == 12, '12 características propostas')
runtime = ''.join((R / 'data/linkadao' / f).read_text(encoding='utf-8') for f in ['empresas_v1.json', 'integracao_v1.json', 'identidade_v1.json', 'textos_v1.json'])
for r in ref:
    ck(f'"{r["referencia_criativa"]}"' not in runtime, 'marca real fora do runtime ' + r['referencia_criativa'])
ck((R / 'referencia/.gdignore').exists(), 'referencia/ fora da importação do Godot')

print(f'{n} verificações, {len(falhas)} falhas')
print(dict(collections.Counter(x['regiao_proposta'] for x in e)))
for f in falhas:
    print('FALHA:', f)
sys.exit(1 if falhas else 0)
