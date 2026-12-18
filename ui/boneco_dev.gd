class_name BonecoDev
extends TextureRect
## Desenho provisório do personagem (96×160) enquanto os sprites em camadas não existem.
## Não é a arte final: a referência pede pixel art pintado, não formas geométricas.
## Os pés ficam em LINHA_PE e o centro do corpo em CENTRO_X, para a casa ancorar o chão.

const LARGURA := 96
const ALTURA := 160
const LARGURA_SENTADO := 140
const CENTRO_X := 48
const LINHA_PE := 150
const CONTORNO := Color(0.102, 0.0784, 0.1373)

## Pixels por pixel de arte. Inteiro, para o filtro Nearest não borrar.
@export var escala := 3:
	set(valor):
		escala = valor
		var largura := LARGURA_SENTADO if sentado else LARGURA
		custom_minimum_size = Vector2(largura, ALTURA) * escala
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
	return _pintar(o, false)


static func gerar_sentado(o: Dictionary) -> Image:
	return _pintar(o, true)


## Recorte do rosto (cabelo + face) para o retrato no monitor.
static func regiao_rosto(o: Dictionary) -> Rect2i:
	var m := _medidas(_aparencia(o))
	var x := maxi(0, int(m["hx"]) - 4)
	var y := maxi(0, int(m["coroa"]) - 1)
	var w := mini(LARGURA - x, int(m["hw"]) + 8)
	var h := mini(ALTURA - y, int(m["ht"]) + int(m["rosto"]) + 8 - y)
	return Rect2i(x, y, w, h)


static func _aparencia(o: Dictionary) -> Dictionary:
	var a := Catalogo.personagem_padrao()
	a.merge(o, true)
	return a


static func _medidas(a: Dictionary) -> Dictionary:
	var corpo := str(a["corpo"])
	var altura := str(a["altura"])
	var f := str(a["sexo"]) == "f"
	var gordo := corpo == "gordo"
	var magro := corpo == "magro"
	var tw := 56 if gordo else (36 if magro else 46)
	if f and not gordo:
		tw -= 4
	var lw := 14 if gordo else (8 if magro else 10)
	var aw := 12 if gordo else (6 if magro else 9)
	var perna := 44 if altura == "alto" else (22 if altura == "baixo" else 32)
	var tronco := 40 if altura == "alto" else (28 if altura == "baixo" else 34)
	var rosto := 36
	var sapato := 12
	var pernas_y := LINHA_PE - sapato - perna + 1
	var tronco_y := pernas_y - tronco
	var hw := 48 if gordo else (36 if magro else 42)
	var hx := CENTRO_X - (hw >> 1)
	var ht := tronco_y - rosto + 6
	var coroa := ht - (12 if altura == "baixo" else (14 if altura == "alto" else 16))
	return {
		"tw": tw, "lw": lw, "aw": aw, "perna": perna, "tronco": tronco, "rosto": rosto,
		"sapato": sapato, "pernas_y": pernas_y, "tronco_y": tronco_y,
		"hx": hx, "hw": hw, "ht": ht, "coroa": coroa, "cx": CENTRO_X,
		"f": f, "gordo": gordo, "magro": magro,
		"saia": f and str(a["peca"]) == "camisa",
		"moletom": str(a["peca"]) == "moletom",
	}


static func _cores(a: Dictionary) -> Dictionary:
	var top := Color(a["cor_roupa"])
	var pants := Color(a["cor_calca"])
	var hair := Color(a["cor_cabelo"])
	var skin := Color(a["pele"])
	return {
		"top": top, "t_sh": _sombra(top, 0.62), "t_li": _luz(top, 0.34),
		"pants": pants, "p_sh": _sombra(pants, 0.55), "p_li": _luz(pants, 0.24),
		"hair": hair, "h_sh": _sombra(hair, 0.52), "h_li": _luz(hair, 0.4),
		"skin": skin, "s_sh": _sombra(skin, 0.74), "s_li": _luz(skin, 0.3),
		"tinta": Color("1a1423"), "branco": Color("f7f4ef"),
		"blush": Color("f09a96"), "boca": Color("a85a62"),
		"iris": Color("2f7f78"), "iris_sombra": Color("1c524e"),
		"sola": Color("2c2836"), "meia": Color("f4f0e6"), "mocassim": Color("6a4330"),
	}


