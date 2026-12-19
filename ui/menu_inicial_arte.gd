class_name MenuInicialArte
extends Control
## Compositor visual do menu inicial. Sete camadas, três relógios independentes.
## Não lê save, não escolhe aparência e não grava quadro.

const DIR := "res://assets/art/menu/inicial_v2/"
const CAMINHO_MANIFESTO := DIR + "manifesto.json"
const IDS_CAMADAS := ["fundo", "livros", "caneca", "dev", "gato_corpo", "gato_rabo", "cafe_fumaca"]

var reduzir_forcado := false
var _camadas: Dictionary = {}
var _pausado := false
var _montado := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(844, 390)
	size = Vector2(844, 390)


func _ready() -> void:
	montar()
	atualizar_movimento()
	var configs := _settings()
	if configs != null and not configs.mudou.is_connected(atualizar_movimento):
		configs.mudou.connect(atualizar_movimento)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_pausado = true
	elif what == NOTIFICATION_UNPAUSED:
		_pausado = false
	elif what == NOTIFICATION_EXIT_TREE:
		set_process(false)
		_pausado = true


func _process(delta: float) -> void:
	avancar_ms(int(round(delta * 1000.0)))


func montar() -> void:
	if _montado:
		return
	_montado = true
	var bruto: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMINHO_MANIFESTO))
	if typeof(bruto) != TYPE_DICTIONARY:
		push_error("Manifesto do menu inicial ilegível.")
		return
	var manifesto: Dictionary = bruto
	var camadas: Array = manifesto.get("camadas", [])
	for item_bruto in camadas:
		if typeof(item_bruto) != TYPE_DICTIONARY:
			continue
		var item: Dictionary = item_bruto
		var id := str(item.get("id", ""))
		var sprite := TextureRect.new()
		sprite.name = id
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP
		var pos: Array = item.get("posicao", [0, 0])
		var tam: Array = item.get("tamanho", [0, 0])
		sprite.position = Vector2(int(pos[0]), int(pos[1]))
		sprite.size = Vector2(int(tam[0]), int(tam[1]))
		var texturas: Array[Texture2D] = []
		for arquivo in item.get("quadros", []):
			var tex: Texture2D = load(DIR + str(arquivo)) as Texture2D
			texturas.append(tex)
		if not texturas.is_empty():
			sprite.texture = texturas[0]
		add_child(sprite)
		var duracoes: Array[int] = []
		for d in item.get("duracoes_ms", []):
			duracoes.append(int(d))
		_camadas[id] = {
			"sprite": sprite,
			"texturas": texturas,
			"duracoes": duracoes,
			"t": 0,
			"indice": 0,
		}


func avancar_ms(ms: int) -> void:
	if not _montado:
		montar()
	if _pausado or (is_inside_tree() and get_tree().paused):
		return
	if _reduzir():
		_fixar_quadro_zero()
		return
	if ms <= 0:
		return
	for id in ["dev", "gato_rabo", "cafe_fumaca"]:
		_avancar_trilha(id, ms)


func reiniciar() -> void:
	_fixar_quadro_zero()


func quadro_atual(id: String) -> int:
	if not _camadas.has(id):
		return -1
	return int(_camadas[id]["indice"])


func quantidade_camadas() -> int:
	return _camadas.size()


func atualizar_movimento() -> void:
	if _reduzir():
		_fixar_quadro_zero()
		set_process(false)
	else:
		set_process(is_inside_tree())


func texturas_carregadas() -> bool:
	if _camadas.size() != IDS_CAMADAS.size():
		return false
	for id in IDS_CAMADAS:
		if not _camadas.has(id):
			return false
		var texturas: Array = _camadas[id]["texturas"]
		if texturas.is_empty():
			return false
		for tex in texturas:
			if tex == null:
				return false
	return true


func _avancar_trilha(id: String, ms: int) -> void:
	if not _camadas.has(id):
		return
	var camada: Dictionary = _camadas[id]
	var duracoes: Array = camada["duracoes"]
	if duracoes.size() <= 1:
		return
	var total := 0
	for d in duracoes:
		total += int(d)
	if total <= 0:
		return
	var t: int = int(camada["t"]) + ms
	t = t % total
	camada["t"] = t
	var indice := _indice_no_tempo(duracoes, t)
	if indice != int(camada["indice"]):
		camada["indice"] = indice
		var sprite: TextureRect = camada["sprite"]
		var texturas: Array = camada["texturas"]
		sprite.texture = texturas[indice]
	_camadas[id] = camada


func _indice_no_tempo(duracoes: Array, t: int) -> int:
	var restante := t
	var indice := 0
	while indice < duracoes.size() - 1 and restante >= int(duracoes[indice]):
		restante -= int(duracoes[indice])
		indice += 1
	return indice


func _settings() -> Node:
	if not is_inside_tree():
		return null
	return get_node_or_null("/root/Settings")


func _reduzir() -> bool:
	if reduzir_forcado:
		return true
	var configs := _settings()
	if configs != null and bool(configs.reduzir_movimento):
		return true
	return false


func _fixar_quadro_zero() -> void:
	for id in _camadas:
		var camada: Dictionary = _camadas[id]
		camada["t"] = 0
		camada["indice"] = 0
		var texturas: Array = camada["texturas"]
		if not texturas.is_empty():
			var sprite: TextureRect = camada["sprite"]
			sprite.texture = texturas[0]
		_camadas[id] = camada
