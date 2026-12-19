class_name PostoV1
extends RefCounted
## Resolvedor do posto de costas. Consulta o piloto V1, o lote V2A e o V2 modular.
## Os 10 defaults legados continuam nos ids antigos. O restante usa a pose V2 exata.
## Aparência desconhecida devolve vazio. Não escolhe um modelo parecido.

const CAMINHO := "res://assets/art/personagem/paper/posto_v1/manifesto.json"
const CAMINHO_V2A := "res://assets/art/personagem/paper/posto_v2a/manifesto.json"
const CAMINHO_V2 := "res://assets/art/personagem/paper/posto_v2/manifesto.json"
const PREFIXO := "posto_v1/"
const PREFIXO_V2A := "posto_v2a/"
const PREFIXO_V2 := "posto_v2/"
const ORDEM_CAMADAS: Array[String] = ["pele", "cabelo", "roupa", "calca", "calcado"]
const RECOLORIVEIS: Array[String] = ["pele", "cabelo", "roupa", "calca"]
const CABELOS_V2: Array[String] = ["careca", "curto", "longo", "cacheado"]
const SEXOS_V2: Array[String] = ["m", "f"]
const FISICOS_V2: Array[String] = ["magro", "medio", "musculoso", "gordo"]
const ALTURAS_V2: Array[String] = ["baixo", "medio", "alto"]
const ROUPAS_V2: Array[String] = ["camiseta", "moletom", "camisa"]

static var _manifesto: Dictionary = {}
static var _manifesto_v2a: Dictionary = {}
static var _manifesto_v2: Dictionary = {}


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		if lido is Dictionary:
			_manifesto = lido
	return _manifesto


static func manifesto_v2a() -> Dictionary:
	if _manifesto_v2a.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO_V2A))
		if lido is Dictionary:
			_manifesto_v2a = lido
	return _manifesto_v2a


static func manifesto_v2() -> Dictionary:
	if _manifesto_v2.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO_V2))
		if lido is Dictionary:
			_manifesto_v2 = lido
	return _manifesto_v2


static func peca_do_catalogo(roupa_manifesto: String) -> String:
	if roupa_manifesto == "social":
		return "camisa"
	return roupa_manifesto


static func roupa_do_manifesto(peca: String) -> String:
	if peca == "camisa":
		return "social"
	return peca


static func id_ausencia(valor: String) -> String:
	if valor == "" or valor == "sem" or valor == "nenhuma":
		return "nenhuma"
	return valor


static func cabelo_do_catalogo(cabelo: String) -> String:
	if cabelo == "raspado" or cabelo == "careca":
		return "careca"
	return cabelo


static func poses() -> Dictionary:
	var dados: Variant = manifesto().get("poses", {})
	if dados is Dictionary:
		return dados
	return {}


static func poses_v2a() -> Dictionary:
	var dados: Variant = manifesto_v2a().get("poses", {})
	if dados is Dictionary:
		return dados
	return {}


static func poses_v2() -> Dictionary:
	var dados: Variant = manifesto_v2().get("poses", {})
	if dados is Dictionary:
		return dados
	return {}


static func colecao_de(preset: String) -> String:
	if poses().has(preset):
		return "v1"
	if poses_v2a().has(preset):
		return "v2a"
	if poses_v2().has(preset):
		return "v2"
	return ""


static func pose(preset: String) -> Dictionary:
	var v1: Variant = poses().get(preset, {})
	if v1 is Dictionary and not (v1 as Dictionary).is_empty():
		return v1
	var v2a: Variant = poses_v2a().get(preset, {})
	if v2a is Dictionary and not (v2a as Dictionary).is_empty():
		return v2a
	var v2: Variant = poses_v2().get(preset, {})
	if v2 is Dictionary:
		return v2
	return {}


static func canvas_composicao() -> Vector2i:
	var par: Array = manifesto().get("canvas_composicao", [240, 256])
	return Vector2i(int(par[0]), int(par[1]))