static func _pintar(o: Dictionary, pose_sentada: bool) -> Image:
	var a := _aparencia(o)
	var m := _medidas(a)
	var c := _cores(a)
	var largura := LARGURA_SENTADO if pose_sentada else LARGURA
	var img := Image.create_empty(largura, ALTURA, false, Image.FORMAT_RGBA8)
	var p := _Pincel.new(img)
	_cabelo_atras(p, a, m, c)
	if pose_sentada:
		_pernas_sentado(p, m, c)
	else:
		_pernas(p, m, c)
	_tronco(p, m, c)
	_bracos(p, m, c, pose_sentada)
	_cabeca(p, m, c)
	_cabelo_frente(p, a, m, c)
	# Olhos, boca e óculos por cima do cabelo, para a franja não apagar o rosto.
	_rosto(p, a, m, c)
	_contornar(img)
	return img


static func _cabelo_atras(p: _Pincel, a: Dictionary, m: Dictionary, c: Dictionary) -> void:
	var estilo := str(a["cabelo"])
	var f: bool = m["f"]
	var x0 := int(m["cx"]) - (int(m["tw"]) >> 1)
	var ht := int(m["ht"])
	var fim := int(m["pernas_y"]) - 2
	if f and estilo in ["liso", "longo", "franja", "ondas"]:
		p.r(x0 - 8, ht + 8, 6, fim - ht - 8, c["hair"])
		p.r(x0 - 6, ht + 12, 2, 16, c["h_li"])
		p.r(x0 + int(m["tw"]) + 2, ht + 8, 6, fim - ht - 6, c["h_sh"])
	elif f and estilo == "rabo":
		p.r(int(m["cx"]) + 8, ht + 4, 8, fim - ht - 10, c["hair"])
		p.r(int(m["cx"]) + 10, ht + 8, 2, 14, c["h_li"])
		p.r(int(m["cx"]) + 8, ht + 2, 8, 4, c["h_sh"])
	elif not f and estilo == "longo":
		p.r(x0 - 6, ht + 16, 6, 22, c["hair"])
		p.r(x0 + int(m["tw"]), ht + 16, 6, 26, c["h_sh"])
	elif not f and estilo == "cacheado":
		p.e(x0 - 8, ht + 8, 14, 14, c["hair"])
		p.e(x0 + int(m["tw"]) - 4, ht + 10, 14, 14, c["h_sh"])


static func _pernas(p: _Pincel, m: Dictionary, c: Dictionary) -> void:
	var cx := int(m["cx"])
	var y := int(m["pernas_y"])
	var perna := int(m["perna"])
	var lw := int(m["lw"])
	var f: bool = m["f"]
	if f:
		_canelas(p, cx, y, perna, lw, c["skin"], c["s_sh"])
		if m["saia"]:
			var saia := maxi(8, (perna * 3) >> 2)
			_trapezio(p, cx - (int(m["tw"]) >> 1) - 2, y, int(m["tw"]) + 4, saia, 4, c["pants"], c["p_sh"], c["p_li"])
		else:
			_trapezio(p, cx - lw - 2, y, lw * 2 + 4, 6, 1, c["pants"], c["p_sh"], c["p_li"])
			_meias(p, cx, lw, c)
	else:
		_calca(p, cx, y, perna, lw, c["pants"], c["p_sh"], c["p_li"])
	_sapatos(p, cx, lw, c, not m["moletom"])


static func _calca(p: _Pincel, cx: int, y: int, h: int, lw: int, cor: Color, sombra: Color, luz: Color) -> void:
	var perna := maxi(3, lw - 1)
	p.r(cx - perna - 2, y, perna, h, cor)
	p.r(cx + 2, y, perna, h, cor)
	p.r(cx - perna - 2, y, 1, h, luz)
	p.r(cx + 2 + perna - 1, y, 1, h, sombra)
	# Fresta escura entre as pernas, para não virar uma coluna só.
	p.r(cx - 1, y, 3, h, _sombra(cor, 0.38))


