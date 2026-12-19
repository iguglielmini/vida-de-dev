class_name PostoTrabalho
extends Control
## Organiza a mobília V1 e a FiguraPersonagem de costas. V1, V2A e V2 usam o mesmo compositor.
## Escala 1. Não estica. Não grava quadro no save.

static var _texturas: Dictionary = {}
static var _montagens: Dictionary = {}

var figura: FiguraPersonagem
var _marcas: Control
var _preset := ""
var _quadro := "base"
var _digitando := false
var _decorrido_ms := 0
var _aparencia: Dictionary = {}
var _ligados: Dictionary = {}
var _ancoras := false
var reduzir_forcado := false
var _demo := false
var _pausado := false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var canvas := PostoV1.canvas_composicao()
	custom_minimum_size = Vector2(canvas)
	size = Vector2(canvas)
	clip_contents = true


func _ready() -> void:
	_montar_mobilia()
	figura = FiguraPersonagem.new()
	add_child(figura)
	_marcas = MarcasPosto.new()
	_marcas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marcas.size = size
	add_child(_marcas)
	_reordenar()
	_aplicar_quadro()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:
		_pausado = true
	elif what == NOTIFICATION_UNPAUSED:
		_pausado = false


func _process(delta: float) -> void:
	avancar(delta)


func avancar(delta: float) -> void:
	if _pausado or (is_inside_tree() and get_tree().paused):
		return
	if not _digitando or _reduzir():
		if _quadro != PostoV1.quadro_base() or _decorrido_ms != 0:
			_decorrido_ms = 0
			_quadro = PostoV1.quadro_base()
			_aplicar_quadro()
		return
	_decorrido_ms += int(round(delta * 1000.0))
	var proximo := PostoV1.quadro_no_tempo(true, false, _decorrido_ms)
	if proximo != _quadro:
		_quadro = proximo
		_aplicar_quadro()


func definir(aparencia: Dictionary, digitando: bool = false, ligados: Dictionary = {}, demo: bool = false) -> bool:
	_aparencia = aparencia.duplicate(true)
	_ligados = ligados.duplicate()
	_demo = demo
	_digitando = digitando
	if not digitando or _reduzir():
		_decorrido_ms = 0
		_quadro = PostoV1.quadro_base()
	var preset := PostoV1.preset_de(_aparencia)
	if preset == "":
		_preset = ""
		visible = false
		return false
	_preset = preset
	visible = true
	_aplicar_quadro()
	return true


func definir_digitando(ligado: bool) -> void:
	_digitando = ligado
	if not ligado or _reduzir():
		_decorrido_ms = 0
		_quadro = PostoV1.quadro_base()
		_aplicar_quadro()


func definir_ancoras(ligado: bool) -> void:
	_ancoras = ligado
	if _marcas != null:
		_marcas.set("visivel", ligado)
		_marcas.queue_redraw()


func quadro_atual() -> String:
	return _quadro


func preset_atual() -> String:
	return _preset


func usa_demo() -> bool:
	return _demo


func _reduzir() -> bool:
	if reduzir_forcado:
		return true
	if not is_inside_tree():
		return false
	var configs := get_node_or_null("/root/Settings")
	if configs == null:
		return false
	return bool(configs.get("reduzir_movimento"))


func _montar_mobilia() -> void:
	for nome in PostoV1.ordem_composicao():
		if str(nome) == "personagem":
			continue
		var item: Variant = PostoV1.mobilia().get(str(nome), {})
		if not (item is Dictionary):
			continue
		var peca := TextureRect.new()
		peca.name = str(nome)
		peca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		peca.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		peca.stretch_mode = TextureRect.STRETCH_KEEP
		peca.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pos: Array = item.get("posicao_top_left", [0, 0])
		var tam: Array = item.get("tamanho", [0, 0])
		peca.position = Vector2(int(pos[0]), int(pos[1]))
		peca.size = Vector2(int(tam[0]), int(tam[1]))
		peca.texture = _textura(PostoV1.caminho_mobilia(str(nome)))
		add_child(peca)