static func canvas_personagem() -> Vector2i:
	var par: Array = manifesto().get("canvas_personagem", [128, 256])
	return Vector2i(int(par[0]), int(par[1]))


static func ancora_posto() -> Vector2i:
	var par: Array = manifesto().get("ancora_posto", [116, 244])
	return Vector2i(int(par[0]), int(par[1]))


static func ancora_pes() -> Vector2i:
	var par: Array = manifesto().get("ancora_pes", [64, 244])
	return Vector2i(int(par[0]), int(par[1]))


static func posicao_personagem(preset: String) -> Vector2i:
	var par: Array = pose(preset).get("posicao_top_left", [52, 0])
	return Vector2i(int(par[0]), int(par[1]))


static func ordem_composicao() -> Array[String]:
	var saida: Array[String] = []
	for item in manifesto().get("ordem_composicao", []):
		saida.append(str(item))
	return saida


static func mobilia() -> Dictionary:
	var dados: Variant = manifesto().get("mobilia", {})
	if dados is Dictionary:
		return dados
	return {}


static func quadro_base() -> String:
	return str(manifesto().get("animacao", {}).get("parado", "base"))


static func sequencia_digitacao() -> Array:
	var lista: Variant = manifesto().get("animacao", {}).get("digitando", [])
	if lista is Array:
		return lista
	return []


static func duracao_ciclo_ms() -> int:
	var total := 0
	for passo in sequencia_digitacao():
		if passo is Dictionary:
			total += int(passo.get("ms", 0))
	return total


static func quadro_no_tempo(digitando: bool, reduzir: bool, decorrido_ms: int) -> String:
	if not digitando or reduzir:
		return quadro_base()
	var ciclo := duracao_ciclo_ms()
	if ciclo <= 0:
		return quadro_base()
	var t := posmod(decorrido_ms, ciclo)
	var acumulado := 0
	for passo in sequencia_digitacao():
		if not (passo is Dictionary):
			continue
		acumulado += int(passo.get("ms", 0))
		if t < acumulado:
			return str(passo.get("frame", quadro_base()))
	return quadro_base()


static func relativo(caminho_manifesto: String) -> String:
	if caminho_manifesto == "":
		return ""
	if caminho_manifesto.begins_with(PREFIXO):
		return caminho_manifesto
	return PREFIXO + caminho_manifesto


static func raiz_quadro(preset: String, quadro: String) -> String:
	if colecao_de(preset) == "v2":
		var raiz := str(quadro_de(preset, quadro).get("raiz", "posto_v2"))
		if raiz.ends_with("/"):
			return raiz
		return raiz + "/"
	if colecao_de(preset) == "v2a":
		return PREFIXO_V2A
	return PREFIXO


static func relativo_personagem(preset: String, caminho_manifesto: String) -> String:
	if caminho_manifesto == "":
		return ""
	var prefixo := raiz_quadro(preset, quadro_base())
	if colecao_de(preset) != "v2":
		prefixo = PREFIXO_V2A if colecao_de(preset) == "v2a" else PREFIXO
	if caminho_manifesto.begins_with(prefixo) or caminho_manifesto.begins_with(PREFIXO) or caminho_manifesto.begins_with(PREFIXO_V2A) or caminho_manifesto.begins_with(PREFIXO_V2):
		return caminho_manifesto
	return prefixo + caminho_manifesto


static func relativo_v2(caminho_manifesto: String) -> String:
	if caminho_manifesto == "":
		return ""
	if caminho_manifesto.begins_with(PREFIXO_V2):
		return caminho_manifesto
	return PREFIXO_V2 + caminho_manifesto


static func quadro_de(preset: String, quadro: String) -> Dictionary:
	var frames: Variant = pose(preset).get("frames", {})
	if not (frames is Dictionary):
		return {}
	var dados: Variant = frames.get(quadro, {})
	if dados is Dictionary:
		return dados
	return {}