static func _canelas(p: _Pincel, cx: int, y: int, h: int, lw: int, cor: Color, sombra: Color) -> void:
	var perna := maxi(3, lw - 1)
	p.r(cx - perna - 2, y, perna, h, cor)
	p.r(cx + 2, y, perna, h, cor)
	p.r(cx - 1, y, 3, h, sombra)


static func _meias(p: _Pincel, cx: int, lw: int, c: Dictionary) -> void:
	var perna := maxi(3, lw - 1)
	var y := LINHA_PE - 16
	p.r(cx - perna - 2, y, perna, 6, c["meia"])
	p.r(cx + 2, y, perna, 6, c["meia"])
	p.r(cx - perna - 2, y, perna, 2, c["branco"])
	p.r(cx + 2, y, perna, 2, c["branco"])


static func _trapezio(p: _Pincel, x: int, y: int, w: int, h: int, alargar: int, cor: Color, sombra: Color, luz: Color) -> void:
	for i in h:
		var extra := int(float(alargar) * float(i) / float(maxi(1, h - 1)))
		p.r(x - extra, y + i, w + extra * 2, 1, cor)
		if i < 2:
			p.r(x - extra, y + i, w + extra * 2, 1, luz)
		p.r(x + w + extra - 3, y + i, 3, 1, sombra)
		if i > 2 and i % 4 == 0:
			p.r(x + 3, y + i, 1, mini(h - i, 4), sombra)
	p.r(x - alargar, y + h - 2, w + alargar * 2, 2, sombra)


static func _sapatos(p: _Pincel, cx: int, lw: int, c: Dictionary, mocassim: bool) -> void:
	var perna := maxi(3, lw - 1)
	_sapato(p, cx - perna - 3, perna + 2, c, mocassim)
	_sapato(p, cx + 1, perna + 2, c, mocassim)


static func _sapato(p: _Pincel, x: int, w: int, c: Dictionary, mocassim: bool) -> void:
	var y := LINHA_PE - 10
	if mocassim:
		p.r(x, y + 2, w, 6, c["mocassim"])
		p.r(x, y + 2, w, 2, _luz(c["mocassim"], 0.28))
		p.r(x, LINHA_PE - 1, w, 2, c["sola"])
	else:
		p.r(x, y, w, 8, c["branco"])
		p.r(x, y + 2, 4, 2, c["top"])
		p.r(x + w - 4, y + 2, 4, 4, _sombra(c["branco"], 0.78))
		p.r(x, LINHA_PE - 1, w, 2, c["sola"])


static func _tronco(p: _Pincel, m: Dictionary, c: Dictionary) -> void:
	var cx := int(m["cx"])
	var tw := int(m["tw"])
	var x0 := cx - (tw >> 1)
	var y := int(m["tronco_y"])
	var h := int(m["tronco"])
	p.r(x0, y + 4, tw, h - 4, c["top"])
	p.e(x0, y, tw, 14, c["top"])
	p.r(x0 + tw - 6, y + 6, 6, h - 10, c["t_sh"])
	p.r(x0 + 2, y + 4, 4, 10, c["t_li"])
	p.r(x0 + 4, y + h - 8, tw - 8, 3, c["t_sh"])
	if m["moletom"]:
		# Painel claro no centro e zíper, no mesmo recorte do retrato de referência.
		p.r(cx - 8, y + 6, 16, h - 12, c["t_li"])
		p.r(cx + 4, y + 8, 4, h - 16, c["t_sh"])
		p.r(cx - 1, y + 6, 2, h - 12, c["branco"])
		var bolso := y + h - 16
		p.r(cx - 10, bolso, 20, 8, c["t_sh"])
		p.r(cx - 8, bolso + 2, 16, 4, c["top"])
		p.r(x0, y + h - 6, tw, 6, c["t_sh"])
		p.r(x0, y + h - 6, tw, 2, c["t_li"])
	else:
		p.r(cx - 8, y - 2, 16, 8, c["branco"])
		p.r(cx - 2, y, 4, 8, c["skin"])
		p.r(cx - 8, y - 2, 6, 6, c["t_sh"])
		p.r(cx + 4, y - 2, 4, 6, c["branco"])
		var by := y + 12
		while by < y + h - 6:
			p.r(cx - 1, by, 2, 2, c["t_sh"])
			by += 6
		p.r(x0 + 4, y + 12, 8, 6, c["t_sh"])
		p.r(x0 + 4, y + 12, 8, 2, c["t_li"])
		p.r(x0, y + h - 4, tw, 4, c["t_sh"])


