class_name CatalogoPaper
extends RefCounted
## Caminhos do paper doll. Arquivo ausente não é trocado por outro.

const _ROTULOS := {
	"careca": "Careca",
	"curto": "Curto",
	"longo": "Longo",
	"cacheado": "Cacheado",
	"camiseta": "Camiseta",
	"moletom": "Moletom",
	"camisa": "Social",
}


static func caminho(relativo: String) -> String:
	return ContratoPersonagem.RAIZ + relativo


static func existe(relativo: String) -> bool:
	return relativo != "" and FileAccess.file_exists(caminho(relativo))


static func ausentes() -> Array[String]:
	var lista: Array[String] = []
	for relativo in ContratoPersonagem.obrigatorios():
		var nome := str(relativo)
		if not existe(nome):
			lista.append(nome)
	return lista


static func prova_pronta() -> bool:
	return ausentes().is_empty()


## Arquivos que a combinação escolhida pede e que ainda não existem.
## Careca, sem barba e sem óculos não pedem PNG.
static func faltas_da_combinacao(aparencia: Dictionary) -> Array[String]:
	var faltas: Array[String] = []
	var pedido := camadas_de(aparencia)
	for nome in [
		"corpo", "cabeca", "cabelo_tras", "cabelo_frente",
		"calca", "calcado", "roupa", "oculos", "barba", "bigode",
	]:
		var relativo := str(pedido.get(nome, ""))
		if relativo != "" and not existe(relativo):
			faltas.append(relativo)
	var cabelo := str(aparencia.get("cabelo", ""))
	if cabelo not in ["careca", "raspado", "curto", "longo", "cacheado"]:
		faltas.append("corte " + cabelo)
	return faltas


## Corpo, cabeça, cabelo aplicável, roupa, calça e calçado.
## Óculos e barba entram somente quando estão ligados.
static func combinacao_pronta(aparencia: Dictionary) -> bool:
	return faltas_da_combinacao(aparencia).is_empty()


const COLECAO_JSON := "res://assets/art/personagem/paper/colecao_aprovada/colecao.json"
const EXPANSAO_JSON := "res://assets/art/personagem/paper/colecao_aprovada/expansao_corpos.json"
const CABELOS_JSON := "res://assets/art/personagem/paper/colecao_aprovada/expansao_cabelos.json"
const EXPRESSOES_JSON := "res://assets/art/personagem/paper/colecao_aprovada/expansao_expressoes.json"
const ANIMACOES_JSON := "res://assets/art/personagem/paper/colecao_aprovada/expansao_animacoes_rosto.json"
const RESPIRACAO_JSON := "res://assets/art/personagem/paper/colecao_aprovada/expansao_respiracao.json"

static var _colecao: Dictionary = {}
static var _expansao: Dictionary = {}
static var _looks: Dictionary = {}
static var _cabelos_extra: Dictionary = {}
static var _expressoes: Dictionary = {}
static var _animacoes: Dictionary = {}
static var _respiracao: Dictionary = {}
static var _respiracao_looks: Dictionary = {}


static func colecao() -> Dictionary:
	if _colecao.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(COLECAO_JSON))
		if lido is Dictionary:
			_colecao = lido
	return _colecao


static func _rel_colecao(relativo: String) -> String:
	if relativo == "":
		return ""
	return "colecao_aprovada/" + relativo


static func _peca_da_colecao(peca: String) -> String:
	if peca == "camisa":
		return "social"
	if peca in ["camiseta", "moletom"]:
		return peca
	return ""


static func expansao() -> Dictionary:
	if _expansao.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(EXPANSAO_JSON))
		if lido is Dictionary:
			_expansao = lido
			for item in _expansao.get("looks", []):
				if item is Dictionary:
					var chave := "%s|%s|%s|%s" % [item.get("sexo", ""), item.get("corpo", ""), item.get("altura", ""), item.get("roupa", "")]
					_looks[chave] = item
	return _expansao


static func deslocamento_cabeca(altura_id: String, respiracao: String = "base") -> int:
	var mapa: Dictionary = expansao().get("deslocamento_cabeca_y", {})
	var base := int(mapa.get(altura_id, 0))
	if respiracao != "inspirar":
		return base
	return base + deslocamento_inspirar()


static func respiracao() -> Dictionary:
	if _respiracao.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(RESPIRACAO_JSON))
		if lido is Dictionary:
			_respiracao = lido
			for item in _respiracao.get("looks", []):
				if item is Dictionary:
					var chave := "%s|%s|%s|%s" % [item.get("sexo", ""), item.get("corpo", ""), item.get("altura", ""), item.get("roupa", "")]
					_respiracao_looks[chave] = item
	return _respiracao


static func sequencia_respiracao() -> Array:
	var lista: Array = respiracao().get("sequencia", [])
	return lista


