extends AppCelular
## Contrato, chefe e propostas pendentes, inclusive quando a mensagem foi apagada.

var _conteudo: VBoxContainer
var _primeiro: Button
var _chefe: FiguraPersonagem
var _tempo := 0.0


func titulo() -> String:
	return "EMPREGOS"


func subtitulo() -> String:
	var e := Game.state.emprego
	if e.is_empty():
		return "Open to boleto"
	return "Início em %s" % GameClock.formatar_data(int(e.get("inicio_dia", 1))) if Game.state.dia < int(e.get("inicio_dia", 1)) else "Contrato ativo"


func montar() -> void:
	clip_contents = true
	var rolagem := ScrollContainer.new()
	rolagem.size = Vector2(LARGURA, ALTURA)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(rolagem)
	_conteudo = VBoxContainer.new()
	_conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_conteudo.add_theme_constant_override("separation", 6)
	rolagem.add_child(_conteudo)
	var e := Game.state.emprego
	if e.is_empty():
		_texto(_conteudo, "Seu crachá ainda está no forno.", Paleta.AMARELO, 22)
		_texto(_conteudo, "Procure vagas no Linkadão e aceite uma proposta para entrar no time.")
	else:
		var trabalhar := Button.new()
		trabalhar.text = "Expediente e transporte ▶"
		trabalhar.pressed.connect(celular.abrir_app.bind("trabalho"))
		_conteudo.add_child(trabalhar)
		_primeiro = trabalhar
		_mostrar_emprego(e)
	_texto(_conteudo, "PROPOSTAS", Paleta.AMARELO, 18)
	var encontrou := false
	for c in Game.state.candidaturas:
		if Contratacao.pode_responder(Game.state, c):
			encontrou = true
			var b := Button.new()
			b.text = "Ver proposta · " + str(c.get("empresa", ""))
			b.clip_text = true
			b.custom_minimum_size.y = 32
			b.pressed.connect(_abrir_proposta.bind(str(c["id"])))
			_conteudo.add_child(b)
			if _primeiro == null:
				_primeiro = b
	if not encontrou:
		_texto(_conteudo, "Nenhuma proposta pendente. O RH está alinhando internamente.")
	Game.evento.connect(_ao_evento)
	if not Settings.reduzir_movimento:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)


func _mostrar_emprego(e: Dictionary) -> void:
	_texto(_conteudo, str(e.get("empresa", "")), Paleta.AMARELO, 22)
	_texto(_conteudo, "%s · %s" % [e.get("cargo", ""), e.get("contrato", "")], Paleta.AZUL_FOCO)
	_texto(_conteudo, "%s/mês · início em %s\n%s" % [Finance.formatar_moeda(int(e.get("salario", 0)), Game.state.moeda),
		GameClock.formatar_data(int(e.get("inicio_dia", 1))), e.get("escala", "")])
	var dias: Array[String] = []
	for dia in e.get("dias_de_trabalho", [1, 2, 3, 4, 5]):
		dias.append(GameClock.NOMES_DIAS[int(dia) - 1])
	_texto(_conteudo, "Dias regulares: " + ", ".join(dias))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	_conteudo.add_child(linha)
	var retrato := Control.new()
	retrato.custom_minimum_size = Vector2(104, 164)
	linha.add_child(retrato)
	var pessoa := Catalogo.chefe(str(e.get("chefe", "")))
	_chefe = FiguraPersonagem.new()
	_chefe.definir(pessoa["aparencia"].duplicate(true))
	_chefe.definir_base(Expressoes.do_cargo(str(pessoa.get("cargo", ""))))
	_chefe.position = Vector2(2, 2)
	retrato.add_child(_chefe)
	var detalhes := VBoxContainer.new()
	detalhes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(detalhes)
	_texto(detalhes, "%s · %s" % [pessoa["nome"], pessoa["cargo"]], Paleta.VERDE)
	_texto(detalhes, "“%s”" % pessoa["saudacao"])
	_texto(detalhes, "Calendário previsto", Paleta.AMARELO)
	for pagamento in e.get("pagamentos", []):
		_texto(detalhes, "%s · %s" % [GameClock.formatar_data(int(pagamento.get("dia", 1))), pagamento.get("tipo", "")])


func _process(delta: float) -> void:
	if _chefe == null:
		return
	_tempo += delta
	_chefe.position.y = 2 if Settings.reduzir_movimento else 2 + roundf(sin(_tempo * 2.0))


func _abrir_proposta(id: String) -> void:
	# A ação continua acessível pelo contrato, mesmo se o e-mail original foi apagado.
	var c := ProcessoSeletivo.candidatura(Game.state, id)
	if not Contratacao.pode_responder(Game.state, c):
		celular.avisar("Essa proposta venceu. O RH correu mais que você.")
		return
	celular.abrir_proposta(id)


func _ao_evento(nome: String) -> void:
	if nome in ["dia_novo", "proposta_expirada", "contratado", "proposta_recusada", "demitido"] and not is_queued_for_deletion():
		celular.abrir_app("empregos")


func primeiro_foco() -> Control:
	return _primeiro


func _texto(pai: Control, texto: String, cor: Color = Paleta.PAPEL, tamanho: int = 17) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	pai.add_child(rotulo)
	return rotulo