static func _bracos(p: _Pincel, m: Dictionary, c: Dictionary, pose_sentada: bool) -> void:
	var cx := int(m["cx"])
	var tw := int(m["tw"])
	var aw := int(m["aw"])
	var x0 := cx - (tw >> 1)
	var y := int(m["tronco_y"]) + 6
	var h := int(m["tronco"]) - 12
	var costura := _sombra(c["top"], 0.42)
	_braco(p, x0 - aw, y, aw, h, c, true)
	p.r(x0, y + 2, 2, h - 4, costura)
	if not pose_sentada:
		_braco(p, x0 + tw, y, aw, h, c, false)
		p.r(x0 + tw - 2, y + 2, 2, h - 4, costura)
	if pose_sentada:
		var frente := y + h - 10
		p.r(cx + 6, frente, 52, 8, c["top"])
		p.r(cx + 6, frente, 52, 2, c["t_li"])
		p.r(cx + 6, frente + 6, 52, 2, c["t_sh"])
		p.e(cx + 54, frente - 2, 12, 12, c["skin"])
		p.r(cx + 56, frente + 6, 8, 2, c["s_sh"])


static func _braco(p: _Pincel, x: int, y: int, w: int, h: int, c: Dictionary, esquerdo: bool) -> void:
	p.r(x, y, w, h, c["top"])
	p.r(x if esquerdo else x + w - 2, y, 2, h, c["t_li"] if esquerdo else c["t_sh"])
	p.r(x, y + h - 4, w, 4, c["t_sh"])
	p.e(x, y + h - 4, w, 10, c["skin"])
	p.r(x + 2, y + h + 2, maxi(1, w - 4), 2, c["s_sh"])


static func _cabeca(p: _Pincel, m: Dictionary, c: Dictionary) -> void:
	var hx := int(m["hx"])
	var ht := int(m["ht"])
	var hw := int(m["hw"])
	var hh := int(m["rosto"])
	var cx := int(m["cx"])
	var ey := ht + 12
	# Orelhas na altura dos olhos, com o miolo mais escuro.
	p.r(hx - 4, ey + 2, 4, 9, c["skin"])
	p.r(hx - 3, ey + 4, 2, 5, c["s_sh"])
	p.r(hx + hw, ey + 2, 4, 9, c["s_sh"])
	p.r(hx + hw + 1, ey + 4, 2, 5, c["skin"])
	p.e(hx, ht, hw, hh, c["skin"])
	p.r(hx + 8, ht + 2, 10, 4, c["s_li"])
	p.r(hx + hw - 7, ey, 4, 14, c["s_sh"])
	var ny := ht + hh - 1
	p.r(cx - 6, ny, 12, 8, c["skin"])
	p.r(cx + 1, ny, 5, 8, c["s_sh"])
	_gola(p, m, c, ny + 6)


static func _gola(p: _Pincel, m: Dictionary, c: Dictionary, y: int) -> void:
	var cx := int(m["cx"])
	if m["moletom"]:
		p.r(cx - 16, y, 32, 8, c["t_sh"])
		p.r(cx - 12, y + 3, 24, 8, c["t_li"])
		p.r(cx - 1, y + 2, 2, 14, c["branco"])
		p.r(cx + 6, y + 4, 4, 8, c["t_sh"])
	else:
		p.r(cx - 12, y, 24, 6, c["branco"])
		p.r(cx - 10, y, 8, 5, c["t_sh"])
		p.r(cx - 2, y + 1, 4, 6, c["skin"])


