class_name CatalogoCaminhadaV3A
extends RefCounted
## Piloto candidato de caminhada. Só resolve as duas aparências exatas.
## Não desenha, não move e não grava save. A fase vem da distância percorrida.

const MANIFESTO := "res://assets/art/personagem/paper/caminhada_v3a/manifesto.json"
const COBERTURA := "res://assets/art/personagem/paper/caminhada_v3a/cobertura.json"
const RAIZ := "caminhada_v3a/"
const DIRECOES: Array[String] = ["frente", "costas", "direita", "esquerda"]
const QUADROS := 4
const CADENCIA := 0.21
const VELOCIDADE_LATERAL := 180.0
const VELOCIDADE_VERTICAL := 64.0
const PRESETS: Array[String] = [
	"m_medio_medio_camiseta_curto",
	"f_medio_medio_camiseta_curto",
]

static var _manifesto: Dictionary = {}
static var _cobertura: Array = []


static func manifesto() -> Dictionary:
	if _manifesto.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO))
		if typeof(lido) == TYPE_DICTIONARY:
			_manifesto = lido
	return _manifesto


static func cobertura() -> Array:
	if _cobertura.is_empty():
		var lido: Variant = JSON.parse_string(FileAccess.get_file_as_string(COBERTURA))
		if typeof(lido) == TYPE_ARRAY:
			_cobertura = lido
	return _cobertura


static func recarregar() -> void:
	_manifesto = {}
	_cobertura = []
	manifesto()
	cobertura()


static func aparencia_piloto(sexo: String) -> Dictionary:
	var s := "f" if sexo == "f" else "m"
	return {
		"sexo": s,
		"corpo": "medio",
		"altura": "medio",
		"cabelo": "curto",
		"peca": "camiseta",
		"oculos": false,
		"barba": false,
		"barba_estilo": "nenhuma",
		"cores_personalizadas": [],
		"expressao": "neutro",
	}


## Aparência cumulativa: geometria, cabelo curto, Pintada e sem acessório.
## Fora disso devolve vazio. Não troca por outro preset.
static func preset_de(aparencia: Dictionary) -> String:
	var sexo := str(aparencia.get("sexo", ""))
	if sexo not in ["m", "f"]:
		return ""
	if str(aparencia.get("corpo", "")) != "medio":
		return ""
	if str(aparencia.get("altura", "")) != "medio":
		return ""
	if str(aparencia.get("peca", "")) != "camiseta":
		return ""
	if str(aparencia.get("cabelo", "")) != "curto":
		return ""
	if bool(aparencia.get("oculos", false)):
		return ""
	if bool(aparencia.get("barba", false)):
		return ""
	var estilo := str(aparencia.get("barba_estilo", "nenhuma"))
	if estilo not in ["", "nenhuma"]:
		return ""
	if not _pintada(aparencia):
		return ""
	var id := "%s_medio_medio_camiseta_curto" % sexo
	if not PRESETS.has(id):
		return ""
	if not FileAccess.file_exists(CatalogoPaper.caminho(relativo_corpo(id, 0))):
		return ""
	return id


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


static func direcao_do_vetor(vetor: Vector2) -> String:
	if absf(vetor.x) >= absf(vetor.y):
		return "direita" if vetor.x >= 0.0 else "esquerda"
	return "frente" if vetor.y >= 0.0 else "costas"


static func avancar_fase(fase: float, distancia: float, vel: float) -> float:
	if vel <= 0.0 or distancia <= 0.0:
		return fase
	return fase + distancia / vel


static func quadro_de_fase(fase: float, reduzir: bool) -> int:
	if reduzir:
		return 0
	return int(floor(fase / CADENCIA)) % QUADROS


static func relativo_corpo(preset: String, quadro: int) -> String:
	return "%s%s/frente_corpo_vestido/%02d.png" % [RAIZ, preset, quadro]


static func relativo_direcao(preset: String, direcao: String, quadro: int) -> String:
	return "%s%s/%s/%02d.png" % [RAIZ, preset, direcao, quadro]


static func arquivos_do_preset(preset: String) -> Array[String]:
	var saida: Array[String] = []
	if not PRESETS.has(preset):
		return saida
	for i in QUADROS:
		saida.append(relativo_corpo(preset, i))
		for direcao in DIRECOES:
			saida.append(relativo_direcao(preset, direcao, i))
	return saida


static func ausentes(preset: String) -> Array[String]:
	var faltas: Array[String] = []
	for relativo in arquivos_do_preset(preset):
		if not CatalogoPaper.existe(relativo):
			faltas.append(relativo)
	return faltas
