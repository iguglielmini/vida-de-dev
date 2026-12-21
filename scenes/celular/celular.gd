class_name Celular
extends Control
## O celular é o menu central. Abre por cima da cena (que escurece atrás) e o relógio
## do jogo continua andando. A home é o aparelho vertical; o app real abre em paisagem.
## A carcaça e os controles ficam num CanvasLayer acima do mundo e do HUD.

signal fechado

const APPS := {
	"inicio": preload("res://scenes/celular/app_inicio.gd"),
	"vagas": preload("res://scenes/celular/app_vagas.gd"),
	"mensagens": preload("res://scenes/celular/app_mensagens.gd"),
	"empregos": preload("res://scenes/celular/app_empregos.gd"),
	"agenda": preload("res://scenes/celular/app_agenda.gd"),
	"trabalho": preload("res://scenes/celular/app_trabalho.gd"),
	"transporte": preload("res://scenes/celular/app_transporte.gd"),
	"banco": preload("res://scenes/celular/app_banco.gd"),
	"saude": preload("res://scenes/celular/app_saude.gd"),
}
const TEMPO_AVISO := 2.5
const DURACAO_ABRIR := 0.22
const DURACAO_GUARDAR := 0.18
const DURACAO_TROCA := 0.15
const DESLOCAMENTO := 28.0
const CAMADA_CELULAR := 10
const PE_FIGURA := Vector2(196, 368)

@onready var _camada: CanvasLayer = $Camada
@onready var _overlay: Control = $Camada/Overlay
@onready var _escurecer: ColorRect = $Camada/Overlay/Escurecer
@onready var _palco: Control = $Camada/Overlay/Palco
@onready var _figura_host: Control = %Figura
@onready var _vertical: Control = %Vertical
@onready var _tela_home: Control = %TelaHome
@onready var _paisagem: Control = %Paisagem
@onready var _hora: Label = %Hora
@onready var _dia: Label = %Dia
@onready var _bateria: Label = %Bateria
@onready var _titulo: Label = %Titulo
@onready var _subtitulo: Label = %Subtitulo
@onready var _conteudo: Control = %Conteudo
@onready var _aviso: Label = %Aviso

var _app: AppCelular
var _app_id := ""
var _pagina_home := 0
var _tween_aviso: Tween
var _tween_ui: Tween
var _marca: TextureRect
var _popup: PopupNotificacao
var _figura: FiguraPersonagem
var _guardando := false
var _trocando := false
var _aberto := false


func _ready() -> void:
	_camada.layer = CAMADA_CELULAR
	_escurecer.gui_input.connect(_ao_toque_fora)
	%Voltar.pressed.connect(_voltar_home)
	%FecharApp.pressed.connect(fechar)
	Game.tempo_mudou.connect(_atualizar_status)
	Game.evento.connect(_on_evento)
	_aviso.hide()
	_marca = TextureRect.new()
	_marca.name = "MarcaApp"
	_marca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_marca.stretch_mode = TextureRect.STRETCH_KEEP
	_marca.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_marca.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marca.visible = false
	_titulo.get_parent().add_child(_marca)
	_titulo.get_parent().move_child(_marca, _titulo.get_index())
	_montar_figura()
	_atualizar_status(Game.state)
	abrir_app("inicio")
	_aberto = true
	_animar_abertura()


func _exit_tree() -> void:
	_matar_tweens()


func aberto() -> bool:
	return _aberto and not _guardando


func pagina_home() -> int:
	return _pagina_home