static func _rosto(p: _Pincel, a: Dictionary, m: Dictionary, c: Dictionary) -> void:
	var cx := int(m["cx"])
	var ht := int(m["ht"])
	var hx := int(m["hx"])
	var hw := int(m["hw"])
	var f: bool = m["f"]
	var ey := ht + 12
	var eh := 11
	var ew := 13
	var ex1 := cx - ew - 3
	var ex2 := cx + 3
	if a["oculos"]:
		p.r(ex1 - 1, ey - 1, ew + 2, eh + 2, Color("d7eef8"))
		p.r(ex2 - 1, ey - 1, ew + 2, eh + 2, Color("d7eef8"))
	_olho(p, ex1, ey, ew, eh, c, f, 1)
	_olho(p, ex2, ey, ew, eh, c, f, -1)
	_sobrancelha(p, ex1, ey, ew - 1, c["h_sh"], f, true)
	_sobrancelha(p, ex2 + 1, ey, ew - 1, c["h_sh"], f, false)
	# Nariz curto: ponte de um pixel e duas narinas.
	p.r(cx, ey + eh, 1, 3, c["s_sh"])
	p.px(cx - 2, ey + eh + 3, c["s_sh"])
	p.px(cx + 2, ey + eh + 3, c["s_sh"])
	p.r(ex1 + 1, ey + eh + 1, 3, 2, c["blush"])
	p.r(ex2 + ew - 4, ey + eh + 1, 3, 2, c["blush"])
	var my := ht + 27
	if a["barba"] and not f:
		_barba(p, hx, hw, cx, ey, my, c)
	_boca(p, cx, my, c, f)
	if a["oculos"]:
		_aro(p, ex1 - 1, ey - 1, ew + 2, eh + 2, c["tinta"])
		_aro(p, ex2 - 1, ey - 1, ew + 2, eh + 2, c["tinta"])
		p.r(cx - 1, ey + 4, 2, 2, c["tinta"])


static func _boca(p: _Pincel, cx: int, my: int, c: Dictionary, f: bool) -> void:
	p.r(cx - 5, my, 10, 2, c["boca"])
	p.r(cx - 4, my, 8, 1, c["tinta"])
	if f:
		p.px(cx - 5, my - 1, c["boca"])
		p.px(cx + 4, my - 1, c["boca"])


## Barba rente, em pontos, cobrindo o maxilar sem alongar o queixo.
static func _barba(p: _Pincel, hx: int, hw: int, cx: int, ey: int, my: int, c: Dictionary) -> void:
	var yb := ey + 10
	while yb < my + 3:
		p.px(hx + 3, yb, c["hair"])
		p.px(hx + 4, yb, c["h_sh"] if yb % 2 == 0 else c["hair"])
		p.px(hx + hw - 4, yb, c["h_sh"])
		p.px(hx + hw - 5, yb, c["hair"] if yb % 2 == 0 else c["h_sh"])
		yb += 1
	for dx in [-7, -5, -3, 3, 5, 7]:
		p.px(cx + dx, my - 4, c["hair"])
	var y := my - 1
	while y <= my + 2:
		var x := hx + 5
		while x < hx + hw - 5:
			var boca: bool = abs(x - cx) <= 6 and y >= my - 1 and y <= my + 1
			if not boca and (x + y) % 3 != 0:
				p.px(x, y, c["hair"] if (x + y) % 5 == 0 else c["h_sh"])
			x += 1
		y += 1


static func _sobrancelha(p: _Pincel, x: int, ey: int, ew: int, cor: Color, f: bool, esquerda: bool) -> void:
	p.r(x, ey - 4, ew, 2, cor)
	var ponta := x if esquerda else x + ew - 2
	p.r(ponta, ey - 5, 2, 1, cor)
	if f:
		p.r(ponta, ey - 6, 2, 1, cor)


