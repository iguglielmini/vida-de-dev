class_name PoseContatoNovoJogo
extends Control
## Pose candidata de contato. Canvas 176×256, pés (64, 244). Sem recoloração.
## Ordem: cabelo traseiro, corpo, cabeça e acessórios. Palmas ficam numa camada à parte.

const LARGURA := 176
const ALTURA := 256
const PES := Vector2(64, 244)
const CAMADAS_TRAS := ["cabelo_tras"]
const CAMADAS_CABECA := ["cabeca", "olhos", "sobrancelhas", "boca", "barba", "bigode", "cabelo_frente", "oculos", "acessorio"]

var _desenho: TextureRect
var _palmas: TextureRect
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
	_palmas = TextureRect.new()
	_palmas.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_palmas.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_palmas.stretch_mode = TextureRect.STRETCH_KEEP
	_palmas.size = Vector2(LARGURA, ALTURA)
	_palmas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palmas.visible = false


func mostrar(aparencia: Dictionary, geometria: String, nome_quadro: String, _aquario: Texture2D = null) -> bool:
	geo = geometria
	quadro = nome_quadro
	var dados := CatalogoNovoJogoV2.quadro_pose(geometria, nome_quadro)
	if dados.is_empty():
		visible = false
		_palmas.visible = false
		return false
	var base := _imagem(str(dados.get("texture", "")))
	if base == null:
		visible = false
		_palmas.visible = false
		return false
	var img := Image.create(LARGURA, ALTURA, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_colar_camadas(img, aparencia, dados, CAMADAS_TRAS)
	img.blend_rect(base, Rect2i(0, 0, LARGURA, ALTURA), Vector2i.ZERO)
	_colar_camadas(img, aparencia, dados, CAMADAS_CABECA)
	_desenho.texture = ImageTexture.create_from_image(img)
	var palma := _imagem(str(dados.get("palms", dados.get("maos_frente", ""))))
	if palma != null:
		_palmas.texture = ImageTexture.create_from_image(palma)
		_palmas.visible = true
	else:
		_palmas.texture = null
		_palmas.visible = false
	visible = true
	return true


func palmas() -> TextureRect:
	return _palmas


func textura_palmas() -> Texture2D:
	return _palmas.texture


func ancora_pes() -> Vector2:
	return PES


func _colar_camadas(destino: Image, aparencia: Dictionary, dados: Dictionary, nomes: Array) -> void:
	var ligados := {}
	for nome in ContratoPersonagem.ordem():
		ligados[nome] = nome in nomes
	var montagem := PaperDoll.montar(aparencia, ligados)
	var parte: Image = montagem.get("imagem", null)
	if parte == null or parte.get_width() == 0:
		return
	var pescoco: Array = dados.get("neck", [64, 77])
	var junta := CatalogoNovoJogoV2.junta_cabeca(str(aparencia.get("sexo", "m")))
	var dy := CatalogoPaper.deslocamento_cabeca(str(aparencia.get("altura", "medio")), "base")
	var desloca := ContatoPalcoV21B.head_shift(
		Vector2(float(pescoco[0]), float(pescoco[1])),
		junta,
		dy
	)
	destino.blend_rect(
		parte,
		Rect2i(0, 0, parte.get_width(), parte.get_height()),
		Vector2i(int(desloca.x), int(desloca.y))
	)


func _imagem(relativo: String) -> Image:
	if relativo == "":
		return null
	var tex := CatalogoNovoJogoV2.textura_piloto(relativo)
	if tex == null:
		tex = CatalogoNovoJogoV2.textura(relativo)
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img
