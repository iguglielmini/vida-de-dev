class_name PaperDoll
extends TextureRect
## Empilha PNGs do contrato. Camada ausente fica de fora.
## Tamanho diferente do canvas é recusado, sem redimensionar.

const ESCALA_MAX := 4


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func compor(imagens: Dictionary) -> Image:
	var w := ContratoPersonagem.largura()
	var h := ContratoPersonagem.altura()
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	for nome in ContratoPersonagem.ordem():
		if not imagens.has(nome) or imagens[nome] == null:
			continue
		var parte: Image = imagens[nome]
		if parte.get_width() != w or parte.get_height() != h:
			continue
		img.blend_rect(parte, Rect2i(0, 0, w, h), Vector2i.ZERO)
	return img


static func carregar(relativo: String) -> Image:
	var img := Image.new()
	if relativo == "":
		return img
	var caminho := CatalogoPaper.caminho(relativo)
	if not FileAccess.file_exists(caminho):
		return img
	var recurso = load(caminho)
	if recurso is Texture2D:
		var lida := (recurso as Texture2D).get_image()
		if lida != null and lida.get_width() > 0:
			return lida
	if img.load(caminho) != OK:
		return Image.new()
	return img


## usados: arquivos compostos. ausentes: pedidos sem PNG daquele id.
static func montar(aparencia: Dictionary, ligados: Dictionary = {}) -> Dictionary:
	var pedido := CatalogoPaper.camadas_de(aparencia)
	var imagens := {}
	var ausentes: Array[String] = []
	var usados: Array[String] = []
	var w := ContratoPersonagem.largura()
	var h := ContratoPersonagem.altura()
	for nome in ContratoPersonagem.ordem():
		if ligados.has(nome) and not bool(ligados[nome]):
			continue
		var relativo := str(pedido.get(nome, ""))
		if relativo == "":
			continue
		var parte := carregar(relativo)
		if parte.get_width() != w or parte.get_height() != h:
			ausentes.append(relativo)
			continue
		var mapa := carregar(caminho_mapa(relativo))
		if mapa.get_width() == w and mapa.get_height() == h:
			parte = recolorir(parte, mapa, cor_da_camada(str(nome), aparencia))
		imagens[nome] = parte
		usados.append(relativo)
	return {"imagem": compor(imagens), "ausentes": ausentes, "usados": usados}


static func caminho_mapa(relativo: String) -> String:
	if not relativo.ends_with(".png"):
		return ""
	return relativo.substr(0, relativo.length() - 4) + "_mapa.png"


static func cor_da_camada(nome: String, aparencia: Dictionary) -> Color:
	var chave := ""
	match nome:
		"corpo", "cabeca":
			chave = "pele"
		"cabelo_frente", "cabelo_tras", "barba", "bigode":
			chave = "cor_cabelo"
		"roupa":
			chave = "cor_roupa"
		"calca":
			chave = "cor_calca"
	var hex := str(aparencia.get(chave, ""))
	if hex == "":
		return Color(0, 0, 0, 0)
	return Color.html(hex)


## G 0 copia o pixel. Os demais tons seguem cor × (G / 128), com teto em 255.
static func recolorir(parte: Image, mapa: Image, cor: Color) -> Image:
	if cor.a == 0.0:
		return parte
	var saida := Image.create_empty(parte.get_width(), parte.get_height(), false, Image.FORMAT_RGBA8)
	var vermelho := int(round(cor.r * 255.0))
	var verde := int(round(cor.g * 255.0))
	var azul := int(round(cor.b * 255.0))
	for y in parte.get_height():
		for x in parte.get_width():
			var pixel := parte.get_pixel(x, y)
			if pixel.a == 0.0:
				continue
			var sombra := mapa.get_pixel(x, y)
			var g := int(round(sombra.g * 255.0))
			if g == 0:
				saida.set_pixel(x, y, pixel)
				continue
			saida.set_pixel(x, y, Color8(
				_canal(vermelho, g),
				_canal(verde, g),
				_canal(azul, g),
				int(round(pixel.a * 255.0))
			))
	return saida


static func _canal(byte: int, verde_mapa: int) -> int:
	return mini(255, int(round(float(byte * verde_mapa) / 128.0)))


func definir(aparencia: Dictionary, escala: int = 1, ligados: Dictionary = {}) -> Dictionary:
	var resultado := montar(aparencia, ligados)
	var img: Image = resultado["imagem"]
	var passo := maxi(1, mini(escala, ESCALA_MAX))
	texture = ImageTexture.create_from_image(img)
	custom_minimum_size = Vector2(img.get_width() * passo, img.get_height() * passo)
	size = custom_minimum_size
	return resultado


func aplicar_imagem(img: Image, escala: int = 1) -> void:
	var passo := maxi(1, mini(escala, ESCALA_MAX))
	texture = ImageTexture.create_from_image(img)
	custom_minimum_size = Vector2(img.get_width() * passo, img.get_height() * passo)
	size = custom_minimum_size
