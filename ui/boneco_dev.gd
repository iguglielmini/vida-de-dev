class_name BonecoDev
extends TextureRect
## Desenha o personagem em pixel art (36×64) a partir da aparência escolhida no Novo jogo.
## Mesmo algoritmo do protótipo do canvas. Escala inteira (×2 nas cenas, ×3 nas vitrines).

const LARGURA := 36
const ALTURA := 64
const CONTORNO := Color(0.102, 0.0784, 0.1373)

## Pixels por pixel de arte. 3 = 108×192 na tela.
@export var escala := 3:
	set(valor):
		escala = valor
		custom_minimum_size = Vector2(52 if sentado else LARGURA, ALTURA) * escala
		size = custom_minimum_size

var sentado := false:
	set(valor):
		sentado = valor
		escala = escala
		atualizar()

var aparencia: Dictionary = Catalogo.personagem_padrao():
	set(valor):
		aparencia = valor
		atualizar()


func _ready() -> void:
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	escala = escala
	atualizar()


func atualizar() -> void:
	texture = ImageTexture.create_from_image(gerar_sentado(aparencia) if sentado else gerar_imagem(aparencia))


static func gerar_imagem(o: Dictionary) -> Image:
	var img := Image.create_empty(LARGURA, ALTURA, false, Image.FORMAT_RGBA8)
	var p := _Pincel.new(img)
	var a := Catalogo.personagem_padrao()
	a.merge(o, true)

	var sk := Color(a["pele"])
	var sk_sh := _sombra(sk, 0.82)
	var top := Color(a["cor_roupa"])
	var t_sh := _sombra(top, 0.78)
	var t_li := _luz(top, 0.25)
	var pants := Color(a["cor_calca"])
	var p_sh := _sombra(pants, 0.75)
	var hair := Color(a["cor_cabelo"])
	var h_li := _luz(hair, 0.25)
	var branco := Color("f6f1e4")
	var tinta := Color("1a1423")

	var corpo: String = a["corpo"]
	var gordo := corpo == "gordo"
	var f: bool = a["sexo"] == "f"
	var tw: int = {"magro": 12, "medio": 18, "gordo": 22}[corpo]
	var T: int = {"baixo": 11, "medio": 16, "alto": 19}[a["altura"]]
	var Lg: int = {"baixo": 6, "medio": 10, "alto": 15}[a["altura"]]
	var lw: int = {"magro": 4, "medio": 6, "gordo": 7}[corpo]
	var aw := 5 if gordo else 4
	var cx := 18
	var fy := 60
	var legs_top := fy - 4 - Lg
	var t_top := legs_top - T
	var x0 := cx - (tw >> 1)

	# Pernas e tênis
	for lado in [-1, 1]:
		var lx: int = cx - lw if lado < 0 else cx + 1
		p.r(lx, legs_top, lw, Lg + 1, pants)
		p.r(lx + lw - 1, legs_top, 1, Lg + 1, p_sh)
		p.r(lx - 1, fy - 4, lw + 2, 4, Color("f6f6f6"))
		p.r(lx - 1, fy - 1, lw + 2, 1, Color("9a9a9a"))
		p.r(lx, fy - 3, 2, 1, top)
	if f and not gordo:
		p.r(cx - lw - 1, legs_top, 2 * lw + 3, 3, pants)

	# Tronco
	var sh_in := 1 if f else 0
	@warning_ignore("integer_division")
	var metade := T / 2
	p.r(x0 + sh_in, t_top, tw - 2 * sh_in, T + 1, top)
	if f:
		p.r(x0, t_top + T - 5, tw, 6, top)
	p.r(x0 + tw - 4, t_top, 4 - sh_in, T + 1, t_sh)
	p.r(x0 + 1 + sh_in, t_top + 2, 1, T - 4, t_li)
	if gordo:
		p.e(x0 - 2, t_top + metade - 3, tw + 4, metade + 5, top)
		p.r(x0 + tw - 2, t_top + metade, 3, metade, t_sh)
		p.r(x0 + 4, t_top + T - 1, tw - 8, 1, t_sh)
	p.r(x0 + 3, t_top + T - 3, tw - 6, 2, t_sh)
	if a["peca"] == "moletom":
		p.r(cx - 4, t_top - 1, 8, 3, t_sh)
		p.r(cx - 3, t_top, 6, 1, sk)
		p.r(cx - 3, t_top + 2, 1, 5, branco)
		p.r(cx + 2, t_top + 2, 1, 5, branco)
	else:
		p.r(cx - 4, t_top - 1, 8, 2, branco)
		p.r(cx - 2, t_top, 4, 2, sk)
		p.px(cx - 3, t_top + 1, branco)
		p.px(cx + 2, t_top + 1, branco)
		var b := t_top + 4
		while b < t_top + T - 3:
			p.px(cx, b, t_sh)
			b += 4
		p.r(x0 + 3, t_top + 4, 4, 3, t_sh)

	# Braços e mãos
	var ay := t_top + 1
	var al := T - 2
	p.r(x0 - aw + sh_in, ay, aw, al, top)
	p.r(x0 - aw + sh_in, ay, 1, al, t_li)
	p.r(x0 + tw - sh_in, ay, aw, al, t_sh)
	p.r(x0 - aw + sh_in, ay + al, aw, 3, sk)
	p.r(x0 + tw - sh_in, ay + al, aw, 3, sk_sh)

	# Cabeça
	var hw := 18 if gordo else 16
	var hx0 := cx - (hw >> 1)
	var ht := t_top - 16
	var cabelo: String = a["cabelo"]
	if cabelo == "longo":
		p.e(hx0 - 2, ht - 2, hw + 4, 12, hair)
		p.r(hx0 - 2, ht + 3, 4, 20, hair)
		p.r(hx0 + hw - 2, ht + 3, 4, 20, hair)
	if cabelo == "cacheado":
		p.e(hx0 - 4, ht - 5, hw + 8, 20, hair)
	p.e(hx0, ht + 1, hw, 16, sk)
	p.r(hx0 + hw - 4, ht + 6, 3, 9, sk_sh)
	p.r(cx - 3, ht + 16, 6, 1, sk_sh)
	if gordo:
		p.r(hx0, ht + 10, 2, 4, sk)
		p.r(hx0 + hw - 2, ht + 10, 2, 4, sk_sh)
	if cabelo != "longo":
		p.r(hx0 - 2, ht + 8, 2, 3, sk)
		p.r(hx0 + hw, ht + 8, 2, 3, sk_sh)

	match cabelo:
		"baguncado":
			p.e(hx0 - 1, ht - 2, hw + 2, 10, hair)
			p.r(hx0 - 1, ht + 3, 3, 7, hair)
			p.r(hx0 + hw - 2, ht + 3, 3, 6, hair)
			p.r(cx - 5, ht + 6, 2, 1, hair)
			p.r(cx - 1, ht + 6, 3, 2, hair)
			p.px(cx + 3, ht + 6, hair)
			p.r(cx - 6, ht - 1, 6, 1, h_li)
			p.r(cx - 1, ht - 3, 2, 2, hair)
		"longo":
			p.r(hx0 + 1, ht + 1, hw - 2, 6, hair)
			p.r(hx0 + 2, ht + 7, 3, 1, hair)
			p.r(hx0 + hw - 5, ht + 7, 3, 1, hair)
			p.r(cx - 6, ht - 1, 6, 1, h_li)
			p.r(cx - 1, ht + 1, 1, 4, _sombra(hair, 0.7))
			p.r(hx0 - 2, ht + 8, 1, 12, _luz(hair, 0.2))
		"cacheado":
			p.e(hx0 - 3, ht - 4, hw + 6, 10, hair)
			p.r(hx0 - 3, ht + 3, 3, 8, hair)
			p.r(hx0 + hw, ht + 3, 3, 8, hair)
			var j := ht - 3
			while j < ht + 6:
				var i := hx0 - 2 + posmod(j, 2)
				while i < hx0 + hw + 2:
					p.px(i, j, h_li)
					i += 3
				j += 3
		_:
			p.e(hx0, ht, hw, 7, hair)
			p.r(hx0, ht + 3, 2, 4, hair)
			p.r(hx0 + hw - 2, ht + 3, 2, 4, hair)
			p.px(cx - 3, ht + 1, h_li)
			p.px(cx + 1, ht + 2, h_li)

	# Rosto
	var ey := ht + 9
	p.r(cx - 5, ey, 2, 3, tinta)
	p.r(cx + 3, ey, 2, 3, tinta)
	p.px(cx - 5, ey, Color.WHITE)
	p.px(cx + 3, ey, Color.WHITE)
	if f:
		p.px(cx - 6, ey, tinta)
		p.px(cx + 5, ey, tinta)
	if a["oculos"]:
		var lente := Color("bfe3f5")
		p.r(cx - 7, ey - 1, 6, 5, tinta)
		p.r(cx + 1, ey - 1, 6, 5, tinta)
		p.r(cx - 6, ey, 4, 3, lente)
		p.r(cx + 2, ey, 4, 3, lente)
		p.r(cx - 1, ey, 2, 1, tinta)
		p.r(cx - 5, ey + 1, 2, 1, tinta)
		p.r(cx + 3, ey + 1, 2, 1, tinta)
	var bochecha := Color("f08a80")
	p.px(cx - 7, ey + 3, bochecha)
	p.px(cx + 6, ey + 3, bochecha)
	var boca := Color("a8604a")
	if a["barba"]:
		p.r(hx0 + 2, ht + 12, hw - 4, 4, hair)
		p.r(cx - 4, ht + 15, 8, 2, hair)
		p.r(cx - 1, ht + 13, 2, 1, boca)
	else:
		p.r(cx - 1, ht + 14, 2, 1, boca)

	_contornar(img)
	return img


