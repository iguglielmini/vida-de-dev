class_name RetratoDev
extends TextureRect
## Busto pintado da criação de personagem.
## O mapa guarda a camada no vermelho e o tom no verde (128 é o tom médio).

const _CAMINHO := "res://assets/art/personagem/retrato_%s.png"
const _CAMINHO_MAPA := "res://assets/art/personagem/retrato_%s_mapa.png"
const _CONTORNO := Color("1a1423")
const _FORRO := Color("ece4d2")

static var _cores: Dictionary = {}
static var _mapas: Dictionary = {}


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func definir(aparencia: Dictionary, escala: int) -> void:
	var img := pintar(aparencia)
	texture = ImageTexture.create_from_image(img)
	custom_minimum_size = Vector2(img.get_width(), img.get_height()) * escala
	size = custom_minimum_size


static func pintar(o: Dictionary) -> Image:
	var a := Aparencia.normalizar(o)
	var sexo := "f" if str(a["sexo"]) == "f" else "m"
	var fontes := _fonte(sexo)
	var cor: Image = fontes[0]
	var mapa: Image = fontes[1]
	var img := Image.create_empty(cor.get_width(), cor.get_height(), false, Image.FORMAT_RGBA8)
	var pele := _cor_de(a["pele"])
	var cabelo := _cor_de(a["cor_cabelo"])
	var roupa := _cor_de(a["cor_roupa"])
	var calca := _cor_de(a["cor_calca"])
	var barba: bool = bool(a.get("barba", false)) and sexo == "m"
	for y in img.get_height():
		for x in img.get_width():
			var marca := mapa.get_pixel(x, y)
			if marca.a == 0.0:
				continue
			var camada := int(round(marca.r * 255.0))
			if camada == 1 or camada == 4 or camada == 9:
				img.set_pixel(x, y, cor.get_pixel(x, y))
				continue
			var base := pele
			if camada == 3 or (camada == 7 and barba):
				base = cabelo
			elif camada == 5:
				base = roupa
			elif camada == 6:
				base = _FORRO
			elif camada == 8:
				base = calca
			var fator: float = round(marca.g * 255.0) / 128.0
			if camada == 7 and not barba:
				fator = maxf(fator, 0.92)
			img.set_pixel(x, y, Color(
				clampf(base.r * fator, 0.0, 1.0),
				clampf(base.g * fator, 0.0, 1.0),
				clampf(base.b * fator, 0.0, 1.0)
			))
	if bool(a.get("oculos", false)):
		_oculos(img, mapa)
	return img


static func _fonte(sexo: String) -> Array:
	if not _cores.has(sexo):
		var cor := load(_CAMINHO % sexo) as Texture2D
		var mapa := load(_CAMINHO_MAPA % sexo) as Texture2D
		_cores[sexo] = cor.get_image()
		_mapas[sexo] = mapa.get_image()
	return [_cores[sexo], _mapas[sexo]]


static func _cor_de(valor: Variant) -> Color:
	var texto := str(valor)
	if not texto.begins_with("#"):
		texto = "#" + texto
	return Color(texto)


static func _oculos(img: Image, mapa: Image) -> void:
	var meio := img.get_width() >> 1
	for caixa in [_caixa_olho(mapa, 0, meio), _caixa_olho(mapa, meio, img.get_width())]:
		if caixa.size.x < 3 or caixa.size.x > 28:
			continue
		_aro(img, caixa.grow(1))


static func _caixa_olho(mapa: Image, x0: int, x1: int) -> Rect2i:
	var min_x := mapa.get_width()
	var min_y := mapa.get_height()
	var max_x := -1
	var max_y := -1
	var limite := int(float(mapa.get_height()) * 0.55)
	for y in limite:
		for x in range(x0, x1):
			var marca := mapa.get_pixel(x, y)
			if int(round(marca.r * 255.0)) != 4:
				continue
			min_x = mini(min_x, x)
			min_y = mini(min_y, y)
			max_x = maxi(max_x, x)
			max_y = maxi(max_y, y)
	if max_x < 0:
		return Rect2i()
	return Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1)


static func _aro(img: Image, area: Rect2i) -> void:
	var x0 := maxi(area.position.x, 0)
	var y0 := maxi(area.position.y, 0)
	var x1 := mini(area.position.x + area.size.x - 1, img.get_width() - 1)
	var y1 := mini(area.position.y + area.size.y - 1, img.get_height() - 1)
	for x in range(x0, x1 + 1):
		img.set_pixel(x, y0, _CONTORNO)
		img.set_pixel(x, y1, _CONTORNO)
	for y in range(y0, y1 + 1):
		img.set_pixel(x0, y, _CONTORNO)
		img.set_pixel(x1, y, _CONTORNO)