static func caminho_sprite(preset: String, quadro: String) -> String:
	var relativo_arquivo := str(quadro_de(preset, quadro).get("sprite", ""))
	if relativo_arquivo == "":
		return ""
	return raiz_quadro(preset, quadro) + relativo_arquivo if not relativo_arquivo.begins_with("posto_") else relativo_arquivo


static func caminho_camada(preset: String, quadro: String, nome: String) -> String:
	var camadas: Variant = quadro_de(preset, quadro).get("camadas", {})
	if not (camadas is Dictionary):
		return ""
	var relativo_arquivo := str(camadas.get(nome, ""))
	if relativo_arquivo == "":
		return ""
	return raiz_quadro(preset, quadro) + relativo_arquivo if not relativo_arquivo.begins_with("posto_") else relativo_arquivo


static func caminho_mascara(preset: String, quadro: String, nome: String) -> String:
	var mascaras: Variant = quadro_de(preset, quadro).get("mascaras", {})
	if not (mascaras is Dictionary):
		return ""
	var relativo_arquivo := str(mascaras.get(nome, ""))
	if relativo_arquivo == "":
		return ""
	return raiz_quadro(preset, quadro) + relativo_arquivo if not relativo_arquivo.begins_with("posto_") else relativo_arquivo


static func caminho_pele_sem_cabeca(preset: String, quadro: String) -> String:
	return relativo_v2(str(quadro_de(preset, quadro).get("pele_sem_cabeca", "")))


static func caminho_pele_sem_cabeca_mapa(preset: String, quadro: String) -> String:
	return relativo_v2(str(quadro_de(preset, quadro).get("pele_sem_cabeca_mapa", "")))


static func cabeca_v2(sexo: String, cabelo: String) -> Dictionary:
	var dados: Variant = manifesto_v2().get("cabecas", {}).get("%s_%s" % [sexo, cabelo_do_catalogo(cabelo)], {})
	if dados is Dictionary:
		return dados
	return {}


static func acessorio_v2(chave: String) -> Dictionary:
	var dados: Variant = manifesto_v2().get("acessorios", {}).get(chave, {})
	if dados is Dictionary:
		return dados
	return {}


static func ancora_cabeca(preset: String) -> Vector2i:
	var par: Array = pose(preset).get("ancora_pescoco", [32, 52])
	var ancora: Array = manifesto_v2().get("cabecas", {}).get("m_curto", {}).get("ancora", [32, 52])
	return Vector2i(int(par[0]) - int(ancora[0]), int(par[1]) - int(ancora[1]))


static func caminho_mobilia(nome: String) -> String:
	var item: Variant = mobilia().get(nome, {})
	if not (item is Dictionary):
		return ""
	return relativo(str(item.get("arquivo", "")))


static func arquivos_do_preset(preset: String) -> Array[String]:
	var lista: Array[String] = []
	var frames: Variant = pose(preset).get("frames", {})
	if frames is Dictionary:
		for quadro in frames:
			var dados: Variant = frames[quadro]
			if not (dados is Dictionary):
				continue
			lista.append(caminho_sprite(preset, str(quadro)))
			for nome in ORDEM_CAMADAS:
				lista.append(caminho_camada(preset, str(quadro), nome))
			for nome in RECOLORIVEIS:
				lista.append(caminho_mascara(preset, str(quadro), nome))
			if colecao_de(preset) == "v2":
				lista.append(caminho_pele_sem_cabeca(preset, str(quadro)))
				lista.append(caminho_pele_sem_cabeca_mapa(preset, str(quadro)))
	if colecao_de(preset) == "v2":
		var sexo := str(pose(preset).get("sexo", ""))
		for cabelo in CABELOS_V2:
			var cabeca := cabeca_v2(sexo, cabelo)
			lista.append(relativo_v2(str(cabeca.get("pele", ""))))
			lista.append(relativo_v2(str(cabeca.get("pele_mapa", ""))))
			if cabeca.get("cabelo", null) != null:
				lista.append(relativo_v2(str(cabeca.get("cabelo", ""))))
				lista.append(relativo_v2(str(cabeca.get("cabelo_mapa", ""))))
		if sexo == "m":
			for chave in ["m_barba_curta", "m_barba_longa", "m_bigode_bigode", "m_oculos_oculos"]:
				var item := acessorio_v2(chave)
				lista.append(relativo_v2(str(item.get("sprite", ""))))
				if item.has("mapa"):
					lista.append(relativo_v2(str(item.get("mapa", ""))))
		elif sexo == "f":
			lista.append(relativo_v2(str(acessorio_v2("f_oculos_oculos").get("sprite", ""))))
	for nome in mobilia():
		lista.append(caminho_mobilia(str(nome)))
	return lista


