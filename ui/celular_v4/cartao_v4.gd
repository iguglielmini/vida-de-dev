class_name CartaoV4
extends PanelContainer
## Card clicável do Linkadão V4. É um contêiner (a altura acompanha o conteúdo e a
## quebra de linha) que responde como botão: clique, toque e ui_accept emitem `pressed`.
## Foco visível em ouro; hover em azul. O conteúdo fica em `linha` (HBoxContainer).

signal pressed

var linha: HBoxContainer
var _normal: StyleBox
var _hover: StyleBox
var _foco: StyleBox
var _apertado := false
var _inicio := Vector2.ZERO
const ARRASTO_MAXIMO := 8.0


func _init(altura_minima: float = 0.0) -> void:
	focus_mode = Control.FOCUS_ALL
	# PASS: o arrasto continua chegando ao ScrollContainer (rolagem por toque).
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(0, altura_minima)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_normal = _caixa(TemaCelularV4.CARD, TemaCelularV4.AZUL.darkened(0.35), 1)
	_hover = _caixa(TemaCelularV4.CARD.lightened(0.05), TemaCelularV4.AZUL, 2)
	_foco = _caixa(TemaCelularV4.CARD.lightened(0.05), TemaCelularV4.OURO, 2)
	add_theme_stylebox_override("panel", _normal)
	linha = HBoxContainer.new()
	linha.name = "Linha"
	linha.add_theme_constant_override("separation", 8)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.alignment = BoxContainer.ALIGNMENT_BEGIN
	add_child(linha)
	focus_entered.connect(_pintar)
	focus_exited.connect(_pintar)
	mouse_entered.connect(_pintar)
	mouse_exited.connect(_pintar)


func destacado() -> bool:
	return has_focus()


func _caixa(fundo: Color, borda: Color, largura: int) -> StyleBoxFlat:
	var sb := TemaCelularV4.caixa(fundo, borda, largura, 4)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb


func _pintar() -> void:
	var estilo := _normal
	if has_focus():
		estilo = _foco
	elif get_global_rect().has_point(get_global_mouse_position()):
		estilo = _hover
	add_theme_stylebox_override("panel", estilo)


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		pressed.emit()
		accept_event()
		return
	var apertou := false
	var soltou := false
	var pos := Vector2.ZERO
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mouse := event as InputEventMouseButton
		apertou = mouse.pressed
		soltou = not mouse.pressed
		pos = mouse.global_position
	elif event is InputEventScreenTouch:
		var toque := event as InputEventScreenTouch
		apertou = toque.pressed
		soltou = not toque.pressed
		pos = toque.position
	else:
		return
	if apertou:
		_apertado = true
		_inicio = pos
	elif soltou and _apertado:
		_apertado = false
		# Toque que virou arrasto é rolagem, não clique.
		if pos.distance_to(_inicio) <= ARRASTO_MAXIMO:
			grab_focus()
			pressed.emit()
			accept_event()
