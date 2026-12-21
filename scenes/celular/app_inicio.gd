extends AppCelular
## Home vertical do celular: grade 3×3, páginas e ações reais.

const PASTA_ICONES := "res://assets/art/ui/celular_v3/icones/"
const CELULA := Vector2(54, 74)
const GRADE_ORIGEM := Vector2(2, 43)
## [id ou "", rótulo, ícone, página, estado]
## estado: ativo, bloqueado, planejado
const APPS := [
	["vagas", "Linkadão", "linkadao.png", 0, "ativo"],
	["empregos", "Contratos", "empregos.png", 0, "ativo"],
	["banco", "Banco", "banco.png", 0, "ativo"],
	["mensagens", "Mensagens", "mensagens.png", 0, "ativo"],
	["agenda", "Agenda", "agenda.png", 0, "ativo"],
	["saude", "Saúde", "saude.png", 0, "ativo"],
	["trabalho", "Expediente", "expediente.png", 0, "ativo"],
	["transporte", "Garagem", "garagem.png", 0, "ativo"],
	["imoveis", "Imóveis", "imoveis.png", 0, "bloqueado"],
	["casa", "Casa", "casa.png", 1, "bloqueado"],
	["mochila", "Mochila", "mochila.png", 1, "bloqueado"],
	["startup", "AbreFácil", "startup.png", 1, "bloqueado"],
	["", "Estudos", "estudos.png", 1, "planejado"],
	["", "Evolução", "evolucao.png", 1, "planejado"],
]

var _primeiro: Button
var _pagina := 0
var _hora: Label
var _bateria: Label
var _grade: Control
var _indicador: Label
var _aviso_home: Label
var _botoes: Array[Button] = []
var _arrasto := Vector2.ZERO
var _arrastando := false


func _ready() -> void:
	size = Vector2(166, 318)
	montar()


func titulo() -> String:
	return "INÍCIO"


func subtitulo() -> String:
	var s := Game.state
	return "Saldo %s · %d contas abertas" % [Finance.formatar_curto(s.saldo, s.moeda), Banco.contas_abertas(s).size()]


func montar() -> void:
	_pagina = celular.pagina_home() if celular else 0
	_hora = Label.new()
	_hora.position = Vector2(2, 2)
	_hora.size = Vector2(80, 18)
	_hora.add_theme_font_size_override("font_size", 16)
	_hora.add_theme_color_override("font_color", Paleta.PAPEL)
	add_child(_hora)
	_bateria = Label.new()
	_bateria.position = Vector2(84, 2)
	_bateria.size = Vector2(80, 18)
	_bateria.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_bateria.add_theme_font_size_override("font_size", 16)
	_bateria.add_theme_color_override("font_color", Paleta.AMARELO)
	add_child(_bateria)
	var marca := Label.new()
	marca.text = "Vida de Dev"
	marca.position = Vector2(2, 20)
	marca.size = Vector2(162, 18)
	marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marca.add_theme_font_size_override("font_size", 14)
	marca.add_theme_color_override("font_color", Paleta.AMARELO)
	add_child(marca)

	_grade = Control.new()
	_grade.position = GRADE_ORIGEM
	_grade.size = Vector2(162, 222)
	add_child(_grade)

	var rodape := Control.new()
	rodape.position = Vector2(2, 272)
	rodape.size = Vector2(162, 43)
	add_child(rodape)
	var anterior := _botao_nav("‹", Vector2(0, 0), Vector2(36, 20), _ir_pagina.bind(-1))
	rodape.add_child(anterior)
	_indicador = Label.new()
	_indicador.position = Vector2(37, 0)
	_indicador.size = Vector2(88, 20)
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_indicador.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_indicador.add_theme_font_size_override("font_size", 14)
	_indicador.add_theme_color_override("font_color", Paleta.PAPEL)
	rodape.add_child(_indicador)
	var proxima := _botao_nav("›", Vector2(126, 0), Vector2(36, 20), _ir_pagina.bind(1))
	rodape.add_child(proxima)
	var dormir := Button.new()
	dormir.text = "Dormir"
	dormir.position = Vector2(0, 22)
	dormir.size = Vector2(78, 20)
	dormir.add_theme_font_size_override("font_size", 14)
	dormir.pressed.connect(celular.dormir)
	rodape.add_child(dormir)
	var fechar := Button.new()
	fechar.text = "Fechar"
	fechar.position = Vector2(84, 22)
	fechar.size = Vector2(78, 20)
	fechar.add_theme_font_size_override("font_size", 14)
	fechar.pressed.connect(celular.fechar)
	rodape.add_child(fechar)

	_aviso_home = Label.new()
	_aviso_home.position = Vector2(2, 248)
	_aviso_home.size = Vector2(162, 22)
	_aviso_home.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_home.add_theme_font_size_override("font_size", 13)
	_aviso_home.add_theme_color_override("font_color", Paleta.AMARELO)
	_aviso_home.visible = false
	add_child(_aviso_home)

	atualizar_status(Game.state)
	_montar_pagina()