static func _olho(p: _Pincel, x: int, y: int, w: int, h: int, c: Dictionary, pestana: bool, para_dentro: int) -> void:
	p.r(x, y, w, h, c["branco"])
	p.px(x, y, c["skin"])
	p.px(x + w - 1, y, c["skin"])
	p.px(x, y + h - 1, c["skin"])
	p.px(x + w - 1, y + h - 1, c["skin"])
	p.r(x + 1, y, w - 2, 2, c["tinta"])
	var ix := x + (4 if para_dentro > 0 else 2)
	p.r(ix, y + 3, 7, 7, c["iris"])
	p.r(ix + 5, y + 4, 2, 5, c["iris_sombra"])
	p.r(ix + 2, y + 5, 3, 4, c["tinta"])
	p.r(ix + 1, y + 4, 2, 2, Color.WHITE)
	p.r(x + 2, y + h - 1, w - 4, 1, c["s_sh"])
	if pestana:
		p.r(x - 1, y + 2, 1, 3, c["tinta"])
		p.r(x + w, y + 2, 1, 3, c["tinta"])


static func _aro(p: _Pincel, x: int, y: int, w: int, h: int, tinta: Color) -> void:
	p.r(x, y, w, 1, tinta)
	p.r(x, y + h - 1, w, 1, tinta)
	p.r(x, y, 1, h, tinta)
	p.r(x + w - 1, y, 1, h, tinta)


static func _cabelo_frente(p: _Pincel, a: Dictionary, m: Dictionary, c: Dictionary) -> void:
	var estilo := str(a["cabelo"])
	var f: bool = m["f"]
	var hx := int(m["hx"])
	var ht := int(m["ht"])
	var hw := int(m["hw"])
	var coroa := int(m["coroa"])
	if f:
		match estilo:
			"ondas", "cacheado":
				_cabelo_ondas(p, hx, ht, hw, coroa, int(m["pernas_y"]), c)
			"chanel":
				_cabelo_chanel(p, hx, ht, hw, coroa, int(m["rosto"]), c)
			"rabo":
				_cabelo_rabo(p, hx, ht, hw, coroa, int(m["cx"]), c)
			"franja":
				_cabelo_liso(p, hx, ht, hw, coroa, int(m["pernas_y"]), c, true)
			_:
				_cabelo_liso(p, hx, ht, hw, coroa, int(m["pernas_y"]), c, false)
		return
	match estilo:
		"longo":
			p.e(hx - 2, coroa, hw + 4, 22, c["hair"])
			p.r(hx + 4, coroa + 3, 5, 8, c["h_li"])
			p.r(hx - 2, ht + 16, 5, 18, c["hair"])
			p.r(hx + hw - 3, ht + 16, 5, 22, c["h_sh"])
		"cacheado":
			p.e(hx - 4, coroa, 18, 16, c["hair"])
			p.e(hx + hw - 14, coroa + 2, 18, 16, c["h_sh"])
			p.e(hx + 6, coroa + 2, 16, 14, c["hair"])
			p.e(hx + 8, coroa + 4, 6, 6, c["h_li"])
		"raspado":
			p.e(hx + 4, ht - 2, hw - 8, 14, c["hair"])
			p.r(hx + 8, ht, 6, 4, c["h_li"])
			p.r(hx + 2, ht + 4, 4, 10, c["h_sh"])
			p.r(hx + hw - 6, ht + 4, 4, 10, c["h_sh"])
		_:
			# Volume com mecha clara. A franja para acima da sobrancelha.
			p.r(hx + (hw >> 1) - 2, coroa, 4, 2, c["hair"])
			p.e(hx - 6, coroa + 1, hw + 12, 16, c["hair"])
			p.r(hx + 7, coroa + 3, 3, 9, c["h_li"])
			p.r(hx + 3, ht + 1, hw - 10, 3, c["hair"])
			p.r(hx + hw - 14, ht + 2, 8, 3, c["h_sh"])
			p.r(hx - 5, coroa + 8, 7, 20, c["hair"])
			p.r(hx + hw - 2, coroa + 8, 7, 22, c["h_sh"])


static func _cabelo_liso(p: _Pincel, hx: int, ht: int, hw: int, coroa: int, pernas_y: int, c: Dictionary, franja: bool) -> void:
	p.e(hx - 4, coroa, hw + 8, 22, c["hair"])
	p.r(hx + 6, coroa + 4, 4, 10, c["h_li"])
	if franja:
		p.r(hx + 2, ht + 2, hw - 4, 8, c["hair"])
		p.r(hx + 4, ht + 2, 4, 5, c["h_li"])
	else:
		p.r(hx + 8, ht + 2, hw - 16, 5, c["hair"])
	var y := coroa + 10
	p.r(hx - 5, y, 7, pernas_y - y - 4, c["hair"])
	p.r(hx - 3, y + 4, 2, 14, c["h_li"])
	p.r(hx + hw - 2, y, 7, pernas_y - y - 2, c["h_sh"])