static func deslocamento_inspirar() -> int:
	return int(respiracao().get("estados", {}).get("inspirar", {}).get("deslocamento_cabeca_y", -1))


static func linha_transicao(sexo: String, peca: String, corpo_id: String, altura_id: String) -> int:
	respiracao()
	var id := _peca_da_colecao(peca)
	var achado: Variant = _respiracao_looks.get("%s|%s|%s|%s" % [sexo, corpo_id, altura_id, id], {})
	if achado is Dictionary:
		return int(achado.get("linha_transicao_y", -1))
	return -1


static func _look_respiracao(sexo: String, peca: String, corpo_id: String, altura_id: String) -> Dictionary:
	respiracao()
	var id := _peca_da_colecao(peca)
	if id == "":
		return {}
	var achado: Variant = _respiracao_looks.get("%s|%s|%s|%s" % [sexo, corpo_id, altura_id, id], {})
	if achado is Dictionary:
		return achado
	return {}


static func camadas_deslocadas() -> Array:
	var lista: Array = expansao().get("camadas_deslocadas", [])
	return lista


static func _look_expansao(sexo: String, peca: String, corpo_id: String, altura_id: String) -> Dictionary:
	expansao()
	var id := _peca_da_colecao(peca)
	if id == "":
		return {}
	var achado: Variant = _looks.get("%s|%s|%s|%s" % [sexo, corpo_id, altura_id, id], {})
	if achado is Dictionary:
		return achado
	return {}


## Corpo visível, roupa, calça e calçado do mesmo conjunto. Não mistura peças de roupas diferentes.
static func conjunto(sexo: String, peca: String, corpo_id: String, altura_id: String) -> Dictionary:
	var look := _look_expansao(sexo, peca, corpo_id, altura_id)
	if not look.is_empty():
		var arquivos: Dictionary = look.get("arquivos", {})
		return {
			"corpo": _rel_colecao(str(arquivos.get("corpo", ""))),
			"calca": _rel_colecao(str(arquivos.get("calca", ""))),
			"calcado": _rel_colecao(str(arquivos.get("calcado", ""))),
			"roupa": _rel_colecao(str(arquivos.get("roupa", ""))),
		}
	return {
		"corpo": "corpos/%s_%s_%s.png" % [sexo, corpo_id, altura_id],
		"calca": "calcas/%s_%s_%s.png" % [sexo, corpo_id, altura_id],
		"calcado": "calcados/%s_%s_%s.png" % [sexo, corpo_id, altura_id],
		"roupa": "roupas/%s_%s_%s_%s.png" % [peca, sexo, corpo_id, altura_id],
	}


static func corpo(sexo: String, corpo_id: String, altura_id: String) -> String:
	return str(conjunto(sexo, "camiseta", corpo_id, altura_id)["corpo"])


static func cabeca(sexo: String) -> String:
	var mapa: Dictionary = colecao().get("personalizacao", {}).get("cabecas", {})
	var relativo := str(mapa.get(sexo, ""))
	if relativo != "":
		return _rel_colecao(relativo)
	return "cabecas/%s.png" % sexo


static func expressoes() -> Dictionary:
	if _expressoes.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(EXPRESSOES_JSON))
		if lido is Dictionary:
			_expressoes = lido
	return _expressoes


## Uma cabeça só. Arquivo ausente volta para o neutro já aprovado.
static func cabeca_da_expressao(sexo: String, expressao: String) -> String:
	var id := Expressoes.para_visual(expressao)
	if id == "neutro":
		return cabeca(sexo)
	var mapa: Dictionary = expressoes().get("expressoes", {}).get(sexo, {}).get(id, {})
	var relativo := _rel_colecao(str(mapa.get("cabeca", "")))
	if relativo != "" and existe(relativo):
		return relativo
	return cabeca(sexo)


static func animacoes_rosto() -> Dictionary:
	if _animacoes.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(ANIMACOES_JSON))
		if lido is Dictionary:
			_animacoes = lido
	return _animacoes


static func sequencia_rosto(modo: String) -> Array:
	var lista: Array = animacoes_rosto().get(modo, {}).get("sequencia", [])
	return lista


static func intervalo_piscar() -> Vector2:
	var faixa: Array = animacoes_rosto().get("piscar", {}).get("intervalo_ms", [2500, 5500])
	if faixa.size() < 2:
		return Vector2(2500, 5500)
	return Vector2(float(faixa[0]), float(faixa[1]))


