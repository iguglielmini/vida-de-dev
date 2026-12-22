extends AppCelular
## Home do smartphone V4: retrato fixo, grade 3×3, duas páginas, ícone do app aberto em ouro,
## bloqueados em cinza, hora e bateria reais e o botão Fechar celular. Fica sempre na tela,
## mesmo com o painel aberto. Coordenadas locais do manifesto celular_v4 (carcaça 190×354).

const PASTA_ICONES := "res://assets/art/ui/celular_v4/icones/"
const CABECALHO := Rect2(14, 39, 162, 43)
const GRADE := Rect2(14, 87, 162, 195)
const CELULA := Vector2(54, 65)
const PAGINACAO := Rect2(14, 287, 162, 24)
const FECHAR := Rect2(14, 314, 162, 23)
## Nome do app: um tamanho só para a grade inteira. Em VT323 13 px o maior nome
## ("Expediente") mede 52 px e cabe na célula de 54 px sem encostar no vizinho.
const TAMANHO_NOME := 13
const LARGURA_NOME := 54.0
## [id ou "", rótulo, ícone, página, estado]. estado: ativo, bloqueado, planejado.
## Rotas reais: vagas = Linkadão, empregos = Contratos. Estudos e Evolução não têm rota.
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
var _selecionado := ""
var _hora: Label
var _bateria: Label
var _grade: Control
var _indicador: Label
var _pontos: Label
var _aviso_home: Label
var _botoes: Array[Button] = []
var _arrasto := Vector2.ZERO
var _arrastando := false
var _tween_aviso: Tween


func _ready() -> void:
	size = Vector2(190, 354)
	mouse_filter = Control.MOUSE_FILTER_PASS
	montar()


func titulo() -> String:
	return "INÍCIO"


func subtitulo() -> String:
	var s := Game.state
	return "Saldo %s · %d contas abertas" % [Finance.formatar_curto(s.saldo, s.moeda), Banco.contas_abertas(s).size()]


func montar() -> void:
	_pagina = celular.pagina_home() if celular else 0
	_hora = _rotulo("", Rect2(CABECALHO.position, Vector2(80, 18)), 17, TemaCelularV4.CREME)
	add_child(_hora)
	_bateria = _rotulo("", Rect2(CABECALHO.position + Vector2(82, 0), Vector2(80, 18)), 17, TemaCelularV4.VERDE)
	_bateria.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_bateria)
	var marca := _rotulo("</> Vida de Dev </>", Rect2(CABECALHO.position + Vector2(0, 21), Vector2(162, 20)), 16, TemaCelularV4.OURO)
	marca.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(marca)

	_grade = Control.new()
	_grade.name = "Grade"
	_grade.position = GRADE.position
	_grade.size = GRADE.size
	_grade.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_grade)

	var nav := Control.new()
	nav.name = "Paginacao"
	nav.position = PAGINACAO.position
	nav.size = PAGINACAO.size
	add_child(nav)
	nav.add_child(_botao_nav("‹", Vector2(0, 0), Vector2(34, 24), _ir_pagina.bind(-1), "Anterior"))
	_pontos = _rotulo("", Rect2(36, -2, 90, 12), 12, TemaCelularV4.OURO)
	_pontos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(_pontos)
	_indicador = _rotulo("", Rect2(36, 8, 90, 16), 15, TemaCelularV4.CREME)
	_indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav.add_child(_indicador)
	nav.add_child(_botao_nav("›", Vector2(128, 0), Vector2(34, 24), _ir_pagina.bind(1), "Proxima"))

	var fechar := Button.new()
	fechar.name = "FecharCelular"
	fechar.text = "✕ Fechar"
	fechar.position = FECHAR.position
	fechar.size = FECHAR.size
	fechar.add_theme_font_size_override("font_size", 16)
	TemaCelularV4.aplicar(fechar)
	fechar.add_theme_stylebox_override("normal", TemaCelularV4.caixa(TemaCelularV4.FUNDO, Color("#3A3550"), 1, 6))
	fechar.add_theme_stylebox_override("hover", TemaCelularV4.caixa(TemaCelularV4.CARD, TemaCelularV4.LILAS, 1, 6))
	fechar.add_theme_stylebox_override("pressed", TemaCelularV4.caixa(TemaCelularV4.CARD.darkened(0.15), TemaCelularV4.OURO, 2, 6))
	fechar.add_theme_stylebox_override("focus", TemaCelularV4.caixa(Color(0, 0, 0, 0), TemaCelularV4.AZUL, 2, 6))
	fechar.pressed.connect(_fechar_celular)
	add_child(fechar)

	# Aviso curto sobre a linha da marca, com fundo próprio: não cobre ícones nem rótulos.
	_aviso_home = _rotulo("", Rect2(CABECALHO.position + Vector2(0, 21), Vector2(162, 20)), 15, TemaCelularV4.FUNDO)
	_aviso_home.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso_home.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aviso_home.clip_text = true
	_aviso_home.add_theme_stylebox_override("normal", TemaCelularV4.caixa(TemaCelularV4.OURO, TemaCelularV4.OURO, 1, 4))
	_aviso_home.visible = false
	add_child(_aviso_home)

	atualizar_status(Game.state)
	_montar_pagina()


