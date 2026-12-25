class_name Celular
extends Control
## Celular V4 (candidato a aceite em janela real). O smartphone fica sempre em retrato,
## fixo à direita (624,18,190,354), com a home sempre interativa. Ao tocar num app,
## um único painel abre à esquerda (20,18,584,354) e troca de conteúdo quando outro app
## é escolhido. Nada gira para paisagem. Tudo vive num CanvasLayer acima do mundo e do HUD.
## Esc: modal → navegação interna do app → painel → celular, uma etapa por tecla.
## A carcaça paisagem V3 ficou só para rollback em referencia/celular/v3_rollback/.

signal fechado
## Estudos: a casa abre o DevLab depois que o celular terminar de guardar.
signal estudos_pedido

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
	"evolucao": preload("res://scenes/celular/app_evolucao.gd"),
}
const RECT_PAINEL := Rect2(20, 18, 584, 354)
const RECT_TELEFONE := Rect2(624, 18, 190, 354)
const TEMPO_AVISO := 2.5
const DURACAO_ABRIR := 0.22
const DURACAO_GUARDAR := 0.18
const DURACAO_PAINEL := 0.18
const DESLIZE_PAINEL := 8.0
const DESLOCAMENTO := 28.0
const CAMADA_CELULAR := 10
const PE_FIGURA := Vector2(300, 368)

@onready var _camada: CanvasLayer = $Camada
@onready var _overlay: Control = $Camada/Overlay
@onready var _escurecer: ColorRect = $Camada/Overlay/Escurecer
@onready var _palco: Control = $Camada/Overlay/Palco
@onready var _figura_host: Control = %Figura
@onready var _painel: Control = %Painel
@onready var _telefone: Control = %Telefone
@onready var _tela_home: Control = %TelaHome
@onready var _cabecalho: Control = %Cabecalho
@onready var _titulo: Label = %Titulo
@onready var _subtitulo: Label = %Subtitulo
@onready var _conteudo: Control = %Conteudo
@onready var _conteudo_cheio: Control = %ConteudoCheio
@onready var _rodape: Control = %Rodape
@onready var _aviso: Label = %Aviso

var _home: AppCelular
var _app: AppCelular
var _app_id := "inicio"
var _pagina_home := 0
var _tween_aviso: Tween
var _tween_ui: Tween
var _tween_painel: Tween
var _marca: TextureRect
var _popup: PopupNotificacao
var _confirmacao: Control
var _figura: FiguraPersonagem
var _guardando := false
var _aberto := false


func _ready() -> void:
	_camada.layer = CAMADA_CELULAR
	# CanvasLayer interrompe a herança de tema: o overlay recebe o tema do jogo (VT323)
	# com os campos, listas e barras de rolagem do V4.
	_overlay.theme = _tema_v4()
	_escurecer.gui_input.connect(_ao_toque_fora)
	%Voltar.pressed.connect(_voltar_rodape)
	%FecharApp.pressed.connect(fechar_painel)
	# Rodapé dos apps antigos igual ao do Linkadão: mesmas larguras, fonte e estilo.
	TemaCelularV4.rodape(%Voltar)
	TemaCelularV4.rodape(%FecharApp)
	%Voltar.text = "Voltar"
	var glifo_voltar := "res://assets/art/ui/celular_v4/glifos/voltar.png"
	if ResourceLoader.exists(glifo_voltar):
		%Voltar.icon = load(glifo_voltar)
	# Depois das fontes e estilos finais: um Control nunca encolhe sozinho abaixo do
	# tamanho que já tinha, então a geometria só vale com o tamanho mínimo definitivo.
	_aplicar_geometria_painel()
	Game.tempo_mudou.connect(_atualizar_status)
	Game.evento.connect(_on_evento)
	_aviso.hide()
	_marca = TextureRect.new()
	_marca.name = "MarcaApp"
	_marca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_marca.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_marca.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_marca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marca.visible = false
	_cabecalho.add_child(_marca)
	_cabecalho.move_child(_marca, 0)
	_montar_figura()
	_home = APPS["inicio"].new()
	_home.celular = self
	_tela_home.add_child(_home)
	_painel.visible = false
	_atualizar_status(Game.state)
	var foco := _home.primeiro_foco()
	if foco:
		foco.grab_focus()
	_aberto = true
	_animar_abertura()


