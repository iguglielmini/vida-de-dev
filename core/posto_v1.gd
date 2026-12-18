class_name PostoV1
extends RefCounted
## Resolvedor do piloto de posto. Só os dois presets do manifesto têm arte.
## Aparência divergente devolve vazio. Não escolhe um modelo parecido.

const CAMINHO := "res://assets/art/personagem/paper/posto_v1/manifesto.json"
const PREFIXO := "posto_v1/"
const ORDEM_CAMADAS: Array[String] = ["pele", "cabelo", "roupa", "calca", "calcado"]
const RECOLORIVEIS: Array[String] = ["pele", "cabelo", "roupa", "calca"]

static var _manifesto: Dictionary = {}


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var lido = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO))
		if lido is Dictionary:
			_manifesto = lido
	return _manifesto


static func peca_do_catalogo(roupa_manifesto: String) -> String:
	if roupa_manifesto == "social":
		return "camisa"
	return roupa_manifesto


static func poses() -> Dictionary:
	var dados: Variant = manifesto().get("poses", {})
	if dados is Dictionary:
		return dados
	return {}


static func pose(preset: String) -> Dictionary:
	var dados: Variant = poses().get(preset, {})
	if dados is Dictionary:
		return dados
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


static func quadro_de(preset: String, quadro: String) -> Dictionary:
	var frames: Variant = pose(preset).get("frames", {})
	if not (frames is Dictionary):
		return {}
	var dados: Variant = frames.get(quadro, {})
	if dados is Dictionary:
		return dados
	return {}


static func caminho_sprite(preset: String, quadro: String) -> String:
	return relativo(str(quadro_de(preset, quadro).get("sprite", "")))


static func caminho_camada(preset: String, quadro: String, nome: String) -> String:
	var camadas: Variant = quadro_de(preset, quadro).get("camadas", {})
	if not (camadas is Dictionary):
		return ""
	return relativo(str(camadas.get(nome, "")))


static func caminho_mascara(preset: String, quadro: String, nome: String) -> String:
	var mascaras: Variant = quadro_de(preset, quadro).get("mascaras", {})
	if not (mascaras is Dictionary):
		return ""
	return relativo(str(mascaras.get(nome, "")))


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


## Devolve "m", "f" ou "". Não aproxima outro preset.
static func preset_de(aparencia: Dictionary) -> String:
	if _tem_acessorio(aparencia):
		return ""
	for id in poses():
		var dados: Dictionary = pose(str(id))
		if str(aparencia.get("sexo", "")) != str(dados.get("sexo", "")):
			continue
		if str(aparencia.get("corpo", "")) != str(dados.get("fisico", "")):
			continue
		if str(aparencia.get("altura", "")) != str(dados.get("altura", "")):
			continue
		if str(aparencia.get("peca", "")) != peca_do_catalogo(str(dados.get("roupa", ""))):
			continue
		if str(aparencia.get("cabelo", "")) != str(dados.get("cabelo", "")):
			continue
		if not pronto(str(id)):
			return ""
		return str(id)
	return ""


static func aparencia_demo(preset: String, cores: Dictionary = {}) -> Dictionary:
	var dados: Dictionary = pose(preset)
	var saida := {
		"sexo": str(dados.get("sexo", preset)),
		"corpo": str(dados.get("fisico", "medio")),
		"altura": str(dados.get("altura", "medio")),
		"peca": peca_do_catalogo(str(dados.get("roupa", ""))),
		"cabelo": str(dados.get("cabelo", "")),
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
