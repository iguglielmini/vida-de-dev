class_name CompositorMoradia
extends Control
## Compõe paisagem, estrutura, mobília, porta e iluminação da moradia.
## Personagem e pet ficam no Moradores irmão. Sem segundo relógio e sem escala de figura.

var moradia := "quitinete"
var layout: Dictionary = {}
var grupo := "brasil"
var lugar := "Paraíba"
var minuto := 7 * 60
var mostrar_ancoras := false
var mostrar_circulacao := false

var _raiz: Control
var _luz: Color = Color.WHITE
var _periodo := "manha"
var _regiao_id := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = CatalogoMoradiasV1.PALCO
	size = CatalogoMoradiasV1.PALCO
	if layout.is_empty():
		layout = CatalogoMoradiasV1.layout_inicial()
	_montar()


func configurar(nova_moradia: String, novo_layout: Dictionary, novo_grupo: String, novo_lugar: String, novo_minuto: int) -> void:
	moradia = nova_moradia
	layout = novo_layout.duplicate(true)
	grupo = novo_grupo
	lugar = novo_lugar
	minuto = novo_minuto
	if is_inside_tree():
		_montar()


func aplicar_estado(s: GameState) -> void:
	if s == null:
		return
	configurar(moradia, layout, s.regiao_grupo, s.regiao_lugar, s.minuto)


func definir_ancoras(ligadas: bool) -> void:
	mostrar_ancoras = ligadas
	if is_inside_tree():
		_montar()


func definir_circulacao(ligada: bool) -> void:
	mostrar_circulacao = ligada
	if is_inside_tree():
		_montar()


func periodo_atual() -> String:
	return _periodo


func regiao_atual() -> String:
	return _regiao_id


func cor_atual() -> Color:
	return _luz


func _montar() -> void:
	for filho in get_children():
		remove_child(filho)
		filho.free()
	_periodo = CatalogoMoradiasV1.periodo_de(minuto)
	_regiao_id = CatalogoMoradiasV1.id_regiao(grupo, lugar)
	_luz = CatalogoMoradiasV1.cor_periodo(_periodo)
	_raiz = Control.new()
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.size = CatalogoMoradiasV1.PALCO
	add_child(_raiz)
	_montar_estrutura()
	_montar_janelas()
	_montar_moveis()
	_montar_porta()
	_montar_guias()


func _montar_estrutura() -> void:
	var sala := CatalogoMoradiasV1.estrutura(moradia)
	if sala.is_empty():
		return
	var fundo := ColorRect.new()
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.color = Paleta.TINTA
	fundo.size = CatalogoMoradiasV1.PALCO
	_raiz.add_child(fundo)
	var tex := _textura(str(sala.get("arquivo", "")))
	if tex == null:
		return
	var img := TextureRect.new()
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.texture = tex
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.size = CatalogoMoradiasV1.PALCO
	img.modulate = _luz
	_raiz.add_child(img)


func _montar_janelas() -> void:
	var sala := CatalogoMoradiasV1.estrutura(moradia)
	var caminho := CatalogoMoradiasV1.caminho_paisagem(_regiao_id, _periodo)
	var paisagem := _textura(caminho) if caminho != "" else null
	for janela in sala.get("janelas", []):
		var panorama: Array = janela.get("panorama", [0, 0, 0, 0])
		var pano_pos := CatalogoMoradiasV1.para_palco(Vector2(int(panorama[0]), int(panorama[1])))
		var pano_tam := CatalogoMoradiasV1.tamanho_palco(Vector2(int(panorama[2]), int(panorama[3])))
		for vidro in janela.get("vidros", []):
			var clip := Control.new()
			clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			clip.clip_contents = true
			clip.position = CatalogoMoradiasV1.para_palco(Vector2(int(vidro[0]), int(vidro[1])))
			clip.size = CatalogoMoradiasV1.tamanho_palco(Vector2(int(vidro[2]), int(vidro[3])))
			_raiz.add_child(clip)
			if paisagem == null:
				var neutro := ColorRect.new()
				neutro.mouse_filter = Control.MOUSE_FILTER_IGNORE
				neutro.color = Paleta.AZUL_NOITE
				neutro.size = clip.size
				clip.add_child(neutro)
				continue
			var vista := TextureRect.new()
			vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
			vista.texture = paisagem
			vista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			vista.stretch_mode = TextureRect.STRETCH_SCALE
			vista.position = pano_pos - clip.position
			vista.size = pano_tam
			clip.add_child(vista)


func _montar_moveis() -> void:
	for peca in CatalogoMoradiasV1.pecas(moradia, layout):
		var tex := _textura(str(peca["arquivo"]))
		if tex == null:
			continue
		var img := TextureRect.new()
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		img.texture = tex
		img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_SCALE
		img.position = CatalogoMoradiasV1.posicao_objeto(peca)
		img.size = CatalogoMoradiasV1.tamanho_objeto(peca)
		img.modulate = _luz
		img.set_meta("slot", peca["slot"])
		img.set_meta("id", peca["id"])
		_raiz.add_child(img)


func _montar_porta() -> void:
	if moradia != "quitinete":
		return
	var sala := CatalogoMoradiasV1.estrutura(moradia)
	var entrada: Dictionary = sala.get("entrada", {})
	var vao: Array = entrada.get("vao", [0, 0, 0, 0])
	var estado := clampi(int(layout.get("porta", 0)), 0, 2)
	var ficha := CatalogoMoradiasV1.objeto(CatalogoMoradiasV1.PORTAS[estado])
	var tex := _textura(str(ficha.get("arquivo", "")))
	if tex == null:
		return
	var clip := Control.new()
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip.clip_contents = true
	clip.position = CatalogoMoradiasV1.para_palco(Vector2(int(vao[0]), int(vao[1])))
	clip.size = CatalogoMoradiasV1.tamanho_palco(Vector2(int(vao[2]), int(vao[3])))
	_raiz.add_child(clip)
	var canvas := CatalogoMoradiasV1._vetor(ficha.get("canvas", [164, 230]))
	var escala_porta := clip.size.y / canvas.y
	var img := TextureRect.new()
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.texture = tex
	img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_SCALE
	img.size = canvas * escala_porta
	var ancora := CatalogoMoradiasV1._vetor(ficha.get("ancora", [160, 225]))
	img.position = Vector2(clip.size.x, clip.size.y) - ancora * escala_porta
	img.modulate = _luz
	clip.add_child(img)


func _montar_guias() -> void:
	if not mostrar_ancoras and not mostrar_circulacao:
		return
	var guia := Control.new()
	guia.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guia.size = CatalogoMoradiasV1.PALCO
	guia.set_script(load("res://ui/guia_moradia.gd"))
	guia.set("moradia", moradia)
	guia.set("layout", layout)
	guia.set("ancoras", mostrar_ancoras)
	guia.set("circulacao", mostrar_circulacao)
	_raiz.add_child(guia)


func _textura(caminho: String) -> Texture2D:
	if caminho == "":
		return null
	var recurso := "res://" + caminho if not caminho.begins_with("res://") else caminho
	if not ResourceLoader.exists(recurso):
		return null
	return load(recurso)
