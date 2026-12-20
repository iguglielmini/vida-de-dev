class_name PoseContatoNovoJogo
extends Control
## Pose candidata de contato. Canvas 176×256, pés (64, 244). Sem recoloração.

const LARGURA := 176
const ALTURA := 256
const PES := Vector2(64, 244)
const CAMADAS_CABECA := ["cabelo_tras", "cabeca", "olhos", "sobrancelhas", "boca", "barba", "bigode", "cabelo_frente", "oculos", "acessorio"]

var _desenho: TextureRect
var geo := ""
var quadro := ""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size = Vector2(LARGURA, ALTURA)
	size = Vector2(LARGURA, ALTURA)
	_desenho = TextureRect.new()
	_desenho.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_desenho.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_desenho.stretch_mode = TextureRect.STRETCH_KEEP
	_desenho.size = Vector2(LARGURA, ALTURA)
	_desenho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_desenho)


func mostrar(aparencia: Dictionary, geometria: String, nome_quadro: String, aquario: Texture2D = null) -> bool:
	geo = geometria
	quadro = nome_quadro
	var dados := CatalogoNovoJogoV2.quadro_pose(geometria, nome_quadro)
	if dados.is_empty():
		visible = false
		return false
	var base := _imagem(str(dados.get("texture", "")))
	if base == null:
		visible = false
		return false
	var img := base.duplicate()
	_colar_cabeca(img, aparencia, dados)
	if aquario != null:
		_colar_aquario(img, aquario, dados)
		var palma := _imagem(str(dados.get("maos_frente", "")))
		if palma != null:
			img.blend_rect(palma, Rect2i(0, 0, LARGURA, ALTURA), Vector2i.ZERO)
	_desenho.texture = ImageTexture.create_from_image(img)
	visible = true
	return true


func ancora_pes() -> Vector2:
	return PES


func _colar_cabeca(destino: Image, aparencia: Dictionary, dados: Dictionary) -> void:
	var ligados := {}
	for nome in ContratoPersonagem.ordem():
		ligados[nome] = nome in CAMADAS_CABECA
	var montagem := PaperDoll.montar(aparencia, ligados)
	var cabeca: Image = montagem.get("imagem", null)
	if cabeca == null or cabeca.get_width() == 0:
		return
	var pescoco: Array = dados.get("neck", [64, 77])
	var junta := CatalogoNovoJogoV2.junta_cabeca(str(aparencia.get("sexo", "m")))
	var dx := int(pescoco[0]) - int(junta.x)
	var dy := int(pescoco[1]) - int(junta.y)
	destino.blend_rect(cabeca, Rect2i(0, 0, cabeca.get_width(), cabeca.get_height()), Vector2i(dx, dy))


func _colar_aquario(destino: Image, aquario: Texture2D, dados: Dictionary) -> void:
	var img := aquario.get_image()
	if img == null:
		return
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var mao: Array = dados.get("hand_candidate", [88, 140])
	var x := int(mao[0]) - 64
	var y := int(mao[1]) + 2 - 104
	destino.blend_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i(x, y))


func _imagem(relativo: String) -> Image:
	if relativo == "":
		return null
	var tex := CatalogoNovoJogoV2.textura(relativo)
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img
