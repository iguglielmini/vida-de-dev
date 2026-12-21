class_name CatalogoCaminhadaV3B
extends RefCounted
## Aparência exata candidata da caminhada V3B.1. Sem recoloração e sem troca de preset.

const MANIFESTO := "res://assets/art/personagem/paper/caminhada_v3b/manifesto.json"
const COBERTURA := "res://assets/art/personagem/paper/caminhada_v3b/cobertura.json"
const RAIZ := "caminhada_v3b/"
const PRESET := "m_medio_medio_camiseta_curto_barba_longa_oculos_pintada"
const DIRECOES: Array[String] = ["frente", "costas", "direita", "esquerda"]
const QUADROS := 4
const CADENCIA := 0.21
const VELOCIDADE_LATERAL := 180.0
const VELOCIDADE_VERTICAL := 64.0

static var _manifesto: Dictionary = {}
static var _cobertura: Dictionary = {}


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO))
		if typeof(lido) == TYPE_DICTIONARY:
			_manifesto = lido
	return _manifesto


static func cobertura() -> Dictionary:
	if _cobertura.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(COBERTURA))
		if typeof(lido) == TYPE_DICTIONARY:
			_cobertura = lido
	return _cobertura


static func recarregar() -> void:
	_manifesto = {}
	_cobertura = {}
	manifesto()
	cobertura()


static func aparencia_piloto() -> Dictionary:
	return {
		"sexo": "m",
		"corpo": "medio",
		"altura": "medio",
		"cabelo": "curto",
		"peca": "camiseta",
		"oculos": true,
		"barba": true,
		"barba_estilo": "longa",
		"cores_personalizadas": [],
		"expressao": "neutro",
	}


static func preset_de(aparencia: Dictionary) -> String:
	if str(aparencia.get("sexo", "")) != "m":
		return ""
	if str(aparencia.get("corpo", "")) != "medio":
		return ""
	if str(aparencia.get("altura", "")) != "medio":
		return ""
	if str(aparencia.get("peca", "")) != "camiseta":
		return ""
	if str(aparencia.get("cabelo", "")) != "curto":
		return ""
	if not bool(aparencia.get("oculos", false)):
		return ""
	var estilo := str(aparencia.get("barba_estilo", ""))
	if estilo != "longa":
		return ""
	if not _pintada(aparencia):
		return ""
	if not FileAccess.file_exists(CatalogoPaper.caminho(relativo_direcao("frente", 0))):
		return ""
	return PRESET


static func _pintada(aparencia: Dictionary) -> bool:
	if not aparencia.has("cores_personalizadas"):
		return true
	var lista: Variant = aparencia["cores_personalizadas"]
	if not (lista is Array):
		return false
	return (lista as Array).is_empty()


static func velocidade(direcao: String) -> float:
	if direcao in ["direita", "esquerda"]:
		return VELOCIDADE_LATERAL
	return VELOCIDADE_VERTICAL


static func relativo_direcao(direcao: String, quadro: int) -> String:
	return "%s%s/%02d.png" % [RAIZ, direcao, quadro]


static func relativo_repouso(direcao: String) -> String:
	return "%srepouso/%s.png" % [RAIZ, direcao]


static func relativo_alcance() -> String:
	return "%scontato/alcance_esquerda.png" % RAIZ


static func arquivos() -> Array[String]:
	var saida: Array[String] = []
	for direcao in DIRECOES:
		saida.append(relativo_repouso(direcao))
		for i in QUADROS:
			saida.append(relativo_direcao(direcao, i))
	saida.append(relativo_alcance())
	saida.append("%scontato/alcance_00.png" % RAIZ)
	saida.append("%scontato/alcance_01.png" % RAIZ)
	return saida


static func ausentes() -> Array[String]:
	var faltas: Array[String] = []
	for relativo in arquivos():
		if not CatalogoPaper.existe(relativo):
			faltas.append(relativo)
	return faltas