static func _cabelo_ondas(p: _Pincel, hx: int, ht: int, hw: int, coroa: int, pernas_y: int, c: Dictionary) -> void:
	p.e(hx - 6, coroa, 20, 18, c["hair"])
	p.e(hx + hw - 14, coroa, 20, 18, c["h_sh"])
	p.e(hx + 6, coroa + 2, 16, 14, c["hair"])
	p.e(hx + 8, coroa + 4, 6, 6, c["h_li"])
	var y := ht + 18
	var passo := 0
	while y < pernas_y - 8:
		var desvio := 2 if passo % 2 == 0 else 0
		p.e(hx - 8 + desvio, y, 12, 12, c["hair"])
		p.e(hx + hw - 4 - desvio, y + 2, 12, 12, c["h_sh"])
		y += 10
		passo += 1


static func _cabelo_chanel(p: _Pincel, hx: int, ht: int, hw: int, coroa: int, rosto: int, c: Dictionary) -> void:
	p.e(hx - 4, coroa, hw + 8, 22, c["hair"])
	p.r(hx + 6, coroa + 4, 4, 8, c["h_li"])
	p.r(hx + 6, ht + 4, hw - 12, 4, c["hair"])
	var compr := rosto - 4
	p.r(hx - 4, ht + 12, 8, compr, c["hair"])
	p.r(hx - 2, ht + 16, 2, 10, c["h_li"])
	p.r(hx + hw - 4, ht + 12, 8, compr + 2, c["h_sh"])
	p.r(hx - 2, ht + 12 + compr - 4, 6, 4, c["hair"])
	p.r(hx + hw - 4, ht + 12 + compr - 2, 6, 4, c["h_sh"])


static func _cabelo_rabo(p: _Pincel, hx: int, ht: int, hw: int, coroa: int, cx: int, c: Dictionary) -> void:
	p.e(hx - 2, coroa, hw + 4, 20, c["hair"])
	p.r(hx + 6, coroa + 4, 4, 8, c["h_li"])
	p.r(cx + 6, ht + 2, 10, 6, c["h_sh"])
	p.r(cx + 8, ht + 8, 8, 28, c["hair"])
	p.r(cx + 10, ht + 12, 2, 14, c["h_li"])


static func _pernas_sentado(p: _Pincel, m: Dictionary, c: Dictionary) -> void:
	var cx := int(m["cx"])
	var y := int(m["pernas_y"])
	var lw := int(m["lw"])
	var coxa_h := lw + 3
	var cor: Color = c["pants"]
	var sombra: Color = c["p_sh"]
	var luz: Color = c["p_li"]
	if m["f"] and not m["saia"]:
		coxa_h = 6
	var largura := 28 if m["saia"] else 22
	var x := cx - (6 if m["saia"] else 2)
	p.r(x, y, largura, coxa_h, cor)
	p.r(x, y, largura, 1, luz)
	p.r(x + largura - 5, y, 5, coxa_h, sombra)
	p.r(x, y + coxa_h - 2, largura, 2, sombra)
	var joelho := x + largura - lw - 2
	var canela := LINHA_PE - 10 - (y + coxa_h)
	if canela > 0:
		var pele: bool = m["f"]
		var canela_cor: Color = c["skin"] if pele else cor
		var canela_sombra: Color = c["s_sh"] if pele else sombra
		p.r(joelho, y + coxa_h, lw + 1, canela, canela_cor)
		p.r(joelho + lw - 1, y + coxa_h, 2, canela, canela_sombra)
		if pele and not m["saia"]:
			p.r(joelho, LINHA_PE - 16, lw + 1, 6, c["meia"])
	_sapato(p, joelho - 1, lw + 3, c, m["saia"])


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
	return Color(c.r * k, c.g * k, c.b * k, c.a)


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
		if w <= 0 or h <= 0:
			return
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