func primeiro_foco() -> Control:
	return _primeiro


func atualizar_status(s: GameState) -> void:
	if _hora:
		_hora.text = GameClock.formatar_hora(s.minuto)
	if _bateria:
		_bateria.text = "%d%%" % s.energia


func pagina() -> int:
	return _pagina


func mostrar_pagina(p: int) -> void:
	_pagina = clampi(p, 0, 1)
	if celular:
		celular.definir_pagina_home(_pagina)
	_montar_pagina()


func _montar_pagina() -> void:
	for filho in _grade.get_children():
		_grade.remove_child(filho)
		filho.queue_free()
	_botoes.clear()
	_primeiro = null
	_indicador.text = "%d / 2" % (_pagina + 1)
	var i := 0
	for app in APPS:
		if int(app[3]) != _pagina:
			continue
		var b := _bloco(app, i)
		_grade.add_child(b)
		_botoes.append(b)
		if _primeiro == null:
			_primeiro = b
		i += 1
	_ligar_foco()
	if _primeiro:
		_primeiro.grab_focus()


func _bloco(app: Array, indice: int) -> Button:
	var coluna := indice % 3
	var linha := int(indice / 3.0)
	var b := Button.new()
	b.position = Vector2(coluna * CELULA.x, linha * CELULA.y)
	b.size = CELULA
	b.flat = true
	b.clip_contents = false
	b.focus_mode = Control.FOCUS_ALL
	b.tooltip_text = str(app[1])
	b.set_meta("app_id", str(app[0]))
	b.set_meta("estado", str(app[4]))
	b.set_meta("rotulo", str(app[1]))
	var icone := TextureRect.new()
	icone.texture = load(PASTA_ICONES + str(app[2]))
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.position = Vector2(5, 1)
	icone.size = Vector2(44, 44)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(icone)
	var nome := Label.new()
	nome.text = str(app[1])
	nome.position = Vector2(0, 45)
	nome.custom_minimum_size = Vector2(54, 28)
	nome.size = Vector2(54, 28)
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	nome.autowrap_mode = TextServer.AUTOWRAP_OFF
	if UiTheme.FONTE_TEXTO:
		nome.add_theme_font_override("font", UiTheme.FONTE_TEXTO)
	nome.add_theme_font_size_override("font_size", 11)
	nome.clip_text = false
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nome)
	_fixar_rotulo(nome)
	var estado := str(app[4])
	if estado == "ativo":
		nome.add_theme_color_override("font_color", Paleta.PAPEL)
		b.pressed.connect(_abrir.bind(str(app[0])))
		var novas := _badge(str(app[0]))
		if novas > 0:
			var selo := Label.new()
			selo.text = str(novas)
			selo.position = Vector2(34, 0)
			selo.size = Vector2(18, 14)
			selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			selo.add_theme_font_size_override("font_size", 12)
			selo.add_theme_color_override("font_color", Paleta.TINTA)
			selo.add_theme_color_override("font_outline_color", Paleta.AMARELO)
			selo.add_theme_constant_override("outline_size", 4)
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(selo)
	else:
		icone.modulate = Color(0.55, 0.55, 0.58, 1)
		nome.add_theme_color_override("font_color", Paleta.TEXTO_DESATIVADO)
		b.pressed.connect(_indisponivel.bind(str(app[1])))
	b.focus_entered.connect(_pintar.bind(b))
	b.focus_exited.connect(_pintar.bind(b))
	b.mouse_entered.connect(_pintar.bind(b))
	b.mouse_exited.connect(_pintar.bind(b))
	_pintar(b)
	return b


