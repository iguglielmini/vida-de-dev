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
	_dev.escala = 2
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
	_colega.visible = not viagem and (not casa or j.get("fase", "") in ["onboarding", "daily", "interrupcao"])
	_colega.escala = 1 if casa else 2
	_colega.aparencia = Trabalho.colega(Game.state)["aparencia"]
	queue_redraw()

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_tempo += delta
	var passo := 0 if Settings.reduzir_movimento else int(_tempo * 6)
	_dev.position = Vector2(28, 102 + (0 if Settings.reduzir_movimento else roundi(sin(_tempo * 2))))
	var em_casa: bool = Game.state.trabalho.get("jornada", {}).get("local", "casa") == "casa"
	_colega.position = Vector2(160 if em_casa else 144, (90 if em_casa else 102) + (0 if Settings.reduzir_movimento else roundi(sin(_tempo * 2 + 1))))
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
	caixa(110, 156, 110, 12, Paleta.AMARELO_ESCURO)
	caixa(118, 168, 8, 64, Paleta.TINTA)
	caixa(208, 168, 8, 64, Paleta.TINTA)
	caixa(132, 96, 86, 59, Paleta.TINTA)
	caixa(136, 100, 78, 50, Paleta.FUNDO_TERMINAL)
	caixa(144, 110, 26 + posmod(_ultimo, 4) * 6, 3, Paleta.VERDE)
	caixa(144, 119, 40, 3, Paleta.AZUL_FOCO)
	caixa(144, 128, 30, 3, Paleta.ROSA)
	caixa(16, 188, 86, 12, Paleta.AZUL)
	caixa(24, 200, 8, 32, Paleta.TINTA)
