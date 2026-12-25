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
var _quadro_porta := 0
var _folha: TextureRect
var _batente: TextureRect
var _estrutura: TextureRect
var _moveis: Array[TextureRect] = []
var _sombras: Array[SombraMoradia] = []
var _atores: Array[CanvasItem] = []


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
	var mesmo := moradia != "" and grupo == s.regiao_grupo and lugar == s.regiao_lugar
	if mesmo and is_inside_tree() and _raiz != null:
		minuto = s.minuto
		var periodo := CatalogoMoradiasV1.periodo_de(minuto)
		var regiao := CatalogoMoradiasV1.id_regiao(grupo, lugar)
		if periodo != _periodo or regiao != _regiao_id:
			var quadro := _quadro_porta
			_montar()
			definir_quadro_porta(quadro)
			return
		_luz = CatalogoMoradiasV1.cor_periodo(periodo)
		_periodo = periodo
		_aplicar_luz()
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


func quadro_porta() -> int:
	return _quadro_porta


func porta_fechada() -> bool:
	return _quadro_porta <= 0


func porta_aberta() -> bool:
	return _quadro_porta >= CatalogoPortaV3B.QUADROS - 1


func definir_quadro_porta(quadro: int) -> void:
	_quadro_porta = clampi(quadro, 0, CatalogoPortaV3B.QUADROS - 1)
	if _folha == null:
		return
	var tex := _textura(CatalogoPortaV3B.caminho_folha(_quadro_porta))
	if tex != null:
		_folha.texture = tex


func retangulo_porta() -> Rect2:
	var pos := CatalogoPortaV3B.posicao_batente()
	return Rect2(pos, CatalogoPortaV3B.tamanho_batente())


## Retângulo (no espaço do compositor) do primeiro móvel de um slot, ou Rect2() se não há.
## Usado pela casa para a área de toque do notebook (DevLab).
func retangulo_slot(slot: String) -> Rect2:
	for img in _moveis:
		if is_instance_valid(img) and str(img.get_meta("slot", "")) == slot:
			return Rect2(img.position, img.size)
	return Rect2()


func anexar_ator(no: CanvasItem) -> void:
	if no == null or _raiz == null:
		return
	if no.get_parent() != _raiz:
		if no.get_parent() != null:
			no.get_parent().remove_child(no)
		_raiz.add_child(no)
	if not _atores.has(no):
		_atores.append(no)


func _preservar_atores() -> void:
	var vivos: Array[CanvasItem] = []
	for ator in _atores:
		if not is_instance_valid(ator):
			continue
		if ator.get_parent() != null:
			ator.get_parent().remove_child(ator)
		vivos.append(ator)
	_atores = vivos


func _repor_atores() -> void:
	if _raiz == null:
		return
	for ator in _atores:
		if is_instance_valid(ator) and ator.get_parent() != _raiz:
			_raiz.add_child(ator)


func _montar() -> void:
	_preservar_atores()
	for filho in get_children():
		remove_child(filho)
		filho.free()
	_folha = null
	_batente = null
	_estrutura = null
	_moveis.clear()
	_sombras.clear()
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
	_repor_atores()


func _montar_estrutura() -> void:
	var sala := CatalogoMoradiasV1.estrutura(moradia)
	if sala.is_empty():
		return
	var fundo := ColorRect.new()
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.color = Paleta.TINTA
	fundo.size = CatalogoMoradiasV1.PALCO
	_raiz.add_child(fundo)
	var caminho := CatalogoMoradiasV1.arquivo_estrutura(moradia)
	if caminho == "":
		caminho = str(sala.get("arquivo", ""))
	var tex := _textura(caminho)
	if tex == null:
		tex = _textura(str(sala.get("arquivo", "")))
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
	_estrutura = img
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
	var pecas := CatalogoMoradiasV1.pecas(moradia, layout)
	var pe_mesa := 0
	for peca in pecas:
		if str(peca.get("slot", "")) == "mesa":
			pe_mesa = int(CatalogoMoradiasV1.para_palco(peca["pe_fonte"]).y)
		_montar_sombra(peca)
	for peca in pecas:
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
		img.set_meta("revisao", str(peca.get("revisao", "v1")))
		var pe_y := int(CatalogoMoradiasV1.para_palco(peca["pe_fonte"]).y)
		img.set_meta("pe_y", pe_y)
		if str(peca.get("camada_v12", "")) == "sobre_mesa":
			img.z_index = pe_mesa + (2 if str(peca.get("slot", "")) == "cafe" else 1)
		else:
			img.z_index = pe_y
		_moveis.append(img)
		_raiz.add_child(img)


func _montar_sombra(peca: Dictionary) -> void:
	if not peca.has("sombra"):
		return
	var def: Array = peca["sombra"]
	if def.size() < 4:
		return
	var sombra := SombraMoradia.new()
	sombra.position = CatalogoMoradiasV1.para_palco(Vector2(int(def[0]), int(def[1])))
	sombra.raio = CatalogoMoradiasV1.tamanho_palco(Vector2(int(def[2]), int(def[3])))
	sombra.z_index = 1
	sombra.modulate = _luz
	sombra.set_meta("slot", peca["slot"])
	_sombras.append(sombra)
	_raiz.add_child(sombra)


func _montar_porta() -> void:
	if moradia != "quitinete":
		return
	var batente_tex := _textura(CatalogoPortaV3B.caminho_batente())
	var folha_tex := _textura(CatalogoPortaV3B.caminho_folha(_quadro_porta))
	if batente_tex == null or folha_tex == null:
		_montar_porta_legado()
		return
	var batente := TextureRect.new()
	batente.mouse_filter = Control.MOUSE_FILTER_IGNORE
	batente.texture = batente_tex
	batente.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	batente.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	batente.stretch_mode = TextureRect.STRETCH_SCALE
	batente.position = CatalogoPortaV3B.posicao_batente()
	batente.size = CatalogoPortaV3B.tamanho_batente()
	batente.modulate = _luz
	var pe_porta := int(CatalogoMoradiasV1.ponto_porta(moradia).y)
	batente.z_index = pe_porta
	_batente = batente
	_raiz.add_child(batente)
	var folha := TextureRect.new()
	folha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	folha.texture = folha_tex
	folha.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	folha.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	folha.stretch_mode = TextureRect.STRETCH_SCALE
	folha.position = CatalogoPortaV3B.posicao_folha()
	folha.size = CatalogoPortaV3B.tamanho_folha()
	folha.modulate = _luz
	folha.z_index = pe_porta + 1
	_folha = folha
	_raiz.add_child(folha)


func _montar_porta_legado() -> void:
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


func _aplicar_luz() -> void:
	if _estrutura != null:
		_estrutura.modulate = _luz
	if _batente != null:
		_batente.modulate = _luz
	if _folha != null:
		_folha.modulate = _luz
	for img in _moveis:
		if is_instance_valid(img):
			img.modulate = _luz
	for sombra in _sombras:
		if is_instance_valid(sombra):
			sombra.modulate = _luz


func _textura(caminho: String) -> Texture2D:
	if caminho == "":
		return null
	var recurso := "res://" + caminho if not caminho.begins_with("res://") else caminho
	if not ResourceLoader.exists(recurso):
		return null
	return load(recurso)