func _badge(id: String) -> int:
	if id == "mensagens":
		return ProcessoSeletivo.nao_lidas(Game.state)
	if id == "vagas":
		return GeradorVagas.novas_hoje(Game.state)
	return 0


func _abrir(id: String) -> void:
	celular.abrir_app(id)


func _indisponivel(rotulo: String) -> void:
	_aviso_home.text = "%s indisponível." % rotulo
	_aviso_home.visible = true
	celular.avisar("%s indisponível." % rotulo)


func _ir_pagina(delta: int) -> void:
	mostrar_pagina(_pagina + delta)


func _botao_nav(texto: String, pos: Vector2, tam: Vector2, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.position = pos
	b.size = tam
	b.add_theme_font_size_override("font_size", 16)
	b.pressed.connect(acao)
	return b


func _fixar_rotulo(nome: Label) -> void:
	nome.custom_minimum_size = Vector2(54, 28)
	nome.size = Vector2(54, 28)
	nome.set_deferred("size", Vector2(54, 28))


func _pintar(b: Button) -> void:
	var estilo := StyleBoxFlat.new()
	var hover := b.is_hovered()
	var foco := b.has_focus()
	if foco:
		estilo.bg_color = Color(Paleta.AZUL_NOITE, 0.55)
		estilo.border_color = Paleta.AMARELO
		estilo.set_border_width_all(2)
	elif hover:
		estilo.bg_color = Color(Paleta.AZUL_NOITE, 0.35)
		estilo.border_color = Paleta.PAPEL
		estilo.set_border_width_all(1)
	else:
		estilo.bg_color = Color(0, 0, 0, 0)
		estilo.border_color = Color(0, 0, 0, 0)
		estilo.set_border_width_all(0)
	b.add_theme_stylebox_override("normal", estilo)
	b.add_theme_stylebox_override("hover", estilo)
	b.add_theme_stylebox_override("pressed", estilo)
	b.add_theme_stylebox_override("focus", estilo)


func _ligar_foco() -> void:
	for i in _botoes.size():
		var b := _botoes[i]
		var coluna := i % 3
		if coluna > 0:
			b.focus_neighbor_left = b.get_path_to(_botoes[i - 1])
		if coluna < 2 and i + 1 < _botoes.size():
			b.focus_neighbor_right = b.get_path_to(_botoes[i + 1])
		if i >= 3:
			b.focus_neighbor_top = b.get_path_to(_botoes[i - 3])
		if i + 3 < _botoes.size():
			b.focus_neighbor_bottom = b.get_path_to(_botoes[i + 3])


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var toque := event as InputEventScreenTouch
		if toque.pressed:
			_arrasto = toque.position
			_arrastando = true
		elif _arrastando:
			_soltar_swipe(toque.position)
	elif event is InputEventScreenDrag and _arrastando:
		pass
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_arrasto = mouse.position
				_arrastando = true
			elif _arrastando:
				_soltar_swipe(mouse.position)


func _soltar_swipe(fim: Vector2) -> void:
	_arrastando = false
	var delta := fim.x - _arrasto.x
	if absf(delta) < 40.0:
		return
	if absf(fim.y - _arrasto.y) > absf(delta):
		return
	mostrar_pagina(_pagina + (-1 if delta > 0.0 else 1))
	accept_event()
