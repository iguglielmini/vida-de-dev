class_name EfeitoDesligar
extends CanvasLayer
## Saída do jogo: o terminal "desliga o computador" e a tela apaga como um monitor de tubo
## (encolhe para uma linha, depois para um ponto). Com "Reduzir movimento", só mostra o texto.
## A digitação toca clique de tecla no barramento Efeitos.

const LINHAS := [
	["$ sudo shutdown -h now", Paleta.VERDE],
	["  salvando suas desculpas... ok", Paleta.CINZA_CLARO],
	["  encerrando reuniões que podiam ser e-mail... ok", Paleta.CINZA_CLARO],
	["  até amanhã, dev.", Paleta.AMARELO],
]
const TEMPO_POR_LINHA := 0.35
const PALCO := Vector2(844, 390)

var _som: SomDigitacao


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_som = SomDigitacao.new()
	_som.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_som)


func desligar() -> void:
	var som := get_node_or_null("/root/Som")
	if som != null:
		som.parar_musica()
		som.parar_escritorio()
	var tela := get_viewport().get_visible_rect().size
	var fundo := ColorRect.new()
	fundo.color = Paleta.FUNDO_TERMINAL
	fundo.modulate.a = 0.0
	fundo.size = tela
	add_child(fundo)

	var caixa := VBoxContainer.new()
	caixa.position = Vector2(40, 34) + (tela - PALCO) / 2.0
	caixa.add_theme_constant_override("separation", 0)
	add_child(caixa)
	var rotulos: Array[Label] = []
	for linha in LINHAS:
		var r := Label.new()
		r.theme_type_variation = "Terminal"
		r.text = linha[0]
		r.add_theme_color_override("font_color", linha[1])
		r.visible_ratio = 0.0
		caixa.add_child(r)
		rotulos.append(r)

	if _reduzir_movimento():
		fundo.modulate.a = 1.0
		for r in rotulos:
			r.visible_ratio = 1.0
		await get_tree().create_timer(0.8).timeout
		get_tree().quit()
		return

	_som.acompanhar(rotulos)
	var t := create_tween()
	t.tween_property(fundo, "modulate:a", 0.92, 0.2)
	for r in rotulos:
		t.tween_property(r, "visible_ratio", 1.0, TEMPO_POR_LINHA)
		t.tween_interval(0.08)
	t.tween_interval(0.4)
	await t.finished
	_som.parar()

	# Tira uma "foto" da tela atual para encolher como um monitor de tubo.
	await RenderingServer.frame_post_draw
	var foto := TextureRect.new()
	foto.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_SCALE
	foto.size = tela
	foto.pivot_offset = tela / 2.0
	var preto := ColorRect.new()
	preto.color = Color.BLACK
	preto.size = tela
	add_child(preto)
	add_child(foto)
	fundo.hide()
	caixa.hide()

	t = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(foto, "scale:y", 0.006, 0.22)
	t.parallel().tween_property(foto, "modulate", Color(1.8, 1.8, 1.8), 0.22)
	await t.finished
	foto.hide()

	var linha := ColorRect.new()
	linha.color = Color.WHITE
	linha.size = Vector2(tela.x, 3)
	linha.position = Vector2(0, tela.y / 2.0 - 1.5)
	linha.pivot_offset = linha.size / 2.0
	add_child(linha)
	t = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(linha, "scale:x", 0.0, 0.18)
	await t.finished
	linha.hide()

	var ponto := ColorRect.new()
	ponto.color = Color.WHITE
	ponto.size = Vector2(6, 6)
	ponto.position = tela / 2.0 - Vector2(3, 3)
	add_child(ponto)
	t = create_tween()
	t.tween_property(ponto, "modulate:a", 0.0, 0.5)
	await t.finished
	await get_tree().create_timer(0.15).timeout
	get_tree().quit()


func _reduzir_movimento() -> bool:
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))
