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


## Clique ou toque em andamento sobre o card (o app adia remontar a lista enquanto isso).
func apertado() -> bool:
	return _apertado


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		pressed.emit()
		accept_event()
		return
	# Com emulate_touch_from_mouse (project.godot) cada clique chega duas vezes: o mouse
	# real e um toque emulado (device DEVICE_ID_EMULATION); com toque real, o inverso.
	# Só o evento real conta. Antes o toque emulado sobrescrevia o início do clique com
	# outra base de coordenadas e o card nunca emitia `pressed`.
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var apertou := false
	var soltou := false
	var local := Vector2.ZERO
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mouse := event as InputEventMouseButton
		apertou = mouse.pressed
		soltou = not mouse.pressed
		local = mouse.position
	elif event is InputEventScreenTouch:
		var toque := event as InputEventScreenTouch
		if toque.canceled:
			_apertado = false
			return
		apertou = toque.pressed
		soltou = not toque.pressed
		local = toque.position
	else:
		return
	# Mesma base para início e fim: posição na tela. Se a lista rolou no meio do gesto, a
	# distância medida é a do dedo, e o arrasto vira rolagem, não clique.
	var tela := get_global_transform_with_canvas() * local
	if apertou:
		_apertado = true
		_inicio = tela
	elif soltou and _apertado:
		_apertado = false
		# Soltar fora do card cancela, como num botão.
		if tela.distance_to(_inicio) <= ARRASTO_MAXIMO and Rect2(Vector2.ZERO, size).has_point(local):
			grab_focus()
			pressed.emit()
			accept_event()


func _notification(what: int) -> void:
	# Lista escondida (abriu detalhe, trocou de aba) no meio do gesto: nada fica preso.
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_apertado = false