func _exit_tree() -> void:
	_matar_tweens()


## Cabeçalho, área do app legado, aviso e rodapé dentro dos limites reais do painel.png
## (TemaCelularV4). A cena guarda os mesmos valores para o editor.
func _aplicar_geometria_painel() -> void:
	for par in [[_cabecalho, TemaCelularV4.PAINEL_CABECALHO], [_conteudo, TemaCelularV4.PAINEL_LEGADO],
			[_aviso, TemaCelularV4.PAINEL_AVISO], [_rodape, TemaCelularV4.PAINEL_RODAPE]]:
		var no: Control = par[0]
		var r: Rect2 = par[1]
		no.position = r.position
		no.size = r.size
	_titulo.add_theme_font_size_override("font_size", 18)
	_subtitulo.add_theme_font_size_override("font_size", 15)
	_aviso.add_theme_font_size_override("font_size", 14)


func _tema_v4() -> Theme:
	var base: Theme = get_tree().root.theme
	var t: Theme = base.duplicate() if base else Theme.new()
	if t.default_font == null and UiTheme.FONTE_TEXTO:
		t.default_font = UiTheme.FONTE_TEXTO
	var campo := TemaCelularV4.caixa(TemaCelularV4.FUNDO, TemaCelularV4.LILAS, 1, 4)
	campo.content_margin_left = 8
	t.set_stylebox("normal", "LineEdit", campo)
	var campo_foco := TemaCelularV4.caixa(TemaCelularV4.FUNDO, TemaCelularV4.AZUL, 2, 4)
	campo_foco.content_margin_left = 8
	t.set_stylebox("focus", "LineEdit", campo_foco)
	t.set_color("font_color", "LineEdit", TemaCelularV4.CREME)
	t.set_color("font_placeholder_color", "LineEdit", Color("#C3BBD0"))
	t.set_color("caret_color", "LineEdit", TemaCelularV4.OURO)
	t.set_stylebox("scroll", "VScrollBar", TemaCelularV4.caixa(TemaCelularV4.FUNDO, Color("#57476F"), 1, 3))
	t.set_stylebox("grabber", "VScrollBar", TemaCelularV4.caixa(TemaCelularV4.LILAS, TemaCelularV4.LILAS, 1, 3))
	t.set_stylebox("grabber_highlight", "VScrollBar", TemaCelularV4.caixa(TemaCelularV4.OURO, TemaCelularV4.OURO, 1, 3))
	t.set_stylebox("grabber_pressed", "VScrollBar", TemaCelularV4.caixa(TemaCelularV4.OURO.darkened(0.15), TemaCelularV4.OURO, 1, 3))
	for estado in ["normal", "hover", "pressed", "focus"]:
		var sb := TemaCelularV4.caixa(TemaCelularV4.CARD if estado != "focus" else Color(0, 0, 0, 0), TemaCelularV4.AZUL if estado == "focus" else TemaCelularV4.LILAS, 2 if estado == "focus" else 1, 4)
		t.set_stylebox(estado, "OptionButton", sb)
	for cor in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(cor, "OptionButton", TemaCelularV4.CREME)
	t.set_stylebox("panel", "PopupMenu", TemaCelularV4.caixa(TemaCelularV4.CARD, TemaCelularV4.LILAS, 2, 4))
	t.set_color("font_color", "PopupMenu", TemaCelularV4.CREME)
	t.set_color("font_hover_color", "PopupMenu", TemaCelularV4.FUNDO)
	t.set_stylebox("hover", "PopupMenu", TemaCelularV4.caixa(TemaCelularV4.OURO, TemaCelularV4.OURO, 1, 2))
	return t


func aberto() -> bool:
	return _aberto and not _guardando


func pagina_home() -> int:
	return _pagina_home