func definir_pagina_home(p: int) -> void:
	_pagina_home = clampi(p, 0, 1)


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed("ui_cancel"):
		if _popup and _popup.aberto():
			return
		if _app and _app.voltar():
			pass
		elif _app_id != "inicio":
			abrir_app("inicio")
		else:
			fechar()
		get_viewport().set_input_as_handled()
	elif _app_id == "inicio" and _app:
		if event.is_action_pressed("ui_left") and _pagina_home > 0:
			_app.call("mostrar_pagina", _pagina_home - 1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right") and _pagina_home < 1:
			_app.call("mostrar_pagina", _pagina_home + 1)
			get_viewport().set_input_as_handled()


func abrir_app(id: String) -> void:
	if _guardando:
		return
	if not APPS.has(id):
		avisar("Indisponível.")
		return
	if _app:
		var pai := _app.get_parent()
		if pai:
			pai.remove_child(_app)
		_app.queue_free()
		_app = null
	_app_id = id
	_app = APPS[id].new()
	_app.celular = self
	if id == "inicio":
		_mostrar_home()
		_tela_home.add_child(_app)
	else:
		_mostrar_paisagem()
		_conteudo.add_child(_app)
	atualizar_cabecalho()
	var foco := _app.primeiro_foco()
	if foco:
		foco.grab_focus()


func atualizar_cabecalho() -> void:
	if _app == null:
		return
	if _app_id == "inicio":
		if _app.has_method("atualizar_status"):
			_app.call("atualizar_status", Game.state)
		return
	_titulo.text = _app.titulo()
	_subtitulo.text = _app.subtitulo()
	var marca: Texture2D = _app.marca()
	_marca.texture = marca
	_marca.visible = marca != null
	_titulo.visible = marca == null


func abrir_proposta(id: String) -> void:
	abrir_app("mensagens")
	_app.call("abrir_proposta", id)


func fechar() -> void:
	if _guardando:
		return
	_guardando = true
	_aberto = false
	name = "CelularGuardando"
	set_process_unhandled_input(false)
	_matar_tweens()
	if _sem_movimento():
		_encerrar()
		return
	_tween_ui = create_tween().set_parallel()
	_tween_ui.tween_property(_palco, "position:y", _palco.position.y + DESLOCAMENTO, DURACAO_GUARDAR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_ui.tween_property(_escurecer, "modulate:a", 0.0, DURACAO_GUARDAR)
	_tween_ui.chain().tween_callback(_encerrar)


func _encerrar() -> void:
	fechado.emit()
	queue_free()


func _animar_abertura() -> void:
	if _sem_movimento():
		return
	var destino := _palco.position.y
	_palco.position.y = destino + DESLOCAMENTO
	_escurecer.modulate.a = 0.0
	_tween_ui = create_tween().set_parallel()
	_tween_ui.tween_property(_palco, "position:y", destino, DURACAO_ABRIR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_ui.tween_property(_escurecer, "modulate:a", 1.0, DURACAO_ABRIR)


func _sem_movimento() -> bool:
	return Settings.reduzir_movimento or DisplayServer.get_name() == "headless"


func mostrar_popup(tipo: String, titulo: String, mensagem: String) -> void:
	if _popup == null:
		_popup = PopupNotificacao.new()
		_popup.name = "Popup"
		_overlay.add_child(_popup)
	_popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_popup.set_deferred("size", get_viewport().get_visible_rect().size)
	_popup.z_index = 80
	var retorno := get_viewport().gui_get_focus_owner()
	_popup.mostrar(PopupNotificacao.tipo_de(tipo), titulo, mensagem, retorno)
	if _popup.fechado.is_connected(_devolver_foco):
		_popup.fechado.disconnect(_devolver_foco)
	_popup.fechado.connect(_devolver_foco.bind(retorno), CONNECT_ONE_SHOT)


func _devolver_foco(retorno: Control) -> void:
	if is_instance_valid(retorno) and retorno.is_inside_tree() and retorno.is_visible_in_tree():
		retorno.grab_focus()


func popup() -> PopupNotificacao:
	return _popup


func dormir() -> void:
	if not Trabalho.pode_dormir(Game.state):
		avisar("Volte para casa antes de dormir. Abra o expediente.")
		return
	Game.dormir()
	Game.rodando = not Consequencias.encerrado(Game.state)
	fechar()


func avisar(texto: String) -> void:
	_aviso.text = texto
	_aviso.show()
	if _app_id == "inicio" and _app and _app.has_method("_indisponivel"):
		pass
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(TEMPO_AVISO)
	_tween_aviso.tween_callback(_aviso.hide)


func _atualizar_status(s: GameState) -> void:
	_hora.text = GameClock.formatar_hora(s.minuto)
	_dia.text = "%s · %s" % [GameClock.nome_dia(s.dia), GameClock.formatar_data_curta(s.dia)]
	_bateria.text = "%d%%" % s.energia
	if _app:
		if _app_id == "inicio" and _app.has_method("atualizar_status"):
			_app.call("atualizar_status", s)
		elif _app_id != "inicio":
			_subtitulo.text = _app.subtitulo()


func _on_evento(nome: String) -> void:
	if nome == "fim_de_jogo":
		fechar()
		return
	if nome == "mensagem_nova":
		avisar("Nova mensagem do RH. Veja em Mensagens.")
		if _app_id == "mensagens":
			_app.call("atualizar_mensagens")
		elif _app_id == "inicio":
			abrir_app(_app_id)


func _montar_figura() -> void:
	# Na casa o personagem real permanece no mundo. A cópia só entra quando a cena
	# não tem Moradores, para não duplicar a figura.
	var palco_cena := get_parent()
	if palco_cena != null and palco_cena.get_node_or_null("Moradores") != null:
		return
	_figura = FiguraPersonagem.new()
	_figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_figura_host.add_child(_figura)
	if Game.state != null:
		_figura.definir(Aparencia.normalizar(Game.state.personagem))
		_figura.definir_base(Expressoes.do_jogador(Game.state))
	_figura.position = (PE_FIGURA - _figura.ancora_pes()).round()


func _mostrar_home() -> void:
	_paisagem.visible = false
	_vertical.visible = true
	_aviso.hide()
	if _sem_movimento():
		_vertical.modulate.a = 1.0
		return
	_vertical.modulate.a = 0.0
	_matar_tween_ui()
	_tween_ui = create_tween()
	_tween_ui.tween_property(_vertical, "modulate:a", 1.0, DURACAO_TROCA)


func _mostrar_paisagem() -> void:
	_vertical.visible = false
	_paisagem.visible = true
	if _sem_movimento():
		_paisagem.modulate.a = 1.0
		return
	_paisagem.modulate.a = 0.0
	_matar_tween_ui()
	_tween_ui = create_tween()
	_tween_ui.tween_property(_paisagem, "modulate:a", 1.0, DURACAO_TROCA)


func _voltar_home() -> void:
	if _app and _app.voltar():
		return
	abrir_app("inicio")


func _ao_toque_fora(event: InputEvent) -> void:
	if _guardando:
		return
	if _popup and _popup.aberto():
		return
	var pressionado := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		pressionado = mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		pressionado = (event as InputEventScreenTouch).pressed
	if pressionado:
		fechar()
		_escurecer.accept_event()


func _matar_tweens() -> void:
	_matar_tween_ui()
	if _tween_aviso:
		_tween_aviso.kill()
		_tween_aviso = null


func _matar_tween_ui() -> void:
	if _tween_ui:
		_tween_ui.kill()
		_tween_ui = null