## Contorno de 1 pixel em volta de tudo que não é transparente.
static func _contornar(img: Image) -> void:
	var opaco := func(x: int, y: int) -> bool:
		return x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).a > 0.0
	var borda: Array[Vector2i] = []
	for y in img.get_height():
		for x in img.get_width():
			if opaco.call(x, y):
				continue
			if opaco.call(x - 1, y) or opaco.call(x + 1, y) or opaco.call(x, y - 1) or opaco.call(x, y + 1):
				borda.append(Vector2i(x, y))
	for ponto in borda:
		img.set_pixelv(ponto, CONTORNO)


static func _sombra(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k)


static func _luz(c: Color, k: float) -> Color:
	return c.lerp(Color.WHITE, k)


## Retângulos, pixels e elipses cheias, sem suavização. Corta o que sai da imagem.
class _Pincel:
	var img: Image

	func _init(imagem: Image) -> void:
		img = imagem

	func r(x: int, y: int, w: int, h: int, c: Color) -> void:
		if w <= 0 or h <= 0:
			return
		var area := Rect2i(x, y, w, h).intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
		if area.has_area():
			img.fill_rect(area, c)

	func px(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
			img.set_pixel(x, y, c)

	func e(x: int, y: int, w: int, h: int, c: Color) -> void:
		var cx := x + w / 2.0
		var cy := y + h / 2.0
		var rx := w / 2.0
		var ry := h / 2.0
		for j in range(y, y + h):
			for i in range(x, x + w):
				var dx := (i + 0.5 - cx) / rx
				var dy := (j + 0.5 - cy) / ry
				if dx * dx + dy * dy <= 1.0:
					px(i, j, c)


## Pose sentada: mantém cabeça/roupa escolhidas e desenha coxas horizontais,
## joelhos dobrados e pés à frente da cadeira, sem achatar o sprite em pé.
static func gerar_sentado(o: Dictionary) -> Image:
	var a := Catalogo.personagem_padrao()
	a.merge(o, true)
	var imagem := Image.create_empty(52, ALTURA, false, Image.FORMAT_RGBA8)
	var pernas: int = {"baixo": 6, "medio": 10, "alto": 15}[a["altura"]]
	var quadril := 56 - pernas
	imagem.blit_rect(gerar_imagem(a), Rect2i(0, 0, 36, quadril), Vector2i(4, 0))
	var pincel := _Pincel.new(imagem)
	var calca := Color(a["cor_calca"])
	var largura: int = {"magro": 5, "medio": 7, "gordo": 9}[a["corpo"]]
	pincel.r(17, quadril - 1, 25, largura, calca)
	pincel.r(36, quadril + largura - 1, 7, 59 - quadril - largura, _sombra(calca, 0.75))
	pincel.r(33, 57, 14, 4, Paleta.PAPEL)
	pincel.r(33, 60, 14, 1, Paleta.CINZA_CLARO)
	# Antebraço apoiado à frente, em direção ao teclado.
	pincel.r(28, quadril - 7, 15, 4, Color(a["cor_roupa"]))
	pincel.r(42, quadril - 7, 5, 4, Color(a["pele"]))
	_contornar(imagem)
	return imagem