func primeiro_foco() -> Control:
	for b in _botoes:
		if str(b.get_meta("app_id", "")) == _selecionado and _selecionado != "":
			return b
	return _primeiro


func atualizar_status(s: GameState) -> void:
	if s == null:
		return
	if _hora:
		_hora.text = GameClock.formatar_hora(s.minuto)
	if _bateria:
		# A bateria do aparelho é a energia do dev: mesmo número do HUD.
		_bateria.text = "%d%% ▮" % s.energia


func pagina() -> int:
	return _pagina


func mostrar_pagina(p: int) -> void:
	var anterior := _pagina
	_pagina = clampi(p, 0, 1)
	if celular:
		celular.definir_pagina_home(_pagina)
	_montar_pagina()
	if _pagina != anterior:
		# Troca de página desliza alguns pixels no sentido do gesto (parada com reduzir movimento).
		EstiloLinkadao.entrar(_grade, Vector2(10 if _pagina > anterior else -10, 0))


## Destaca em ouro o app aberto no painel ("" sem painel). Não muda de página.
func marcar_selecionado(id: String) -> void:
	_selecionado = id
	for b in _botoes:
		_pintar(b)


func selecionado() -> String:
	return _selecionado


func botoes() -> Array[Button]:
	return _botoes


func atualizar_badges() -> void:
	_montar_pagina(false)


func avisar_home(texto: String) -> void:
	_aviso_home.text = texto
	_aviso_home.visible = true
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(2.5)
	_tween_aviso.tween_callback(_aviso_home.hide)


func _montar_pagina(focar := true) -> void:
	var foco_id := ""
	var dono := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if dono != null and dono.has_meta("rotulo") and _botoes.has(dono):
		foco_id = str(dono.get_meta("rotulo"))
	for filho in _grade.get_children():
		_grade.remove_child(filho)
		filho.queue_free()
	_botoes.clear()
	_primeiro = null
	_indicador.text = "%d / 2" % (_pagina + 1)
	_pontos.text = "● ○" if _pagina == 0 else "○ ●"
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
	if focar:
		var alvo := primeiro_foco()
		if foco_id != "":
			for b in _botoes:
				if str(b.get_meta("rotulo")) == foco_id:
					alvo = b
		if alvo and is_inside_tree():
			alvo.grab_focus()


func _bloco(app: Array, indice: int) -> Button:
	var coluna := indice % 3
	var linha := int(indice / 3.0)
	var b := Button.new()
	b.name = "App_" + (str(app[0]) if str(app[0]) != "" else str(app[1]))
	b.position = Vector2(coluna * CELULA.x, linha * CELULA.y)
	b.size = CELULA
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.tooltip_text = str(app[1])
	b.set_meta("app_id", str(app[0]))
	b.set_meta("estado", str(app[4]))
	b.set_meta("rotulo", str(app[1]))
	var icone := TextureRect.new()
	icone.name = "Icone"
	icone.texture = load(PASTA_ICONES + str(app[2]))
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.position = Vector2(5, 2)
	icone.size = Vector2(44, 44)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(icone)
	var nome := Label.new()
	nome.name = "Nome"
	nome.text = str(app[1])
	nome.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Fonte e posição explícitas: o nome é centralizado pela medida real do texto,
	# sem depender do alinhamento nem do recorte do Label (que deslocavam o texto).
	var fonte_nome: Font = UiTheme.FONTE_TEXTO if UiTheme.FONTE_TEXTO else ThemeDB.fallback_font
	nome.add_theme_font_override("font", fonte_nome)
	nome.add_theme_font_size_override("font_size", TAMANHO_NOME)
	var largura := ceilf(fonte_nome.get_string_size(nome.text, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_NOME).x)
	nome.position = Vector2(roundf((LARGURA_NOME - largura) / 2.0), 48)
	nome.size = Vector2(largura, 14)
	nome.set_meta("largura_texto", largura)
	b.add_child(nome)
	var estado := str(app[4])
	if estado == "ativo":
		nome.add_theme_color_override("font_color", TemaCelularV4.CREME)
		b.pressed.connect(_abrir.bind(str(app[0])))
		var novas := _badge(str(app[0]))
		if novas > 0:
			var selo := Label.new()
			selo.name = "Selo"
			selo.text = str(novas)
			selo.position = Vector2(36, -2)
			selo.size = Vector2(18, 16)
			selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			selo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			selo.add_theme_font_size_override("font_size", 13)
			selo.add_theme_color_override("font_color", TemaCelularV4.FUNDO)
			var fundo := TemaCelularV4.caixa(TemaCelularV4.OURO, TemaCelularV4.FUNDO, 1, 8)
			fundo.set_content_margin_all(0)
			selo.add_theme_stylebox_override("normal", fundo)
			selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(selo)
	else:
		icone.modulate = Color(0.5, 0.5, 0.55, 1)
		nome.add_theme_color_override("font_color", Color("#818595"))
		b.pressed.connect(_indisponivel.bind(str(app[1]), estado))
	b.focus_entered.connect(_pintar.bind(b))
	b.focus_exited.connect(_pintar.bind(b))
	b.mouse_entered.connect(_pintar.bind(b))
	b.mouse_exited.connect(_pintar.bind(b))
	_pintar(b)
	return b


