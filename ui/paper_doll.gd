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
	if img.load(caminho) != OK:
		return img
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
		imagens[nome] = parte
		usados.append(relativo)
	return {"imagem": compor(imagens), "ausentes": ausentes, "usados": usados}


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
