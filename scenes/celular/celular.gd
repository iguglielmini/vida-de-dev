class_name Celular
extends Control
## O celular é o menu central. Abre por cima da cena (que escurece atrás) e o relógio
## do jogo continua andando. As mãos e as mangas usam a pele e a roupa do personagem.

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
## [id do app ou "", nome] na ordem dos ícones do dock do aparelho.
const DOCK := [["vagas", "Vagas"], ["empregos", "Empregos"], ["banco", "Banco"], ["mensagens", "Mensagens"], ["agenda", "Agenda"], ["saude", "Saúde"]]
const TEMPO_AVISO := 2.5
## Abrir e guardar o celular: o aparelho sobe da parte de baixo da tela e o fundo escurece.
const DURACAO_ABRIR := 0.22
const DURACAO_GUARDAR := 0.18
const DESLOCAMENTO := 390.0

@onready var _mangas: TextureRect = %Mangas
@onready var _maos: TextureRect = %Maos
@onready var _dedos: TextureRect = %Dedos
@onready var _hora: Label = %Hora
@onready var _dia: Label = %Dia
@onready var _bateria: Label = %Bateria
@onready var _titulo: Label = %Titulo
@onready var _subtitulo: Label = %Subtitulo
@onready var _conteudo: Control = %Conteudo
@onready var _aviso: Label = %Aviso
@onready var _dock: Control = %Dock

var _app: AppCelular
var _app_id := ""
var _tween_aviso: Tween
var _marca: TextureRect
var _popup: PopupNotificacao
var _guardando := false


func _ready() -> void:
	var p: Dictionary = Game.state.personagem
	_mangas.modulate = Color(p["cor_roupa"])
	_maos.modulate = Color(p["pele"])
	_dedos.modulate = Color(p["pele"])
	%Inicio.pressed.connect(abrir_app.bind("inicio"))
	%Sair.pressed.connect(fechar)
	_montar_dock()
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
	_atualizar_status(Game.state)
	abrir_app("inicio")
	_animar_abertura()


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return # com o jogo pausado, quem responde é a tela de pausa
	if event.is_action_pressed("ui_cancel"):
		if _popup and _popup.aberto():
			return # o popup fecha sozinho
		if _app and _app.voltar():
			pass # o app voltou uma tela por dentro (detalhe, filtros)
		elif _app_id != "inicio":
			abrir_app("inicio")
		else:
			fechar()
		get_viewport().set_input_as_handled()


func abrir_app(id: String) -> void:
	if _app:
		_conteudo.remove_child(_app)
		_app.queue_free()
	_app_id = id
	_app = APPS[id].new()
	_app.celular = self
	_conteudo.add_child(_app)
	atualizar_cabecalho()
	var foco := _app.primeiro_foco()
	if foco:
		foco.grab_focus()


func atualizar_cabecalho() -> void:
	if _app:
		_titulo.text = _app.titulo()
		_subtitulo.text = _app.subtitulo()
		# App com marca própria (Linkadão) mostra o logotipo no lugar do título em texto.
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
	# Sai da cena com outro nome: quem abre o celular de novo já pode criar um novo.
	name = "CelularGuardando"
	set_process_unhandled_input(false)
	if _sem_movimento():
		_encerrar()
		return
	var palco: Control = $Palco
	var t := create_tween().set_parallel()
	t.tween_property(palco, "position:y", palco.position.y + DESLOCAMENTO, DURACAO_GUARDAR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property($Escurecer, "modulate:a", 0.0, DURACAO_GUARDAR)
	t.chain().tween_callback(_encerrar)


func _encerrar() -> void:
	fechado.emit()
	queue_free()


func _animar_abertura() -> void:
	if _sem_movimento():
		return
	var palco: Control = $Palco
	var destino := palco.position.y
	palco.position.y = destino + DESLOCAMENTO
	$Escurecer.modulate.a = 0.0
	var t := create_tween().set_parallel()
	t.tween_property(palco, "position:y", destino, DURACAO_ABRIR).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property($Escurecer, "modulate:a", 1.0, DURACAO_ABRIR)


func _sem_movimento() -> bool:
	return Settings.reduzir_movimento or DisplayServer.get_name() == "headless"


## Popup central do celular (erros e confirmações dos apps). Fica acima de tudo no aparelho.
func mostrar_popup(tipo: String, titulo: String, mensagem: String) -> void:
	if _popup == null:
		_popup = PopupNotificacao.new()
		_popup.name = "Popup"
		add_child(_popup)
	var retorno := get_viewport().gui_get_focus_owner()
	_popup.mostrar(PopupNotificacao.tipo_de(tipo), titulo, mensagem, retorno)
	# Ao fechar, o foco volta para onde estava (o botão da vaga, por exemplo).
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
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(TEMPO_AVISO)
	_tween_aviso.tween_callback(_aviso.hide)


func _atualizar_status(s: GameState) -> void:
	_hora.text = GameClock.formatar_hora(s.minuto)
	_dia.text = "%s · %s" % [GameClock.nome_dia(s.dia), GameClock.formatar_data_curta(s.dia)]
	_bateria.text = "Bateria %d%%" % s.energia # a bateria do celular é a sua energia
	if _app:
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
			abrir_app(_app_id) # redesenha com a mensagem nova


## Botões invisíveis em cima dos ícones desenhados no aparelho, com o nome embaixo.
func _montar_dock() -> void:
	for i in DOCK.size():
		var id: String = DOCK[i][0]
		var b := Button.new()
		b.flat = true
		b.position = Vector2(200 + i * 80, 300)
		b.size = Vector2(44, 36)
		b.tooltip_text = DOCK[i][1]
		if id == "":
			b.pressed.connect(avisar.bind("%s: em breve." % DOCK[i][1]))
		else:
			b.pressed.connect(abrir_app.bind(id))
		_dock.add_child(b)
		var nome := Label.new()
		nome.text = DOCK[i][1]
		nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nome.position = Vector2(192 + i * 80, 334)
		nome.size = Vector2(60, 14)
		nome.add_theme_font_size_override("font_size", 13)
		nome.add_theme_color_override("font_color", Paleta.AMARELO if id != "" else Paleta.CINZA_CLARO)
		nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dock.add_child(nome)
