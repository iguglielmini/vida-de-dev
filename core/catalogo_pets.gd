class_name CatalogoPets
extends RefCounted
## Resolvedor único da arte dos pets.
## As chaves de gameplay vêm de Catalogo.RACAS. O manifesto V2 usa chaves artísticas.
## A única diferença é peixe (save) e peixinho (arquivo). Sem pet não tem textura.

const PASTA_V2 := "res://assets/art/pets/v2/"
const PASTA_ANTIGA := "res://assets/art/pets/"
const TAMANHO_SPRITE := Vector2(128, 112)
const TAMANHO_ICONE := Vector2(80, 80)
const ANCORA := Vector2(64, 104)
const TAMANHO_FALLBACK_PALCO := Vector2(124, 96)
const TAMANHO_FALLBACK_CASA := Vector2(88, 68)
const PE_FALLBACK_CASA := 60.0

## Id real da raça -> chave artística do manifesto V2.
const MAPA_ARTE := {
	"caramelo": "caramelo",
	"pug": "pug",
	"golden": "golden",
	"salsicha": "salsicha",
	"laranja": "laranja",
	"frajola": "frajola",
	"siames": "siames",
	"persa": "persa",
	"peixe": "peixinho",
}

static var _texturas: Dictionary = {}
static var _diagnosticos: Array[String] = []
## Só para teste de fallback. Não ligar em cena.
static var simular_ausencia_v2 := false


static func chave_arte(raca: String) -> String:
	return str(MAPA_ARTE.get(raca, ""))


static func ids_reais() -> Array[String]:
	var ids: Array[String] = []
	for tipo in ["peixe", "gato", "cachorro"]:
		for item in Catalogo.RACAS[tipo]:
			ids.append(str(item["id"]))
	return ids


static func caminho_sprite_v2(raca: String) -> String:
	var chave := chave_arte(raca)
	if chave == "":
		return ""
	return PASTA_V2 + "sprites/%s.png" % chave


static func caminho_icone_v2(raca: String) -> String:
	var chave := chave_arte(raca)
	if chave == "":
		return ""
	return PASTA_V2 + "icones/%s.png" % chave


static func caminho_antigo(raca: String) -> String:
	if raca == "":
		return ""
	return PASTA_ANTIGA + "%s.png" % raca


static func sprite_v2(raca: String) -> bool:
	return _v2_disponivel(caminho_sprite_v2(raca))


static func icone_v2(raca: String) -> bool:
	return _v2_disponivel(caminho_icone_v2(raca))


static func sprite(raca: String) -> Texture2D:
	return _resolver(raca, "sprite")


static func icone(raca: String) -> Texture2D:
	return _resolver(raca, "icone")


static func diagnosticos() -> Array[String]:
	return _diagnosticos.duplicate()


static func limpar_cache() -> void:
	_texturas.clear()
	_diagnosticos.clear()


static func _resolver(raca: String, tipo: String) -> Texture2D:
	if raca == "":
		return null
	var chave_cache := "%s:%s" % [tipo, raca]
	if _texturas.has(chave_cache) and not simular_ausencia_v2:
		return _texturas[chave_cache]
	var caminho_v2 := caminho_sprite_v2(raca) if tipo == "sprite" else caminho_icone_v2(raca)
	var textura: Texture2D = null
	if _v2_disponivel(caminho_v2):
		textura = load(caminho_v2) as Texture2D
	if textura == null:
		var antigo := caminho_antigo(raca)
		if antigo != "" and _arquivo_existe(antigo):
			_registrar("Pets V2 ausente para %s (%s). Usando %s." % [raca, tipo, antigo])
			textura = load(antigo) as Texture2D
		else:
			_registrar("Pet sem textura: %s (%s)." % [raca, tipo])
	if not simular_ausencia_v2:
		_texturas[chave_cache] = textura
	return textura


static func _v2_disponivel(caminho: String) -> bool:
	if simular_ausencia_v2 or caminho == "":
		return false
	return _arquivo_existe(caminho)


static func _arquivo_existe(caminho: String) -> bool:
	return ResourceLoader.exists(caminho) or FileAccess.file_exists(caminho)


static func _registrar(texto: String) -> void:
	if texto in _diagnosticos:
		return
	_diagnosticos.append(texto)
	push_warning(texto)
