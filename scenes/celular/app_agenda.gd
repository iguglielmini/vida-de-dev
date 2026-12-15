extends AppCelular
var _texto: Label
var _entrar: Button

func titulo() -> String:
	return "AGENDA"

func subtitulo() -> String:
	return "A call que podia ser mensagem."

func montar() -> void:
	clip_contents = true
	Trabalho.preparar(Game.state)
	var scroll := ScrollContainer.new()
	scroll.size = Vector2(LARGURA, 158)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.add_theme_font_size_override("font_size", 20)
	scroll.add_child(_texto)
	_entrar = Button.new()
	_entrar.position = Vector2(0, 168)
	_entrar.size = Vector2(LARGURA, 36)
	_entrar.text = "Entrar na daily ▶"
	_entrar.pressed.connect(func():
		if Game.acao_trabalho("entrar_daily"):
			Transicao.ir_para("res://scenes/trabalho/trabalho.tscn"))
	add_child(_entrar)
	Game.tempo_mudou.connect(_atualizar)
	_atualizar(Game.state)
	if not Settings.reduzir_movimento:
		modulate.a = 0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)

func _atualizar(s: GameState) -> void:
	_texto.text = AgendaTrabalho.descricao(s)
	if Trabalho.dia_util(s):
		_texto.text += "\n15 min de reunião. Adiar chama novamente após 5 min do jogo.\nAtividades do dia: minigames no Expediente, entre as reuniões."
	_entrar.disabled = not AgendaTrabalho.pode_entrar(s)
