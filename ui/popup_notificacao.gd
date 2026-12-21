class_name PopupNotificacao
extends Control
## Popup modal de notificação. Só apresenta título, mensagem e tipo.
## Não valida regra de jogo e não grava save.

signal fechado

enum Tipo { ERRO, ALERTA, INFORMACAO, SUCESSO }

const ICONES := {
	Tipo.ERRO: "res://assets/art/ui/popup/erro.png",
	Tipo.ALERTA: "res://assets/art/ui/popup/alerta.png",
	Tipo.INFORMACAO: "res://assets/art/ui/popup/info.png",
	Tipo.SUCESSO: "res://assets/art/ui/popup/sucesso.png",
}
const DURACAO := 0.16
const LARGURA := 500.0
const ALTURA := 188.0

var _fundo: ColorRect
var _painel: PanelContainer
var _icone: TextureRect
var _titulo: Label
var _mensagem: Label
var _botao: Button
var _tipo: Tipo = Tipo.ERRO
var _aberto := false
var _animando := false
var _tween: Tween
var _campo_retorno: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	visible = false
	z_index = 40
	_montar()


func aberto() -> bool:
	return _aberto


func tipo_atual() -> Tipo:
	return _tipo


func titulo_atual() -> String:
	return _titulo.text if _titulo else ""


func mensagem_atual() -> String:
	return _mensagem.text if _mensagem else ""


func mostrar(tipo: Tipo, titulo: String, mensagem: String, campo_retorno: Control = null, texto_botao := "") -> void:
	_garantir()
	_tipo = tipo
	_campo_retorno = campo_retorno
	_titulo.text = titulo
	_mensagem.text = mensagem
	_icone.texture = load(str(ICONES[tipo]))
	_botao.text = texto_botao if texto_botao != "" else ("Corrigir" if tipo == Tipo.ERRO or tipo == Tipo.ALERTA else "Entendi")
	_aberto = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_botao.grab_focus()
	if tipo == Tipo.ERRO or tipo == Tipo.ALERTA:
		var som := get_node_or_null("/root/Som")
		if som != null:
			som.erro()
	if _sem_animacao():
		_aplicar_pose_parada()
		return
	_animar_abertura()


func mostrar_erro(erro: Dictionary, campo_retorno: Control = null) -> void:
	mostrar(
		tipo_de(str(erro.get("tipo", "erro"))),
		str(erro.get("titulo", "")),
		str(erro.get("mensagem", "")),
		campo_retorno
	)


func fechar() -> void:
	if not _aberto:
		return
	if _sem_animacao():
		_encerrar()
		return
	_animar_fechamento()


func campo_retorno() -> Control:
	return _campo_retorno


static func tipo_de(nome: String) -> Tipo:
	match nome:
		"alerta":
			return Tipo.ALERTA
		"informacao", "info":
			return Tipo.INFORMACAO
		"sucesso":
			return Tipo.SUCESSO
		_:
			return Tipo.ERRO


func _unhandled_input(event: InputEvent) -> void:
	if not _aberto:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept"):
		fechar()
		get_viewport().set_input_as_handled()


func _gui_input(event: InputEvent) -> void:
	if not _aberto:
		return
	if event is InputEventMouseButton and event.pressed:
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		accept_event()


func _montar() -> void:
	_fundo = ColorRect.new()
	_fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fundo.color = Color(Paleta.FUNDO_MENU.r, Paleta.FUNDO_MENU.g, Paleta.FUNDO_MENU.b, 0.78)
	_fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	_painel = PanelContainer.new()
	_painel.theme_type_variation = "Janela"
	_painel.custom_minimum_size = Vector2(LARGURA, ALTURA)
	_painel.mouse_filter = Control.MOUSE_FILTER_STOP
	centro.add_child(_painel)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 10)
	_painel.add_child(coluna)

	var cabeca := HBoxContainer.new()
	cabeca.add_theme_constant_override("separation", 10)
	coluna.add_child(cabeca)

	_icone = TextureRect.new()
	_icone.custom_minimum_size = Vector2(32, 32)
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.stretch_mode = TextureRect.STRETCH_KEEP
	_icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cabeca.add_child(_icone)

	_titulo = Label.new()
	_titulo.theme_type_variation = "Titulo"
	_titulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cabeca.add_child(_titulo)

	_mensagem = Label.new()
	_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mensagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mensagem.add_theme_font_size_override("font_size", 22)
	coluna.add_child(_mensagem)

	_botao = Button.new()
	_botao.theme_type_variation = "Primario"
	_botao.custom_minimum_size = Vector2(160, 36)
	_botao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_botao.pressed.connect(fechar)
	coluna.add_child(_botao)


func _garantir() -> void:
	if _painel == null:
		_montar()


func _animar_abertura() -> void:
	_matar_tween()
	_animando = true
	_fundo.modulate.a = 0.0
	_painel.modulate.a = 0.0
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_fundo, "modulate:a", 1.0, DURACAO)
	_tween.tween_property(_painel, "modulate:a", 1.0, DURACAO)
	_tween.finished.connect(_fim_abertura, CONNECT_ONE_SHOT)


func _animar_fechamento() -> void:
	_matar_tween()
	_animando = true
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_fundo, "modulate:a", 0.0, DURACAO)
	_tween.tween_property(_painel, "modulate:a", 0.0, DURACAO)
	_tween.finished.connect(_encerrar, CONNECT_ONE_SHOT)


func _fim_abertura() -> void:
	_animando = false
	_aplicar_pose_parada()


func _aplicar_pose_parada() -> void:
	_animando = false
	_fundo.modulate.a = 1.0
	_painel.modulate.a = 1.0


func _encerrar() -> void:
	_matar_tween()
	_aberto = false
	_animando = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aplicar_pose_parada()
	fechado.emit()


func _matar_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null


func _reduzir_movimento() -> bool:
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))


func _sem_animacao() -> bool:
	return _reduzir_movimento() or DisplayServer.get_name() == "headless"
