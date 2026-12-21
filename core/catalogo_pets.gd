class_name CatalogoPets
extends RefCounted
## Resolvedor único da arte dos pets.
## As chaves de gameplay vêm de Catalogo.RACAS. O manifesto V2 usa chaves artísticas.
## A única diferença é peixe (save) e peixinho (arquivo). Sem pet não tem textura.

const PASTA_V2 := "res://assets/art/pets/v2/"
const PASTA_ANIM := "res://assets/art/pets/v2_anim/"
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

## Ações visuais autorizadas por espécie. Não cria regra de gameplay.
const ACOES_POR_TIPO := {
	"cachorro": ["parado", "andar", "latir", "comer", "beber", "carinho", "dormir"],
	"gato": ["parado", "andar", "miar", "comer", "beber", "carinho", "dormir"],
	"peixe": ["parado", "nadar", "comer", "observar"],
}
const ACOES_COM_POTE := ["comer", "beber"]

static var _texturas: Dictionary = {}
static var _quadros: Dictionary = {}
static var _diagnosticos: Array[String] = []
## Só para teste de fallback. Não ligar em cena.
static var simular_ausencia_v2 := false
static var simular_ausencia_anim := false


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
	_quadros.clear()
	_diagnosticos.clear()


static func tipo_de(raca: String) -> String:
	for tipo in ["peixe", "gato", "cachorro"]:
		for item in Catalogo.RACAS[tipo]:
			if str(item["id"]) == raca:
				return tipo
	return ""


static func acoes_de(tipo: String) -> Array[String]:
	var lista: Array[String] = []
	for acao in ACOES_POR_TIPO.get(tipo, []):
		lista.append(str(acao))
	return lista


static func acao_permitida(tipo: String, acao: String) -> bool:
	return acao in acoes_de(tipo)


static func orientacao(raca: String) -> String:
	var tipo := tipo_de(raca)
	if tipo == "cachorro":
		return "esquerda"
	if tipo == "gato":
		return "direita"
	if tipo == "peixe":
		return "bidirecional"
	return ""


static func caminho_sprite_frames(raca: String) -> String:
	var chave := chave_arte(raca)
	if chave == "":
		return ""
	return PASTA_ANIM + "%s/animacoes.tres" % chave


static func animacao_pronta(raca: String) -> bool:
	if simular_ausencia_anim or simular_ausencia_v2:
		return false
	var caminho := caminho_sprite_frames(raca)
	return caminho != "" and _arquivo_existe(caminho)


static func sprite_frames(raca: String) -> SpriteFrames:
	if raca == "":
		return null
	if _quadros.has(raca) and not simular_ausencia_anim and not simular_ausencia_v2:
		return _quadros[raca]
	var quadros: SpriteFrames = null
	if animacao_pronta(raca):
		quadros = load(caminho_sprite_frames(raca)) as SpriteFrames
	if quadros == null and raca != "":
		_registrar("Animação V2 ausente para %s. Usando sprite estático." % raca)
	if not simular_ausencia_anim and not simular_ausencia_v2:
		_quadros[raca] = quadros
	return quadros


static func acao_na_cena(tipo: String, acao: String, pote_na_cena: bool) -> String:
	if not acao_permitida(tipo, acao):
		return ""
	if tipo != "peixe" and pote_na_cena and acao in ACOES_COM_POTE:
		return acao + "_sem_pote"
	return acao


static func usa_pote_incorporado(tipo: String, acao: String, pote_na_cena: bool) -> bool:
	return tipo != "peixe" and acao in ACOES_COM_POTE and not pote_na_cena


static func descanso(tipo: String, reduzir: bool) -> String:
	if tipo == "peixe" and not reduzir:
		return "nadar"
	return "parado"


static func acao_cuidado(tipo: String) -> String:
	if tipo == "peixe":
		return "observar"
	if tipo in ["cachorro", "gato"]:
		return "carinho"
	return ""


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