func _badge(id: String) -> int:
	if Game.state == null:
		return 0
	if id == "mensagens":
		return ProcessoSeletivo.nao_lidas(Game.state)
	if id == "vagas":
		return GeradorVagas.novas_hoje(Game.state)
	return 0


func _abrir(id: String) -> void:
	if celular:
		celular.selecionar_app(id)


func _indisponivel(rotulo: String, estado: String) -> void:
	var texto := "%s: em breve." % rotulo if estado == "planejado" else "%s indisponível." % rotulo
	avisar_home(texto)


func _fechar_celular() -> void:
	if celular:
		celular.fechar()


func _ir_pagina(delta: int) -> void:
	mostrar_pagina(_pagina + delta)


func _botao_nav(texto: String, pos: Vector2, tam: Vector2, acao: Callable, nome: String) -> Button:
	var b := Button.new()
	b.name = nome
	b.text = texto
	b.position = pos
	b.size = tam
	b.add_theme_font_size_override("font_size", 22)
	# Setas leves, como na referência: sem caixa; só realce no toque, mouse e foco.
	b.add_theme_stylebox_override("normal", TemaCelularV4.caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6))
	b.add_theme_stylebox_override("hover", TemaCelularV4.caixa(Color(TemaCelularV4.LILAS, 0.16), Color(0, 0, 0, 0), 0, 6))
	b.add_theme_stylebox_override("pressed", TemaCelularV4.caixa(Color(TemaCelularV4.OURO, 0.2), Color(0, 0, 0, 0), 0, 6))
	b.add_theme_stylebox_override("focus", TemaCelularV4.caixa(Color(0, 0, 0, 0), TemaCelularV4.AZUL, 2, 6))
	b.add_theme_stylebox_override("disabled", TemaCelularV4.caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6))
	for chave in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(chave, TemaCelularV4.CREME)
	b.add_theme_color_override("font_pressed_color", TemaCelularV4.OURO)
	b.add_theme_color_override("font_disabled_color", Color("#4A5060"))
	b.pressed.connect(acao)
	return b


func _rotulo(texto: String, r: Rect2, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = r.position
	l.size = r.size
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _pintar(b: Button) -> void:
	var aberto := str(b.get_meta("app_id", "")) == _selecionado and _selecionado != ""
	var foco := b.has_focus()
	var hover := b.is_hovered()
	var estilo: StyleBoxFlat
	if aberto:
		estilo = TemaCelularV4.caixa(Color(TemaCelularV4.OURO, 0.14), TemaCelularV4.OURO, 2, 6)
	elif foco:
		estilo = TemaCelularV4.caixa(Color(TemaCelularV4.AZUL, 0.10), TemaCelularV4.AZUL, 2, 6)
	elif hover:
		estilo = TemaCelularV4.caixa(Color(TemaCelularV4.LILAS, 0.12), Color(0, 0, 0, 0), 0, 6)
	else:
		estilo = TemaCelularV4.caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6)
	for chave in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(chave, estilo)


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
	var pos := Vector2.ZERO
	var pressionado := false
	var solto := false
	if event is InputEventScreenTouch:
		var toque := event as InputEventScreenTouch
		pos = toque.position
		pressionado = toque.pressed
		solto = not toque.pressed
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mouse := event as InputEventMouseButton
		pos = mouse.position
		pressionado = mouse.pressed
		solto = not mouse.pressed
	else:
		return
	if pressionado:
		_arrasto = pos
		_arrastando = true
	elif solto and _arrastando:
		_soltar_swipe(pos)


func _soltar_swipe(fim: Vector2) -> void:
	_arrastando = false
	var delta := fim.x - _arrasto.x
	if absf(delta) < 40.0 or absf(fim.y - _arrasto.y) > absf(delta):
		return
	mostrar_pagina(_pagina + (-1 if delta > 0.0 else 1))
	accept_event()
