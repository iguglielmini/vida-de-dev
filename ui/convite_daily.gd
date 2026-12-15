extends CanvasLayer
## Aviso global: acompanha casa, celular e expediente; adiar usa o relógio da partida.
var _fundo: Control
var _texto: Label
var _entrar: Button
var _adiar: Button
var _chave := ""

func _ready() -> void:
	layer = 40
	_fundo = Control.new()
	_fundo.theme = UiTheme.tema
	_fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)
	var sombra := ColorRect.new()
	sombra.color = Color(Paleta.TINTA, 0.75)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(sombra)
	var caixa := PanelContainer.new()
	caixa.theme_type_variation = "Janela"
	caixa.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	caixa.offset_left = -260
	caixa.offset_top = -120
	caixa.offset_right = 260
	caixa.offset_bottom = 120
	_fundo.add_child(caixa)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 12)
	caixa.add_child(lista)
	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 22)
	_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.add_child(_texto)
	_entrar = Button.new()
	_entrar.text = "Entrar na daily ▶"
	_entrar.pressed.connect(_participar)
	lista.add_child(_entrar)
	_adiar = Button.new()
	_adiar.text = "Adiar · 5 minutos do jogo"
	_adiar.pressed.connect(func(): Game.acao_trabalho("adiar_daily"))
	lista.add_child(_adiar)
	_fundo.hide()
	Game.tempo_mudou.connect(_atualizar)
	Game.evento.connect(func(_nome: String): _atualizar(Game.state))

func _atualizar(s: GameState) -> void:
	if s == null:
		_fundo.hide()
		return
	var j: Dictionary = s.trabalho.get("jornada", {})
	var a: Dictionary = j.get("agenda_daily", {})
	var mostrar: bool = a.get("alerta", false) and a.get("status", "") == "convocada" and Trabalho.dia_util(s) and not j.get("fechada", false)
	_fundo.visible = mostrar
	if not mostrar:
		return
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	_texto.text = "%s está chamando\n%s\nDaily às %s · entre até %s." % [chefe["nome"],
		"A reunião começou. Falta você na chamada." if int(a.get("chamadas", 1)) == 1 else "Já passaram cinco minutos. Estamos esperando você, dev.",
		GameClock.formatar_hora(int(a["hora"])), GameClock.formatar_hora(int(a["limite"]))]
	_entrar.disabled = not AgendaTrabalho.pode_entrar(s)
	if _entrar.disabled:
		_texto.text += "\nChegue ao escritório para participar."
	var chave := str([s.dia, a.get("chamadas", 0)])
	if chave != _chave:
		_chave = chave
		(_adiar if _entrar.disabled else _entrar).grab_focus()
		if not Settings.reduzir_movimento:
			_fundo.modulate.a = 0
			create_tween().tween_property(_fundo, "modulate:a", 1.0, 0.15)

func _participar() -> void:
	if Game.acao_trabalho("entrar_daily"):
		var atual := get_tree().current_scene
		if atual == null or atual.scene_file_path != "res://scenes/trabalho/trabalho.tscn":
			Transicao.ir_para("res://scenes/trabalho/trabalho.tscn")

func _process(_delta: float) -> void:
	if not Game.rodando or get_tree().paused:
		_fundo.hide()