func definir_pagina_home(p: int) -> void:
	_pagina_home = clampi(p, 0, 1)


## App mostrado no painel ("inicio" quando só o telefone está aberto).
func app_atual() -> String:
	return _app_id


func painel_aberto() -> bool:
	return _app != null and _painel.visible


func home() -> AppCelular:
	return _home


func app() -> AppCelular:
	return _app


## Retângulos no palco 844×390, para verificação de geometria.
func rect_telefone() -> Rect2:
	return Rect2(_telefone.position, _telefone.size)


func rect_painel() -> Rect2:
	return Rect2(_painel.position, _painel.size)


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed("ui_cancel"):
		voltar_uma_etapa()
		get_viewport().set_input_as_handled()
	elif not painel_aberto() and _home:
		if event.is_action_pressed("ui_left") and _pagina_home > 0:
			_home.call("mostrar_pagina", _pagina_home - 1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_right") and _pagina_home < 1:
			_home.call("mostrar_pagina", _pagina_home + 1)
			get_viewport().set_input_as_handled()


## Uma etapa por vez: modal → navegação interna → painel → celular.
func voltar_uma_etapa() -> String:
	if confirmacao_aberta():
		cancelar_confirmacao()
		return "modal"
	if _popup and _popup.aberto():
		_popup.fechar()
		return "modal"
	if _app and _app.voltar():
		return "interno"
	if painel_aberto():
		fechar_painel()
		return "painel"
	fechar()
	return "celular"


func abrir_app(id: String) -> void:
	if _guardando:
		return
	if id == "inicio":
		fechar_painel()
		return
	if not APPS.has(id):
		avisar("Indisponível.")
		return
	# Reabrir o mesmo app pelo código (o app se atualiza) não repete a animação do painel.
	var mesmo := id == _app_id and _app != null and _painel.visible
	_descartar_app()
	_app_id = id
	_app = APPS[id].new()
	_app.celular = self
	var cheio := _app.has_method("painel_cheio") and bool(_app.call("painel_cheio"))
	_cabecalho.visible = not cheio
	_rodape.visible = not cheio
	_conteudo.visible = not cheio
	_conteudo_cheio.visible = cheio
	_aviso.hide()
	(_conteudo_cheio if cheio else _conteudo).add_child(_app)
	if cheio:
		_app.position = Vector2.ZERO
		_app.size = RECT_PAINEL.size
	atualizar_cabecalho()
	if mesmo:
		_painel.visible = true
	else:
		_mostrar_painel()
	if _home and _home.has_method("marcar_selecionado"):
		_home.call("marcar_selecionado", id)
	var foco := _app.primeiro_foco()
	if foco:
		foco.grab_focus()


## Toque no ícone da home. O app já aberto não é remontado: mantém filtro, seleção e rolagem.
func selecionar_app(id: String) -> void:
	if id == _app_id and _app != null and painel_aberto():
		var foco_atual := _app.primeiro_foco()
		if foco_atual:
			foco_atual.grab_focus()
		return
	abrir_app(id)


## Fecha só o painel. O telefone continua aberto na mesma página.
func fechar_painel() -> void:
	if confirmacao_aberta():
		cancelar_confirmacao()
	var tinha := _app != null
	_descartar_app()
	_app_id = "inicio"
	_painel.visible = false
	_aviso.hide()
	if _home and _home.has_method("marcar_selecionado"):
		_home.call("marcar_selecionado", "")
	_atualizar_figura()
	if tinha and _home:
		var foco := _home.primeiro_foco()
		if foco:
			foco.grab_focus()


func _descartar_app() -> void:
	if _tween_painel:
		_tween_painel.kill()
		_tween_painel = null
	if _app:
		var pai := _app.get_parent()
		if pai:
			pai.remove_child(_app)
		_app.queue_free()
		_app = null


func atualizar_cabecalho() -> void:
	if _home and _home.has_method("atualizar_status"):
		_home.call("atualizar_status", Game.state)
	if _app == null:
		return
	if _app.has_method("atualizar_cabecalho_proprio"):
		_app.call("atualizar_cabecalho_proprio")
	_titulo.text = _app.titulo()
	_subtitulo.text = _app.subtitulo()
	var marca: Texture2D = _app.marca()
	_marca.texture = marca
	_marca.visible = marca != null
	_titulo.visible = marca == null


func abrir_proposta(id: String) -> void:
	abrir_app("mensagens")
	_app.call("abrir_proposta", id)


func pedir_estudos() -> void:
	if _guardando:
		return
	estudos_pedido.emit()
	fechar()


func fechar() -> void:
	if _guardando:
		return
	_guardando = true
	_aberto = false
	name = "CelularGuardando"
	set_process_unhandled_input(false)
	_matar_tweens()
	if confirmacao_aberta():
		cancelar_confirmacao()
	if _sem_movimento():
		_encerrar()
		return
	_tween_ui = create_tween().set_parallel()
	_tween_ui.tween_property(_palco, "position:y", _palco.position.y + DESLOCAMENTO, DURACAO_GUARDAR).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_ui.tween_property(_palco, "modulate:a", 0.0, DURACAO_GUARDAR)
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


## Painel entra com fade e 8 px de deslize. O telefone não se move.
func _mostrar_painel() -> void:
	_painel.visible = true
	_atualizar_figura()
	_painel.position = RECT_PAINEL.position
	if _sem_movimento():
		_painel.modulate.a = 1.0
		return
	if _tween_painel:
		_tween_painel.kill()
	_painel.modulate.a = 0.0
	_painel.position.x = RECT_PAINEL.position.x - DESLIZE_PAINEL
	_tween_painel = create_tween().set_parallel()
	_tween_painel.tween_property(_painel, "modulate:a", 1.0, DURACAO_PAINEL)
	_tween_painel.tween_property(_painel, "position:x", RECT_PAINEL.position.x, DURACAO_PAINEL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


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


func popup() -> PopupNotificacao:
	return _popup


## Confirmação modal acima do painel e do telefone. Cancelar não muda nada.
## `ao_confirmar` só roda quando o jogador confirma.
func confirmar(titulo: String, mensagem: String, ao_confirmar: Callable, texto_ok := "Confirmar") -> void:
	cancelar_confirmacao()
	var retorno := get_viewport().gui_get_focus_owner()
	var modal := Control.new()
	modal.name = "Confirmacao"
	modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.z_index = 90
	_overlay.add_child(modal)
	var fundo := ColorRect.new()
	fundo.color = Color(TemaCelularV4.FUNDO, 0.62)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.add_child(fundo)
	var caixa := PanelContainer.new()
	caixa.add_theme_stylebox_override("panel", TemaCelularV4.caixa(TemaCelularV4.CARD, TemaCelularV4.OURO, 2, 4))
	caixa.custom_minimum_size = Vector2(380, 0)
	caixa.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	modal.add_child(caixa)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	caixa.add_child(col)
	var t := Label.new()
	t.text = titulo
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", TemaCelularV4.OURO)
	col.add_child(t)
	var m := Label.new()
	m.text = mensagem
	m.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	m.custom_minimum_size = Vector2(360, 0)
	m.add_theme_font_size_override("font_size", 16)
	m.add_theme_color_override("font_color", TemaCelularV4.CREME)
	col.add_child(m)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	linha.alignment = BoxContainer.ALIGNMENT_END
	col.add_child(linha)
	var cancelar := Button.new()
	cancelar.name = "Cancelar"
	cancelar.text = "Cancelar"
	cancelar.custom_minimum_size = Vector2(120, 30)
	TemaCelularV4.aplicar(cancelar)
	cancelar.add_theme_font_size_override("font_size", 16)
	linha.add_child(cancelar)
	var ok := Button.new()
	ok.name = "Confirmar"
	ok.text = texto_ok
	ok.custom_minimum_size = Vector2(150, 30)
	TemaCelularV4.aplicar(ok, false, true)
	ok.add_theme_font_size_override("font_size", 16)
	linha.add_child(ok)
	cancelar.focus_neighbor_right = cancelar.get_path_to(ok)
	ok.focus_neighbor_left = ok.get_path_to(cancelar)
	cancelar.pressed.connect(cancelar_confirmacao)
	ok.pressed.connect(func() -> void:
		_fechar_confirmacao()
		ao_confirmar.call())
	modal.set_meta("retorno", retorno)
	_confirmacao = modal
	caixa.reset_size()
	caixa.position = ((get_viewport().get_visible_rect().size - caixa.get_combined_minimum_size()) / 2.0).round()
	cancelar.grab_focus()


func confirmacao_aberta() -> bool:
	return _confirmacao != null and is_instance_valid(_confirmacao)


func confirmacao() -> Control:
	return _confirmacao if confirmacao_aberta() else null


func cancelar_confirmacao() -> void:
	_fechar_confirmacao()


func _fechar_confirmacao() -> void:
	if not confirmacao_aberta():
		_confirmacao = null
		return
	var retorno: Variant = _confirmacao.get_meta("retorno", null)
	_overlay.remove_child(_confirmacao)
	_confirmacao.queue_free()
	_confirmacao = null
	if retorno is Control:
		_devolver_foco(retorno)


func _devolver_foco(retorno: Control) -> void:
	if is_instance_valid(retorno) and retorno.is_inside_tree() and retorno.is_visible_in_tree():
		retorno.grab_focus()


## Ação preservada da API antiga. A home V4 não tem botão Dormir: a moradia mantém o dela.
func dormir() -> void:
	if not Trabalho.pode_dormir(Game.state):
		avisar("Volte para casa antes de dormir. Abra o expediente.")
		return
	Game.dormir()
	Game.rodando = not Consequencias.encerrado(Game.state)
	fechar()


func avisar(texto: String) -> void:
	if painel_aberto():
		_aviso.text = texto
		_aviso.show()
	elif _home and _home.has_method("avisar_home"):
		_home.call("avisar_home", texto)
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(TEMPO_AVISO)
	_tween_aviso.tween_callback(_aviso.hide)


func _atualizar_status(s: GameState) -> void:
	if _home and _home.has_method("atualizar_status"):
		_home.call("atualizar_status", s)
	if _app:
		_subtitulo.text = _app.subtitulo()
		if _app.has_method("atualizar_cabecalho_proprio"):
			_app.call("atualizar_cabecalho_proprio")


func _on_evento(nome: String) -> void:
	if nome == "fim_de_jogo":
		fechar()
		return
	if nome == "mensagem_nova":
		avisar("Nova mensagem do RH. Veja em Mensagens.")
		if _app_id == "mensagens" and _app:
			_app.call("atualizar_mensagens")
	if nome in ["mensagem_nova", "vagas_novas"] and _home and _home.has_method("atualizar_badges"):
		_home.call("atualizar_badges")
	# Atualização do jogo não fecha o painel nem perde filtro ou rolagem.
	if _app and _app.has_method("atualizar_por_evento"):
		_app.call("atualizar_por_evento", nome)


func _montar_figura() -> void:
	# Na casa o personagem real permanece no mundo, escurecido. A cópia só entra quando
	# a cena não tem Moradores, para não duplicar a figura.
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
	_atualizar_figura()


## A cópia do personagem só aparece com o painel fechado, para nunca ficar atrás dele.
func _atualizar_figura() -> void:
	if _figura:
		_figura.visible = not _painel.visible


func _voltar_rodape() -> void:
	if _app and _app.voltar():
		return
	fechar_painel()


func _ao_toque_fora(event: InputEvent) -> void:
	if _guardando or confirmacao_aberta():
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
		# Toque no fundo escurecido: uma etapa (fecha o painel; sem painel, fecha o celular).
		if painel_aberto():
			fechar_painel()
		else:
			fechar()
		_escurecer.accept_event()


func _matar_tweens() -> void:
	if _tween_ui:
		_tween_ui.kill()
		_tween_ui = null
	if _tween_painel:
		_tween_painel.kill()
		_tween_painel = null
	if _tween_aviso:
		_tween_aviso.kill()
		_tween_aviso = null
