class_name CatalogoLinkadao
extends RefCounted
## Catálogo das empresas fictícias do Linkadão (data/linkadao/).
## Só lê dados: empresas, identidade visual, ligação com as regras atuais e textos.
## Nenhum efeito de gameplay sai daqui. Vantagens e desvantagens são texto.
##
## empresas_v1.json   catálogo satírico (60 empresas, 9 regiões propostas)
## integracao_v1.json setor → tipo de empresa do GeradorVagas, perfil → stack, região → grupo do jogo
## identidade_v1.json cor, iniciais e logo de cada empresa (tools/gerar_identidade_linkadao.py)
## textos_v1.json     todo texto de interface e de sátira do app

const CAMINHO_EMPRESAS := "res://data/linkadao/empresas_v1.json"
const CAMINHO_INTEGRACAO := "res://data/linkadao/integracao_v1.json"
const CAMINHO_IDENTIDADE := "res://data/linkadao/identidade_v1.json"
const CAMINHO_TEXTOS := "res://data/linkadao/textos_v1.json"
const ESTADO_JOGAVEL := "mapear_catalogo_atual"

static var _empresas: Array = []
static var _integracao: Dictionary = {}
static var _identidade: Dictionary = {}
static var _textos: Dictionary = {}


static func empresas() -> Array:
	if _empresas.is_empty():
		var dados := _ler(CAMINHO_EMPRESAS)
		_empresas = dados.get("empresas", [])
	return _empresas


static func integracao() -> Dictionary:
	if _integracao.is_empty():
		_integracao = _ler(CAMINHO_INTEGRACAO)
	return _integracao


static func textos() -> Dictionary:
	if _textos.is_empty():
		_textos = _ler(CAMINHO_TEXTOS)
	return _textos


static func empresa(id: String) -> Dictionary:
	for e in empresas():
		if e.get("id_proposto", "") == id:
			return e
	return {}


## Grupo de região do jogo (brasil, latam, eua, europa) ou "" para expansão futura.
static func grupo_da_empresa(e: Dictionary) -> String:
	if e.get("estado_regiao", "") != ESTADO_JOGAVEL:
		return ""
	return str(integracao().get("regiao_grupo", {}).get(e.get("regiao_proposta", ""), ""))


## Empresas que podem aparecer no feed de quem mora nesse grupo de região.
## Regiões ainda inexistentes no jogo nunca entram.
static func para_grupo(grupo: String) -> Array:
	var lista: Array = []
	for e in empresas():
		if grupo_da_empresa(e) == grupo and Catalogo.REGIOES.has(grupo):
			lista.append(e)
	return lista


## Tipo de empresa do GeradorVagas (contrato, salário, resposta e ghosting já existentes).
static func tipo_da_empresa(e: Dictionary) -> String:
	var tipo := str(integracao().get("setor_tipo", {}).get(e.get("setor", ""), "startup"))
	return tipo if GeradorVagas.TIPOS.has(tipo) else "startup"


## Stacks do jogo que a empresa contrata, a partir dos perfis propostos.
## Perfil sem stack no jogo (QA, Suporte...) é ignorado; sem nenhuma, vale qualquer stack.
static func stacks_da_empresa(e: Dictionary) -> Array:
	var mapa: Dictionary = integracao().get("perfil_stack", {})
	var lista: Array = []
	for perfil in e.get("perfis_propostos", []):
		var stack := str(mapa.get(perfil, ""))
		if GeradorVagas.TITULOS.has(stack) and not lista.has(stack):
			lista.append(stack)
	return lista if not lista.is_empty() else GeradorVagas.TITULOS.keys()


static func identidade(id: String) -> Dictionary:
	if _identidade.is_empty():
		_identidade = _ler(CAMINHO_IDENTIDADE).get("empresas", {})
	return _identidade.get(id, {})


static func logo(id: String) -> Texture2D:
	var caminho := str(identidade(id).get("logo", ""))
	if caminho.is_empty() or not ResourceLoader.exists(caminho):
		return null
	return load(caminho)


## Texto do catálogo por caminho com pontos: texto("popups.candidatura_enviada.titulo").
static func texto(caminho: String, padrao := "") -> String:
	var no: Variant = textos()
	for parte in caminho.split("."):
		if typeof(no) != TYPE_DICTIONARY or not no.has(parte):
			return padrao
		no = no[parte]
	return str(no) if typeof(no) == TYPE_STRING else padrao


static func popup(id: String) -> Dictionary:
	return textos().get("popups", {}).get(id, {})


static func _ler(caminho: String) -> Dictionary:
	var dados: Variant = null
	if ResourceLoader.exists(caminho):
		var recurso = load(caminho)
		if recurso is JSON:
			dados = recurso.data
	if dados == null and FileAccess.file_exists(caminho):
		dados = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if typeof(dados) != TYPE_DICTIONARY:
		push_error("Catálogo do Linkadão ilegível: %s" % caminho)
		return {}
	return dados
