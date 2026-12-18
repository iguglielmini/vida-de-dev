class_name RetratoDev
extends TextureRect
## Composição do personagem da criação.
## Cada corpo é uma pintura com mapa de camadas (vermelho = camada, verde = tom).
## A barba é uma camada à parte: desligada, o queixo volta a ser pele.
## Os óculos são uma armação em volta de cada olho, não um retângulo na cabeça.
## A altura desloca as pernas. Não estica o sprite.

const _PASTA := "res://assets/art/personagem/camadas/%s_%s"
const _FORRO := Color("ece4d2")
const _ARO := Color("100c16")
const _PASSO_ALTURA := 12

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
	var corpo := str(a["corpo"])
	var fontes := _fonte(sexo, corpo)
	var cor: Image = fontes[0]
	var mapa: Image = fontes[1]
	var img := Image.create_empty(cor.get_width(), cor.get_height(), false, Image.FORMAT_RGBA8)
	var pele := _cor_de(a["pele"])
	var cabelo := _cor_de(a["cor_cabelo"])
	var roupa := _cor_de(a["cor_roupa"])
	var calca := _cor_de(a.get("cor_calca", "34508a"))
	var barba: bool = bool(a.get("barba", false)) and sexo == "m"
	for y in img.get_height():
		for x in img.get_width():
			var marca := mapa.get_pixel(x, y)
			if marca.a == 0.0:
				continue
			var camada := int(round(marca.r * 255.0))
			if camada == 7:
				img.set_pixel(x, y, cor.get_pixel(x, y) if barba else pele)
				continue
			if camada == 1 or camada == 4 or camada == 9:
				img.set_pixel(x, y, cor.get_pixel(x, y))
				continue
			var base := pele
			if camada == 3:
				base = cabelo
			elif camada == 5:
				base = roupa
			elif camada == 6:
				base = _FORRO
			elif camada == 8:
				base = calca
			var fator: float = round(marca.g * 255.0) / 128.0
			img.set_pixel(x, y, Color(
				clampf(base.r * fator, 0.0, 1.0),
				clampf(base.g * fator, 0.0, 1.0),
				clampf(base.b * fator, 0.0, 1.0)
			))
	if bool(a.get("oculos", false)):
		_oculos(img, mapa)
	return _assentar(_altura(img, mapa, str(a["altura"])))


static func _fonte(sexo: String, corpo: String) -> Array:
	var chave := "%s_%s" % [sexo, corpo]
	if not _cores.has(chave):
		var cor := load(_PASTA % [sexo, corpo] + ".png") as Texture2D
		var mapa := load(_PASTA % [sexo, corpo] + "_mapa.png") as Texture2D
		if cor == null or mapa == null:
			chave = "%s_medio" % sexo
			cor = load(_PASTA % [sexo, "medio"] + ".png") as Texture2D
			mapa = load(_PASTA % [sexo, "medio"] + "_mapa.png") as Texture2D
		_cores[chave] = cor.get_image()
		_mapas[chave] = mapa.get_image()
	return [_cores[chave], _mapas[chave]]


static func _cor_de(valor: Variant) -> Color:
	var texto := str(valor)
	if not texto.begins_with("#"):
		texto = "#" + texto
	return Color(texto)


static func _oculos(img: Image, mapa: Image) -> void:
	var meio := img.get_width() >> 1
	var caixas: Array[Rect2i] = []
	for lado in [0, 1]:
		var caixa := _caixa_olho(mapa, 0 if lado == 0 else meio, meio if lado == 0 else img.get_width())
		if caixa.size.x < 3 or caixa.size.x > 20 or caixa.size.y > 16:
			continue
		caixas.append(caixa.grow(1))
		_aro(img, caixa.grow(1))
	if caixas.size() == 2:
		var y := (caixas[0].position.y + caixas[1].position.y + caixas[0].size.y + caixas[1].size.y) >> 2
		var x0 := caixas[0].position.x + caixas[0].size.x
		var x1 := caixas[1].position.x
		for x in range(x0, x1):
			if y >= 0 and y < img.get_height() and img.get_pixel(x, y).a > 0.0:
				img.set_pixel(x, y, _ARO)


static func _caixa_olho(mapa: Image, x0: int, x1: int) -> Rect2i:
	var min_x := mapa.get_width()
	var min_y := mapa.get_height()
	var max_x := -1
	var max_y := -1
	for y in mapa.get_height():
		for x in range(x0, x1):
			if int(round(mapa.get_pixel(x, y).r * 255.0)) != 4:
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
		if img.get_pixel(x, y0).a > 0.0:
			img.set_pixel(x, y0, _ARO)
		if img.get_pixel(x, y1).a > 0.0:
			img.set_pixel(x, y1, _ARO)
	for y in range(y0, y1 + 1):
		if img.get_pixel(x0, y).a > 0.0:
			img.set_pixel(x0, y, _ARO)
		if img.get_pixel(x1, y).a > 0.0:
			img.set_pixel(x1, y, _ARO)


static func _altura(img: Image, mapa: Image, altura: String) -> Image:
	var passo := 0
	if altura == "baixo":
		passo = -_PASSO_ALTURA
	elif altura == "alto":
		passo = _PASSO_ALTURA
	if passo == 0:
		return img
	var y0 := _coxa(mapa)
	var w := img.get_width()
	var h := img.get_height()
	if passo < 0:
		var novo := Image.create_empty(w, h + passo, false, Image.FORMAT_RGBA8)
		novo.blit_rect(img, Rect2i(0, 0, w, y0), Vector2i(0, 0))
		var origem := y0 - passo
		novo.blit_rect(img, Rect2i(0, origem, w, h - origem), Vector2i(0, y0))
		return novo
	var alongado := Image.create_empty(w, h + passo, false, Image.FORMAT_RGBA8)
	alongado.blit_rect(img, Rect2i(0, 0, w, y0), Vector2i(0, 0))
	for i in passo:
		alongado.blit_rect(img, Rect2i(0, y0, w, 1), Vector2i(0, y0 + i))
	alongado.blit_rect(img, Rect2i(0, y0 + 1, w, h - y0 - 1), Vector2i(0, y0 + passo))
	return alongado


static func _assentar(img: Image) -> Image:
	var fundo := img.get_height() - 1
	while fundo > 0:
		var tem := false
		for x in img.get_width():
			if img.get_pixel(x, fundo).a > 0.5:
				tem = true
				break
		if tem:
			break
		fundo -= 1
	if fundo >= img.get_height() - 1:
		return img
	var assentado := Image.create_empty(img.get_width(), fundo + 1, false, Image.FORMAT_RGBA8)
	assentado.blit_rect(img, Rect2i(0, 0, img.get_width(), fundo + 1), Vector2i(0, 0))
	return assentado


static func _coxa(mapa: Image) -> int:
	var melhor_y := int(float(mapa.get_height()) * 0.7)
	var melhor := 0
	var y_ini := int(float(mapa.get_height()) * 0.58)
	var y_fim := int(float(mapa.get_height()) * 0.82)
	for y in range(y_ini, y_fim):
		var calcas := 0
		var outros := 0
		for x in mapa.get_width():
			var camada := int(round(mapa.get_pixel(x, y).r * 255.0))
			if camada == 8:
				calcas += 1
			elif camada != 0 and camada != 1:
				outros += 1
		if calcas >= 8 and outros <= 3 and calcas > melhor:
			melhor = calcas
			melhor_y = y
	return melhor_y