func _reordenar() -> void:
	var indice := 0
	for nome in PostoV1.ordem_composicao():
		var no: Node = figura if str(nome) == "personagem" else get_node_or_null(str(nome))
		if no == null:
			continue
		move_child(no, indice)
		indice += 1
	if _marcas != null:
		move_child(_marcas, get_child_count() - 1)


func _aplicar_quadro() -> void:
	if figura == null or _preset == "":
		return
	var pos := PostoV1.posicao_personagem(_preset)
	figura.position = Vector2(pos)
	figura.definir_posto(_aparencia, _quadro, _ligados)
	if _marcas != null:
		_marcas.set("preset", _preset)
		_marcas.queue_redraw()


static func _todas_ligadas(ligados: Dictionary) -> bool:
	for nome in PostoV1.ORDEM_CAMADAS:
		if ligados.has(nome) and not bool(ligados[nome]):
			return false
	return true


static func _precisa_camadas(aparencia: Dictionary, ligados: Dictionary) -> bool:
	if not _todas_ligadas(ligados):
		return true
	for nome in PostoV1.RECOLORIVEIS:
		if _cor_da_camada(nome, aparencia).a > 0.0:
			return true
	return false


static func _cor_da_camada(nome: String, aparencia: Dictionary) -> Color:
	var chave := PostoV1.chave_cor(nome)
	if chave == "":
		return Color(0, 0, 0, 0)
	if aparencia.has("cores_personalizadas"):
		var lista: Variant = aparencia["cores_personalizadas"]
		if not (lista is Array) or not (chave in lista):
			return Color(0, 0, 0, 0)
	var hex := str(aparencia.get(chave, ""))
	if hex == "":
		return Color(0, 0, 0, 0)
	return Color.html(hex)


static func montar_personagem(preset: String, quadro: String, aparencia: Dictionary, ligados: Dictionary = {}) -> Dictionary:
	var chave := _chave_montagem(preset, quadro, aparencia, ligados)
	if _montagens.has(chave):
		var guardado: Dictionary = _montagens[chave]
		return {
			"imagem": guardado["imagem"],
			"ausentes": (guardado["ausentes"] as Array).duplicate(),
			"usou_camadas": bool(guardado["usou_camadas"]),
			"usou_sprite": bool(guardado["usou_sprite"]),
		}
	var canvas := PostoV1.canvas_personagem()
	var ausentes: Array[String] = []
	var usou_camadas := false
	var usou_sprite := false
	var imagem := Image.create_empty(canvas.x, canvas.y, false, Image.FORMAT_RGBA8)
	if not PostoV1.pronto(preset) or PostoV1.quadro_de(preset, quadro).is_empty():
		ausentes.append(preset if preset != "" else "preset")
	elif PostoV1.usa_modular(preset, aparencia):
		usou_camadas = true
		_montar_modular(imagem, preset, quadro, aparencia, ligados, canvas, ausentes)
	elif _precisa_camadas(aparencia, ligados):
		usou_camadas = true
		for nome in PostoV1.ORDEM_CAMADAS:
			if ligados.has(nome) and not bool(ligados[nome]):
				continue
			var relativo := PostoV1.caminho_camada(preset, quadro, nome)
			var parte := PaperDoll.carregar(relativo)
			if parte.get_width() != canvas.x or parte.get_height() != canvas.y:
				ausentes.append(relativo)
				continue
			var cor := _cor_da_camada(nome, aparencia)
			if cor.a > 0.0:
				var mapa := PaperDoll.carregar(PostoV1.caminho_mascara(preset, quadro, nome))
				if mapa.get_width() == canvas.x and mapa.get_height() == canvas.y:
					parte = PaperDoll.recolorir(parte, mapa, cor)
				else:
					ausentes.append(PostoV1.caminho_mascara(preset, quadro, nome))
			imagem.blend_rect(parte, Rect2i(0, 0, canvas.x, canvas.y), Vector2i.ZERO)
	else:
		usou_sprite = true
		var relativo_sprite := PostoV1.caminho_sprite(preset, quadro)
		var sprite := PaperDoll.carregar(relativo_sprite)
		if sprite.get_width() != canvas.x or sprite.get_height() != canvas.y:
			ausentes.append(relativo_sprite)
		else:
			imagem = sprite
	var resultado := {
		"imagem": imagem,
		"ausentes": ausentes,
		"usou_camadas": usou_camadas,
		"usou_sprite": usou_sprite,
	}
	_montagens[chave] = {
		"imagem": imagem,
		"ausentes": ausentes.duplicate(),
		"usou_camadas": usou_camadas,
		"usou_sprite": usou_sprite,
	}
	return resultado


