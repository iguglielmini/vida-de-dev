extends CanvasLayer
## Aviso global: acompanha casa, celular e expediente; adiar usa o relógio da partida.
## Dois modos: convite da daily e (Expediente V2) decisão de entrada no expediente.
## Na decisão de entrada o relógio está congelado pela pausa automática "expediente".
var _fundo: Control
var _texto: Label
var _entrar: Button
var _adiar: Button
var _recusar: Button
var _chave := ""
var _modo := "" # "daily" ou "entrada"
const CENA_TRABALHO := "res://scenes/trabalho/trabalho.tscn"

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
	caixa.offset_top = -150
	caixa.offset_right = 260
	caixa.offset_bottom = 150
	_fundo.add_child(caixa)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 12)
	caixa.add_child(lista)
	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_size_override("font_size", 19)
	_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.add_child(_texto)
	_entrar = Button.new()
	_entrar.text = "Entrar na daily ▶"
	_entrar.pressed.connect(_participar)
	lista.add_child(_entrar)
	_adiar = Button.new()
	_adiar.text = "Adiar · 5 minutos do jogo"
	_adiar.pressed.connect(_ao_adiar)
	lista.add_child(_adiar)
	_recusar = Button.new()
	_recusar.name = "NaoParticipar"
	_recusar.text = "Não participar (avisar o time)"
	_recusar.pressed.connect(func(): Game.acao_trabalho("recusar_daily"))
	lista.add_child(_recusar)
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
	if not mostrar:
		# Decisão de entrada: fora da tela do expediente (lá a própria tela decide).
		var atual := get_tree().current_scene if is_inside_tree() else null
		var no_expediente := atual != null and atual.scene_file_path == CENA_TRABALHO
		if Trabalho.decisao_entrada_pendente(s) and not no_expediente:
			_mostrar_entrada(s)
			return
		_modo = ""
		_fundo.visible = false
		return
	_modo = "daily"
	_fundo.visible = true
	_entrar.text = "Entrar na daily ▶"
	_adiar.text = "Adiar · 5 minutos do jogo"
	_adiar.visible = AgendaTrabalho.pode_adiar(s)
	_adiar.disabled = not _adiar.visible
	_recusar.visible = true
	var chefe := Catalogo.chefe(str(s.emprego.get("chefe", "")))
	# Expediente V2, lote 3: empresa, horário e participantes; o relógio está parado.
	_texto.text = "%s · Daily às %s (até %s)\nNa chamada: %s (%s), %s e você.\n%s\nRelógio parado até você responder." % [
		str(s.emprego.get("empresa", "Empresa")), GameClock.formatar_hora(int(a["hora"])), GameClock.formatar_hora(int(a["limite"])),
		chefe["nome"], chefe["cargo"], Trabalho.colega(s)["nome"],
		"A reunião começou. Falta você." if int(a.get("chamadas", 1)) == 1 else "Já passaram cinco minutos. Estamos esperando você, dev. Adiar de novo não vale."]
	_entrar.disabled = not AgendaTrabalho.pode_entrar(s)
	if _entrar.disabled:
		_texto.text += "\nChegue ao escritório para participar."
	var chave := str([s.dia, a.get("chamadas", 0)])
	if chave != _chave:
		_chave = chave
		(_adiar if _entrar.disabled and _adiar.visible else _entrar).grab_focus()
		if not Settings.reduzir_movimento:
			_fundo.modulate.a = 0
			create_tween().tween_property(_fundo, "modulate:a", 1.0, 0.15)

## Hora do expediente: entrar (remoto), ir ao trabalho (presencial) ou "Agora não".
func _mostrar_entrada(s: GameState) -> void:
	var inicio := int(Trabalho.horario(s)["inicio"])
	var remoto := Trabalho.remoto(s)
	var empresa := str(s.emprego.get("empresa", "Empresa"))
	_modo = "entrada"
	_fundo.visible = true
	_recusar.visible = false
	_adiar.visible = true
	_adiar.disabled = false
	if remoto:
		_texto.text = "%s · expediente às %s\nHome office. Entrar até %s conta como pontual.\nO relógio está parado até você decidir." % [empresa, GameClock.formatar_hora(inicio), GameClock.formatar_hora(inicio)]
		_entrar.text = "Iniciar expediente ▶"
		_entrar.disabled = not Trabalho.pode_iniciar(s)
	else:
		_texto.text = "%s · expediente às %s\nPresencial. Escolha o transporte; o trajeto conta no relógio.\nO relógio está parado até você decidir." % [empresa, GameClock.formatar_hora(inicio)]
		_entrar.text = "Ir para o trabalho ▶"
		_entrar.disabled = false
	_adiar.text = "Agora não (o relógio volta a correr)"
	var chave := str(["entrada", s.dia])
	if chave != _chave:
		_chave = chave
		_entrar.grab_focus()
		if not Settings.reduzir_movimento:
			_fundo.modulate.a = 0
			create_tween().tween_property(_fundo, "modulate:a", 1.0, 0.15)


func _ao_adiar() -> void:
	Game.acao_trabalho("adiar_entrada" if _modo == "entrada" else "adiar_daily")


func _participar() -> void:
	if _modo == "entrada":
		# Remoto: a entrada é registrada agora, com o relógio parado; a troca de cena não conta.
		if Trabalho.remoto(Game.state) and not Game.acao_trabalho("iniciar"):
			return
		var cena := get_tree().current_scene
		if cena == null or cena.scene_file_path != CENA_TRABALHO:
			Transicao.ir_para(CENA_TRABALHO)
		return
	if Game.acao_trabalho("entrar_daily"):
		var atual := get_tree().current_scene
		if atual == null or atual.scene_file_path != "res://scenes/trabalho/trabalho.tscn":
			Transicao.ir_para("res://scenes/trabalho/trabalho.tscn")

func _process(_delta: float) -> void:
	# Pausa automática congela o relógio e mantém a decisão. Pausa manual esconde o convite.
	if get_tree().paused or Game.pausa_manual():
		_fundo.hide()