static func ausentes(preset: String) -> Array[String]:
	var faltas: Array[String] = []
	if pose(preset).is_empty():
		faltas.append(preset)
		return faltas
	for relativo_arquivo in arquivos_do_preset(preset):
		if relativo_arquivo == "" or not FileAccess.file_exists(CatalogoPaper.caminho(relativo_arquivo)):
			faltas.append(relativo_arquivo)
	return faltas


static func pronto(preset: String) -> bool:
	return pose(preset).size() > 0 and ausentes(preset).is_empty()


static func _tem_acessorio(aparencia: Dictionary) -> bool:
	if bool(aparencia.get("oculos", false)):
		return true
	if bool(aparencia.get("barba", false)):
		return true
	var estilo := str(aparencia.get("barba_estilo", "nenhuma"))
	return estilo != "" and estilo != "nenhuma"


static func _pose_bate(aparencia: Dictionary, dados: Dictionary) -> bool:
	if str(aparencia.get("sexo", "")) != str(dados.get("sexo", "")):
		return false
	if str(aparencia.get("corpo", "")) != str(dados.get("fisico", "")):
		return false
	if str(aparencia.get("altura", "")) != str(dados.get("altura", "")):
		return false
	if str(aparencia.get("peca", "")) != peca_do_catalogo(str(dados.get("roupa", ""))):
		return false
	if str(aparencia.get("cabelo", "")) != str(dados.get("cabelo", "")):
		return false
	if dados.has("oculos") and bool(aparencia.get("oculos", false)) != bool(dados.get("oculos", false)):
		return false
	if dados.has("barba"):
		var estilo := id_ausencia(str(aparencia.get("barba_estilo", "nenhuma")))
		if estilo != id_ausencia(str(dados.get("barba", "sem"))):
			return false
	if dados.has("bigode"):
		var estilo_bigode := str(aparencia.get("barba_estilo", "nenhuma"))
		var pede_ausencia := id_ausencia(str(dados.get("bigode", "sem"))) == "nenhuma"
		if pede_ausencia and estilo_bigode == "bigode":
			return false
		if not pede_ausencia and estilo_bigode != "bigode":
			return false
	return true


static func _preset_em(aparencia: Dictionary, colecao: Dictionary) -> String:
	for id in colecao:
		var dados: Variant = colecao[id]
		if not (dados is Dictionary):
			continue
		if not _pose_bate(aparencia, dados):
			continue
		if not pronto(str(id)):
			return ""
		return str(id)
	return ""


static func pose_v2_id(aparencia: Dictionary) -> String:
	var sexo := str(aparencia.get("sexo", ""))
	var fisico := str(aparencia.get("corpo", ""))
	var altura := str(aparencia.get("altura", ""))
	var roupa := roupa_do_manifesto(str(aparencia.get("peca", "")))
	if sexo not in SEXOS_V2 or fisico not in FISICOS_V2 or altura not in ALTURAS_V2:
		return ""
	if str(aparencia.get("peca", "")) not in ROUPAS_V2:
		return ""
	return "%s_%s_%s_%s" % [sexo, fisico, altura, roupa]


static func estilo_barba(aparencia: Dictionary) -> String:
	if str(aparencia.get("sexo", "m")) != "m":
		return "nenhuma"
	var estilo := str(aparencia.get("barba_estilo", ""))
	if estilo in ["", "nenhuma"] and bool(aparencia.get("barba", false)):
		return "curta"
	if estilo == "barba":
		return "curta"
	return estilo if estilo != "" else "nenhuma"