static func textura_personagem(preset: String, quadro: String, aparencia: Dictionary, ligados: Dictionary = {}) -> Texture2D:
	var chave := _chave_montagem(preset, quadro, aparencia, ligados)
	if _texturas.has(chave):
		return _texturas[chave]
	var resultado := montar_personagem(preset, quadro, aparencia, ligados)
	var img: Image = resultado["imagem"]
	var tex := ImageTexture.create_from_image(img)
	_texturas[chave] = tex
	return tex


static func _textura(relativo: String) -> Texture2D:
	if _texturas.has(relativo):
		return _texturas[relativo]
	var img := PaperDoll.carregar(relativo)
	if img.get_width() <= 0:
		return null
	var tex := ImageTexture.create_from_image(img)
	_texturas[relativo] = tex
	return tex


static func _montar_modular(imagem: Image, preset: String, quadro: String, aparencia: Dictionary, ligados: Dictionary, canvas: Vector2i, ausentes: Array[String]) -> void:
	if _camada_ligada(ligados, "pele"):
		_colar(imagem, PostoV1.caminho_pele_sem_cabeca(preset, quadro), PostoV1.caminho_pele_sem_cabeca_mapa(preset, quadro), _cor_da_camada("pele", aparencia), Vector2i.ZERO, canvas, ausentes)
	for nome in ["roupa", "calca", "calcado"]:
		if not _camada_ligada(ligados, nome):
			continue
		_colar(imagem, PostoV1.caminho_camada(preset, quadro, nome), PostoV1.caminho_mascara(preset, quadro, nome), _cor_da_camada(nome, aparencia), Vector2i.ZERO, canvas, ausentes)
	var origem := PostoV1.ancora_cabeca(preset)
	var sexo := str(aparencia.get("sexo", "m"))
	var cabelo := PostoV1.cabelo_do_catalogo(str(aparencia.get("cabelo", "")))
	var cabeca := PostoV1.cabeca_v2(sexo, cabelo)
	if _camada_ligada(ligados, "pele"):
		_colar(imagem, PostoV1.relativo_v2(str(cabeca.get("pele", ""))), PostoV1.relativo_v2(str(cabeca.get("pele_mapa", ""))), _cor_da_camada("pele", aparencia), origem, Vector2i(64, 64), ausentes)
	if _camada_ligada(ligados, "cabelo") and cabeca.get("cabelo", null) != null:
		_colar(imagem, PostoV1.relativo_v2(str(cabeca.get("cabelo", ""))), PostoV1.relativo_v2(str(cabeca.get("cabelo_mapa", ""))), _cor_da_camada("cabelo", aparencia), origem, Vector2i(64, 64), ausentes)
	var estilo := PostoV1.estilo_barba(aparencia)
	if estilo == "curta":
		_colar_acessorio(imagem, "m_barba_curta", cabelo, aparencia, origem, ausentes)
	elif estilo == "longa":
		_colar_acessorio(imagem, "m_barba_longa", cabelo, aparencia, origem, ausentes)
	elif estilo == "bigode":
		_colar_acessorio(imagem, "m_bigode_bigode", cabelo, aparencia, origem, ausentes)
	if bool(aparencia.get("oculos", false)):
		_colar_acessorio(imagem, "%s_oculos_oculos" % sexo, cabelo, aparencia, origem, ausentes)


