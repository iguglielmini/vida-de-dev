class_name CatalogoCaminhadaV3B
extends RefCounted
## Aparência exata candidata da caminhada V3B.1. Sem recoloração e sem troca de preset.
## Variantes de físico e altura (VARIANTES) usam a mesma pose com o corpo ajustado,
## geradas por tools/gerar_caminhada_v3b_variante.py.

const MANIFESTO := "res://assets/art/personagem/paper/caminhada_v3b/manifesto.json"
const COBERTURA := "res://assets/art/personagem/paper/caminhada_v3b/cobertura.json"
const RAIZ := "caminhada_v3b/"
const PRESET := "m_medio_medio_camiseta_curto_barba_longa_oculos_pintada"
## "físico|altura" → preset e pasta. A primeira é a arte original; as outras, derivadas.
const VARIANTES := {
	"medio|medio": {"preset": PRESET, "raiz": "caminhada_v3b/"},
	"gordo|alto": {"preset": "m_gordo_alto_camiseta_curto_barba_longa_oculos_pintada", "raiz": "caminhada_v3b_gordo_alto/"},
}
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
	var chave := "%s|%s" % [str(aparencia.get("corpo", "")), str(aparencia.get("altura", ""))]
	if not VARIANTES.has(chave):
		return ""
	var preset := str(VARIANTES[chave]["preset"])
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
	if not FileAccess.file_exists(CatalogoPaper.caminho(relativo_direcao("frente", 0, preset))):
		return ""
	return preset


static func presets() -> Array[String]:
	var lista: Array[String] = []
	for v in VARIANTES.values():
		lista.append(str(v["preset"]))
	return lista


static func raiz(preset: String = PRESET) -> String:
	for v in VARIANTES.values():
		if v["preset"] == preset:
			return str(v["raiz"])
	return RAIZ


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


static func relativo_direcao(direcao: String, quadro: int, preset: String = PRESET) -> String:
	return "%s%s/%02d.png" % [raiz(preset), direcao, quadro]


static func relativo_repouso(direcao: String, preset: String = PRESET) -> String:
	return "%srepouso/%s.png" % [raiz(preset), direcao]


static func relativo_alcance(preset: String = PRESET) -> String:
	return "%scontato/alcance_esquerda.png" % raiz(preset)


static func arquivos(preset: String = PRESET) -> Array[String]:
	var saida: Array[String] = []
	for direcao in DIRECOES:
		saida.append(relativo_repouso(direcao, preset))
		for i in QUADROS:
			saida.append(relativo_direcao(direcao, i, preset))
	saida.append(relativo_alcance(preset))
	saida.append("%scontato/alcance_00.png" % raiz(preset))
	saida.append("%scontato/alcance_01.png" % raiz(preset))
	return saida


static func ausentes(preset: String = PRESET) -> Array[String]:
	var faltas: Array[String] = []
	for relativo in arquivos(preset):
		if not CatalogoPaper.existe(relativo):
			faltas.append(relativo)
	return faltas