## Quadro base é a cabeça da expressão. Os outros trocam só esse arquivo.
static func cabeca_do_quadro(sexo: String, expressao: String, quadro: String) -> String:
	var base := cabeca_da_expressao(sexo, expressao)
	if quadro == "" or quadro == "base":
		return base
	var id := Expressoes.para_visual(expressao)
	var info: Dictionary = animacoes_rosto().get("rostos", {}).get(sexo, {}).get(id, {}).get(quadro, {})
	var relativo := _rel_colecao(str(info.get("cabeca", "")))
	if relativo != "" and existe(relativo):
		return relativo
	return base


static func expressao_disponivel(sexo: String, expressao: String) -> bool:
	var id := Expressoes.para_visual(expressao)
	if id == "neutro":
		return existe(cabeca(sexo))
	var mapa: Dictionary = expressoes().get("expressoes", {}).get(sexo, {}).get(id, {})
	var relativo := _rel_colecao(str(mapa.get("cabeca", "")))
	return relativo != "" and existe(relativo)


static func cabelos_extra() -> Dictionary:
	if _cabelos_extra.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(CABELOS_JSON))
		if lido is Dictionary:
			_cabelos_extra = lido
	return _cabelos_extra


static func _cabelo_extra(sexo: String, cabelo: String, camada: String) -> String:
	var mapa: Dictionary = cabelos_extra().get("cabelos", {}).get(sexo, {}).get(cabelo, {})
	var relativo := str(mapa.get(camada, ""))
	if relativo == "":
		return ""
	return _rel_colecao(relativo)


static func _cabelo_frontal_v2(sexo: String, cabelo: String, camada: String) -> String:
	if cabelo not in ["longo", "cacheado"]:
		return ""
	var pasta := "frente" if camada == "cabelo_frente" else "traseira"
	var relativo := "cabelos_frontais_v2/%s/%s_%s.png" % [pasta, sexo, cabelo]
	if existe(relativo):
		return relativo
	return ""


static func cabelo_frente(sexo: String, cabelo: String) -> String:
	var revisado := _cabelo_frontal_v2(sexo, cabelo, "cabelo_frente")
	if revisado != "":
		return revisado
	var extra := _cabelo_extra(sexo, cabelo, "cabelo_frente")
	if extra != "":
		return extra
	if cabelo == "curto":
		var mapa: Dictionary = colecao().get("personalizacao", {}).get("cabelos", {}).get(sexo, {})
		var relativo := str(mapa.get("curto", ""))
		if relativo != "":
			return _rel_colecao(relativo)
	if cabelo not in ["curto", "longo", "cacheado"]:
		return ""
	return "cabelos/frente/%s_%s.png" % [sexo, cabelo]


static func cabelo_tras(sexo: String, cabelo: String) -> String:
	var revisado := _cabelo_frontal_v2(sexo, cabelo, "cabelo_tras")
	if revisado != "":
		return revisado
	var extra := _cabelo_extra(sexo, cabelo, "cabelo_tras")
	if extra != "":
		return extra
	if cabelo not in ["longo", "cacheado"]:
		return ""
	return "cabelos/tras/%s_%s.png" % [sexo, cabelo]


static func roupa(peca: String, sexo: String, corpo_id: String, altura_id: String) -> String:
	return str(conjunto(sexo, peca, corpo_id, altura_id)["roupa"])


static func calca(sexo: String, corpo_id: String, altura_id: String) -> String:
	return str(conjunto(sexo, "camiseta", corpo_id, altura_id)["calca"])


static func calcado(sexo: String, corpo_id: String, altura_id: String) -> String:
	return str(conjunto(sexo, "camiseta", corpo_id, altura_id)["calcado"])


static func oculos(ligado: bool, sexo: String = "m") -> String:
	if not ligado:
		return ""
	var mapa: Dictionary = colecao().get("personalizacao", {}).get("oculos", {})
	var chave := "f" if sexo == "f" else "m"
	var relativo := str(mapa.get(chave, ""))
	if relativo != "":
		return _rel_colecao(relativo)
	if sexo == "f":
		return "acessorios/oculos_f.png"
	return "acessorios/oculos.png"


static func barba(sexo: String, ligada: bool) -> String:
	if sexo != "m" or not ligada:
		return ""
	return _rel_colecao("barbas/m_curta.png")


static func _estilo_facial(aparencia: Dictionary) -> String:
	if str(aparencia.get("sexo", "m")) != "m":
		return "nenhuma"
	var estilo := str(aparencia.get("barba_estilo", ""))
	if estilo in ["", "nenhuma"] and bool(aparencia.get("barba", false)):
		return "curta"
	if estilo == "barba":
		return "curta"
	return estilo


static func barba_de(aparencia: Dictionary) -> String:
	var estilo := _estilo_facial(aparencia)
	if estilo == "curta":
		return _rel_colecao(str(colecao().get("personalizacao", {}).get("barbas", {}).get("curta", "")))
	if estilo == "longa":
		return _rel_colecao(str(colecao().get("personalizacao", {}).get("barbas", {}).get("longa", "")))
	if estilo == "cavanhaque":
		return "barbas/m_cavanhaque.png"
	return ""


