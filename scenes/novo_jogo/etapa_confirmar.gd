extends EtapaNovoJogo
## Etapa 5: resumo antes de começar. Usa Simulation.nova_partida só para exibir valores.

var _vitrine: Vitrine


func montar() -> void:
	var s := Simulation.nova_partida(escolhas)
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	var nome_pet := Catalogo.descrever_pet(s.pet)
	_vitrine.mostrar(s.personagem, s.pet, s.nome if s.pet.is_empty() else "%s e %s" % [s.nome, str(s.pet.get("nome", nome_pet))])
	if not s.pet.is_empty():
		_vitrine.apresentar_interacao()

	var coluna := janela(Vector2(312, 0), Vector2(508, ALTURA), 4)
	var titulo := rotulo(coluna, "Tudo pronto, %s?" % s.nome, "Titulo")
	titulo.add_theme_font_size_override("font_size", 10)
	titulo.custom_minimum_size = Vector2(0, 22)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 4)
	coluna.add_child(grade)

	var origem: Dictionary = Catalogo.ORIGENS[s.origem]
	var regiao: Dictionary = Catalogo.REGIOES[s.regiao_grupo]
	_cartao(grade, "Nome: %s" % s.nome, "coracao")
	_cartao(grade, "Pet: %s" % Catalogo.descrever_pet(s.pet), "carinho")
	_cartao(grade, "Origem: %s" % origem["nome"], "organizacao")
	_cartao(grade, "Região: %s, %s" % [s.regiao_lugar, regiao["nome"]], "passeio")

	if not s.pet.is_empty():
		var proposta := CatalogoNovoJogoV2.proposta_pet(str(s.pet.get("raca", "")))
		var faixa := HBoxContainer.new()
		faixa.add_theme_constant_override("separation", 8)
		coluna.add_child(faixa)
		_pilula(faixa, "+2 %s" % str(proposta.get("bonus", "")), Paleta.VERDE, str(proposta.get("icone_bonus", "")))
		_pilula(faixa, str(proposta.get("onus", "")), Paleta.AMARELO, str(proposta.get("icone_onus", "")))

	_cartao_largo(coluna, "%s e uma quitinete" % Finance.formatar_curto(s.saldo, s.moeda), "Paciência")
	_cartao_largo(coluna, "Aluguel: %s a cada 30 dias" % Finance.formatar_curto(s.aluguel, s.moeda), "Moradia")
	for divida in s.dividas:
		_cartao_largo(coluna, "Dívida: %s/mês por %d meses" % [Finance.formatar_curto(divida["parcela"], s.moeda), divida["restantes"]], "Dívida")

	caixa_dica(coluna, "No ritmo normal, cada dia dura 16 minutos. Primeiro objetivo: uma vaga de júnior antes do aluguel vencer.")


func encerrar() -> void:
	if _vitrine:
		_vitrine.cancelar_animacao()


func mostrar_erros(_erros: Array) -> void:
	pass


func _cartao(pai: Control, texto: String, icone_id: String) -> void:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 6)
	pai.add_child(caixa)
	var icone := TextureRect.new()
	icone.texture = CatalogoNovoJogoV2.icone(icone_id)
	icone.custom_minimum_size = Vector2(18, 18)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	caixa.add_child(icone)
	var painel := PanelContainer.new()
	painel.theme_type_variation = "Chip"
	painel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caixa.add_child(painel)
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", 16)
	painel.add_child(r)


func _cartao_largo(pai: Control, texto: String, _chave: String) -> void:
	var painel := PanelContainer.new()
	painel.theme_type_variation = "Chip"
	pai.add_child(painel)
	var r := Label.new()
	r.text = texto
	painel.add_child(r)


func _pilula(pai: Control, texto: String, cor: Color, icone_id: String) -> void:
	var caixa := HBoxContainer.new()
	caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pai.add_child(caixa)
	var icone := TextureRect.new()
	icone.texture = CatalogoNovoJogoV2.icone(icone_id)
	icone.custom_minimum_size = Vector2(18, 18)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	caixa.add_child(icone)
	var r := Label.new()
	r.text = texto
	r.add_theme_color_override("font_color", cor)
	caixa.add_child(r)