static func _camada_ligada(ligados: Dictionary, nome: String) -> bool:
	return not ligados.has(nome) or bool(ligados[nome])


static func _colar_acessorio(imagem: Image, chave: String, cabelo: String, aparencia: Dictionary, origem: Vector2i, ausentes: Array[String]) -> void:
	var item := PostoV1.acessorio_v2(chave)
	var desloc: Array = item.get("deslocamento_por_cabelo", {}).get(cabelo, [0, 0])
	var pos := origem + Vector2i(int(desloc[0]), int(desloc[1]))
	var mapa := PostoV1.relativo_v2(str(item.get("mapa", ""))) if item.has("mapa") else ""
	var cor := Color(0, 0, 0, 0)
	if str(item.get("tipo", "")) != "oculos":
		cor = _cor_da_camada("cabelo", aparencia)
	_colar(imagem, PostoV1.relativo_v2(str(item.get("sprite", ""))), mapa, cor, pos, Vector2i(64, 64), ausentes)


static func _colar(imagem: Image, relativo: String, mascara: String, cor: Color, pos: Vector2i, tamanho: Vector2i, ausentes: Array[String]) -> void:
	var parte := PaperDoll.carregar(relativo)
	if parte.get_width() != tamanho.x or parte.get_height() != tamanho.y:
		ausentes.append(relativo)
		return
	if cor.a > 0.0 and mascara != "":
		var mapa := PaperDoll.carregar(mascara)
		if mapa.get_width() == tamanho.x and mapa.get_height() == tamanho.y:
			parte = PaperDoll.recolorir(parte, mapa, cor)
		else:
			ausentes.append(mascara)
	imagem.blend_rect(parte, Rect2i(0, 0, tamanho.x, tamanho.y), pos)


static func _chave_montagem(preset: String, quadro: String, aparencia: Dictionary, ligados: Dictionary) -> String:
	var partes: PackedStringArray = PackedStringArray()
	partes.append("%s/%s" % [preset, quadro])
	partes.append(str(aparencia.get("sexo", "")))
	partes.append(PostoV1.cabelo_do_catalogo(str(aparencia.get("cabelo", ""))))
	partes.append(PostoV1.estilo_barba(aparencia))
	partes.append("1" if bool(aparencia.get("oculos", false)) else "0")
	for nome in PostoV1.ORDEM_CAMADAS:
		var ligado := not ligados.has(nome) or bool(ligados[nome])
		var cor := _cor_da_camada(nome, aparencia)
		var chave_cor := "-" if cor.a == 0.0 else cor.to_html(false)
		partes.append("%s:%s:%s" % [nome, "1" if ligado else "0", chave_cor])
	return "|".join(partes)


class MarcasPosto extends Control:
	var visivel := false
	var preset := "m"

	func _draw() -> void:
		if not visivel:
			return
		var posto := PostoV1.ancora_posto()
		_cruz(Vector2(posto), Paleta.VERMELHO)
		var pes := PostoV1.ancora_pes()
		var origem := PostoV1.posicao_personagem(preset)
		_cruz(Vector2(origem + pes), Paleta.AMARELO)
		for nome in PostoV1.mobilia():
			var item: Dictionary = PostoV1.mobilia()[nome]
			var pos: Array = item.get("posicao_top_left", [0, 0])
			_cruz(Vector2(int(pos[0]), int(pos[1])), Paleta.VERDE)

	func _cruz(ponto: Vector2, cor: Color) -> void:
		draw_line(ponto + Vector2(-4, 0), ponto + Vector2(4, 0), cor)
		draw_line(ponto + Vector2(0, -4), ponto + Vector2(0, 4), cor)
