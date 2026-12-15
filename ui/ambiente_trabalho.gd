extends Control
## Pequeno cenário pixelado original: mesa em casa, escritório e deslocamento.
var _dev: BonecoDev
var _colega: BonecoDev
var _tempo := 0.0
var _ultimo := -1

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dev = BonecoDev.new()
	_dev.sentado = true
	_dev.escala = 1
	_dev.aparencia = Game.state.personagem
	add_child(_dev)
	_colega = BonecoDev.new()
	_colega.escala = 1
	add_child(_colega)
	atualizar()

func atualizar() -> void:
	var j: Dictionary = Game.state.trabalho.get("jornada", {})
	var viagem: bool = j.get("fase", "") == "trajeto"
	_dev.visible = not viagem
	var casa: bool = j.get("local", "casa") == "casa"
	_colega.visible = not viagem and (not casa or j.get("fase", "") in ["daily", "justificativa"])
	_colega.escala = 1
	_colega.aparencia = Catalogo.chefe(str(Game.state.emprego.get("chefe", "")))["aparencia"] if j.get("fase", "") == "justificativa" else Trabalho.colega(Game.state)["aparencia"]
	if casa:
		var retrato := AtlasTexture.new()
		retrato.atlas = _colega.texture
		retrato.region = Rect2(BonecoDev.regiao_rosto(_colega.aparencia))
		_colega.texture = retrato
		_colega.custom_minimum_size = Vector2(46, 54)
		_colega.size = Vector2(46, 54)
	queue_redraw()

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_tempo += delta
	var passo := 0 if Settings.reduzir_movimento else int(_tempo * 6)
	_dev.position = Vector2(6, 98 + (0 if Settings.reduzir_movimento else roundi(sin(_tempo * 2))))
	var em_casa: bool = Game.state.trabalho.get("jornada", {}).get("local", "casa") == "casa"
	_colega.position = Vector2(154 if em_casa else 136, (93 if em_casa else 72) + (0 if Settings.reduzir_movimento else roundi(sin(_tempo * 2 + 1))))
	if passo != _ultimo:
		_ultimo = passo
		queue_redraw()

func caixa(x: float, y: float, w: float, h: float, cor: Color) -> void:
	draw_rect(Rect2(x, y, w, h), cor)

func _draw() -> void:
	if Game.state == null:
		return
	var j: Dictionary = Game.state.trabalho.get("jornada", {})
	caixa(0, 0, 236, 274, Paleta.AZUL_NOITE)
	if j.get("fase", "") == "trajeto":
		caixa(0, 0, 236, 125, Paleta.AZUL_FOCO)
		for i in 5:
			var x := float(posmod(i * 60 - _ultimo * 4, 300) - 60)
			caixa(x, 35 + (i % 2) * 20, 40, 110, Paleta.LILAS)
			caixa(x + 8, 50 + (i % 2) * 20, 8, 12, Paleta.AMARELO)
		caixa(0, 145, 236, 129, Paleta.TEXTO_DESATIVADO)
		for i in 4:
			caixa(posmod(i * 80 - _ultimo * 8, 320) - 60, 238, 38, 4, Paleta.PAPEL)
		var modo := str(j.get("transporte_volta" if j.get("volta", false) else "transporte", "onibus"))
		if modo == "pe":
			caixa(110, 160, 18, 28, Paleta.ROSA)
			caixa(112, 144, 14, 14, Paleta.PAPEL)
			var passo := 0 if Settings.reduzir_movimento else posmod(_ultimo, 2) * 8
			draw_line(Vector2(115, 188), Vector2(106 - passo, 216), Paleta.AZUL_NOITE, 6)
			draw_line(Vector2(124, 188), Vector2(136 + passo, 216), Paleta.AZUL_NOITE, 6)
		elif modo in ["bicicleta", "moto"]:
			draw_circle(Vector2(80, 216), 14, Paleta.TINTA)
			draw_circle(Vector2(156, 216), 14, Paleta.TINTA)
			draw_line(Vector2(80, 216), Vector2(126, 186), Paleta.AMARELO, 4)
			draw_line(Vector2(126, 186), Vector2(156, 216), Paleta.AMARELO, 4)
			caixa(108, 155, 16, 36, Paleta.ROSA)
			caixa(112, 141, 14, 14, Paleta.PAPEL)
		else:
			caixa(48, 160, 148, 52, Paleta.AMARELO if modo == "onibus" else Paleta.VERDE)
			for i in (4 if modo == "onibus" else 2):
				caixa(60 + i * 30, 169, 23, 18, Paleta.AZUL_NOITE)
			draw_circle(Vector2(76, 215), 12, Paleta.TINTA)
			draw_circle(Vector2(168, 215), 12, Paleta.TINTA)
		return
	var casa: bool = j.get("local", "casa") == "casa"
	caixa(8, 12, 108, 76, Paleta.TINTA)
	caixa(12, 16, 100, 68, Paleta.AZUL_FOCO)
	caixa(60, 16, 4, 68, Paleta.PAPEL)
	caixa(12, 48, 100, 4, Paleta.PAPEL)
	caixa(0, 232, 236, 42, Paleta.DESATIVADO if casa else Paleta.LILAS)
	# Cadeira com encosto, assento, coluna e rodízios.
	caixa(24, 146, 16, 65, Paleta.TINTA)
	caixa(28, 150, 12, 56, Paleta.AZUL)
	caixa(32, 206, 65, 10, Paleta.TINTA)
	caixa(36, 206, 56, 6, Paleta.AZUL)
	caixa(57, 216, 6, 29, Paleta.TINTA)
	caixa(36, 244, 48, 5, Paleta.TINTA)
	caixa(34, 249, 10, 5, Paleta.TINTA)
	caixa(78, 249, 10, 5, Paleta.TINTA)
	# Mesa, monitor com moldura/pedestal, teclado, mouse e gabinete.
	caixa(106, 177, 122, 10, Paleta.AMARELO_ESCURO)
	caixa(112, 187, 7, 57, Paleta.TINTA)
	caixa(216, 187, 7, 57, Paleta.TINTA)
	caixa(129, 85, 94, 72, Paleta.TINTA)
	caixa(133, 89, 86, 60, Paleta.FUNDO_TERMINAL)
	caixa(174, 157, 8, 12, Paleta.LILAS)
	caixa(157, 168, 42, 5, Paleta.TINTA)
	caixa(212, 152, 3, 3, Paleta.VERDE)
	caixa(117, 170, 35, 5, Paleta.CINZA_CLARO)
	for i in 7:
		caixa(119 + i * 4, 171, 2, 2, Paleta.TINTA)
	caixa(205, 169, 8, 6, Paleta.PAPEL)
	caixa(172, 195, 35, 49, Paleta.TINTA)
	caixa(176, 199, 27, 41, Paleta.LILAS)
	caixa(180, 203, 19, 3, Paleta.TINTA)
	caixa(180, 211, 4, 4, Paleta.VERDE)
	for i in 4:
		caixa(180, 222 + i * 4, 19, 2, Paleta.TEXTO_DESATIVADO)
	if j.get("fase", "") not in ["daily", "justificativa"]:
		caixa(141, 103, 26 + posmod(_ultimo, 4) * 6, 3, Paleta.VERDE)
		caixa(141, 115, 54, 3, Paleta.AZUL_FOCO)
		caixa(141, 127, 36, 3, Paleta.ROSA)