static func _v2_suportada(aparencia: Dictionary) -> bool:
	var pose_id := pose_v2_id(aparencia)
	if pose_id == "" or not poses_v2().has(pose_id):
		return false
	var cabelo := cabelo_do_catalogo(str(aparencia.get("cabelo", "")))
	if cabelo not in CABELOS_V2:
		return false
	var sexo := str(aparencia.get("sexo", ""))
	var estilo := estilo_barba(aparencia)
	if sexo == "f" and (bool(aparencia.get("barba", false)) or str(aparencia.get("barba_estilo", "nenhuma")) not in ["", "nenhuma"]):
		return false
	if sexo == "f" and estilo != "nenhuma":
		return false
	if estilo not in ["nenhuma", "curta", "longa", "bigode"]:
		return false
	return pronto(pose_id)


static func usa_modular(preset: String, aparencia: Dictionary) -> bool:
	if colecao_de(preset) != "v2":
		return false
	var dados := pose(preset)
	if cabelo_do_catalogo(str(aparencia.get("cabelo", ""))) != str(dados.get("cabelo_padrao", "")):
		return true
	if bool(aparencia.get("oculos", false)):
		return true
	return estilo_barba(aparencia) != "nenhuma"


## Devolve o id do preset ou "". Não aproxima outro modelo.
static func preset_de(aparencia: Dictionary) -> String:
	if not _tem_acessorio(aparencia):
		var v1 := _preset_em(aparencia, poses())
		if v1 != "":
			return v1
		var v2a := _preset_em(aparencia, poses_v2a())
		if v2a != "":
			return v2a
	if _v2_suportada(aparencia):
		return pose_v2_id(aparencia)
	return ""


static func aparencia_demo(preset: String, cores: Dictionary = {}) -> Dictionary:
	var dados: Dictionary = pose(preset)
	var cabelo := str(dados.get("cabelo", dados.get("cabelo_padrao", "")))
	var saida := {
		"sexo": str(dados.get("sexo", preset)),
		"corpo": str(dados.get("fisico", "medio")),
		"altura": str(dados.get("altura", "medio")),
		"peca": peca_do_catalogo(str(dados.get("roupa", ""))),
		"cabelo": cabelo,
		"oculos": false,
		"barba": false,
		"barba_estilo": "nenhuma",
		"pele": str(cores.get("pele", "f2b48a")),
		"cor_cabelo": str(cores.get("cor_cabelo", "3b2418")),
		"cor_roupa": str(cores.get("cor_roupa", "e0475a")),
		"cor_calca": str(cores.get("cor_calca", "34508a")),
		"cores_personalizadas": [],
	}
	if cores.has("cores_personalizadas") and cores["cores_personalizadas"] is Array:
		saida["cores_personalizadas"] = (cores["cores_personalizadas"] as Array).duplicate()
	return saida


static func chave_cor(nome_camada: String) -> String:
	match nome_camada:
		"pele":
			return "pele"
		"cabelo":
			return "cor_cabelo"
		"roupa":
			return "cor_roupa"
		"calca":
			return "cor_calca"
	return ""


static func rotulo_preset(preset: String) -> String:
	var dados := pose(preset)
	if dados.is_empty():
		return preset
	var sexo := "M" if str(dados.get("sexo", "")) == "m" else "F"
	if colecao_de(preset) == "v1":
		return sexo
	if colecao_de(preset) == "v2":
		return "%s %s %s %s" % [sexo, str(dados.get("fisico", "")), str(dados.get("altura", "")), peca_do_catalogo(str(dados.get("roupa", "")))]
	return "%s %s" % [sexo, str(dados.get("fisico", preset))]


static func rotulo_colecao(preset: String) -> String:
	match colecao_de(preset):
		"v1":
			return "legado V1"
		"v2a":
			return "legado V2A"
		"v2":
			if pose(preset).has("legado"):
				return "V2 sobre geometria legada"
			return "V2"
	return ""