static func bigode_de(aparencia: Dictionary) -> String:
	if _estilo_facial(aparencia) != "bigode":
		return ""
	return _rel_colecao(str(colecao().get("personalizacao", {}).get("bigodes", {}).get("classico", "")))


static func camadas_de(aparencia: Dictionary) -> Dictionary:
	var sexo := str(aparencia.get("sexo", "m"))
	var corpo_id := str(aparencia.get("corpo", "medio"))
	var altura_id := str(aparencia.get("altura", "medio"))
	var cabelo := str(aparencia.get("cabelo", "curto"))
	var peca := str(aparencia.get("peca", "camiseta"))
	var jogo := conjunto(sexo, peca, corpo_id, altura_id)
	var corpo_png := str(jogo["corpo"])
	var roupa_png := str(jogo["roupa"])
	if str(aparencia.get("respiracao", "base")) == "inspirar":
		var inspira: Dictionary = _look_respiracao(sexo, peca, corpo_id, altura_id).get("inspirar", {})
		var corpo_novo := _rel_colecao(str(inspira.get("corpo", "")))
		var roupa_nova := _rel_colecao(str(inspira.get("roupa", "")))
		if corpo_novo != "" and existe(corpo_novo):
			corpo_png = corpo_novo
		if roupa_nova != "" and existe(roupa_nova):
			roupa_png = roupa_nova
	return {
		"corpo": corpo_png,
		"cabeca": cabeca_do_quadro(sexo, str(aparencia.get("expressao", "neutro")), str(aparencia.get("quadro_rosto", "base"))),
		"calca": str(jogo["calca"]),
		"calcado": str(jogo["calcado"]),
		"roupa": roupa_png,
		"cabelo_frente": cabelo_frente(sexo, cabelo),
		"cabelo_tras": cabelo_tras(sexo, cabelo),
		"oculos": oculos(bool(aparencia.get("oculos", false)), sexo),
		"barba": barba_de(aparencia),
		"olhos": "",
		"sobrancelhas": "",
		"boca": "",
		"bigode": bigode_de(aparencia),
		"acessorio": "",
	}


static func cabelo_disponivel(sexo: String, cabelo: String) -> bool:
	if cabelo == "careca":
		return true
	var frente := cabelo_frente(sexo, cabelo)
	if not existe(frente):
		return false
	var tras := cabelo_tras(sexo, cabelo)
	return tras == "" or existe(tras)


## [id, rótulo, o PNG existe]. Opção sem arquivo continua na lista.
static func opcoes_cabelo(sexo: String) -> Array:
	var saida: Array = []
	for id in ["careca", "curto", "longo", "cacheado"]:
		saida.append([id, _ROTULOS[id], cabelo_disponivel(sexo, id)])
	return saida


static func opcoes_peca(sexo: String, corpo_id: String, altura_id: String) -> Array:
	var saida: Array = []
	for id in ["camiseta", "moletom", "camisa"]:
		var jogo := conjunto(sexo, id, corpo_id, altura_id)
		var pronto := existe(str(jogo["roupa"])) and existe(str(jogo["corpo"])) and existe(str(jogo["calca"])) and existe(str(jogo["calcado"]))
		saida.append([id, _ROTULOS[id], pronto])
	return saida


static func opcoes_barba() -> Array:
	return [
		["nenhuma", "Sem", true],
		["curta", "Curta", existe(barba("m", true))],
		["longa", "Longa", existe(_rel_colecao(str(colecao().get("personalizacao", {}).get("barbas", {}).get("longa", ""))))],
		["bigode", "Bigode", existe(_rel_colecao(str(colecao().get("personalizacao", {}).get("bigodes", {}).get("classico", ""))))],
	]


static func _conjunto_completo(sexo: String, corpo_id: String, altura_id: String) -> bool:
	for peca in ["camiseta", "moletom", "camisa"]:
		var jogo := conjunto(sexo, peca, corpo_id, altura_id)
		for camada in ["corpo", "roupa", "calca", "calcado"]:
			if not existe(str(jogo[camada])):
				return false
	return true


static func opcoes_corpo(sexo: String, altura_id: String) -> Array:
	var saida: Array = []
	for item in Catalogo.CORPOS:
		var id := str(item[0])
		saida.append([id, str(item[1]), _conjunto_completo(sexo, id, altura_id)])
	return saida


static func opcoes_altura(sexo: String, corpo_id: String) -> Array:
	var saida: Array = []
	for item in Catalogo.ALTURAS:
		var id := str(item[0])
		saida.append([id, str(item[1]), _conjunto_completo(sexo, corpo_id, id)])
	return saida
