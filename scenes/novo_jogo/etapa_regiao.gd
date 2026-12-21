extends EtapaNovoJogo
## Etapa 4: região e lugar. Os números vêm do catálogo. A arte não altera economia.

var _grupos: Array[Button] = []
var _lugares: GridContainer
var _nome: Label
var _idioma: Label
var _salario: Label
var _aluguel: Label
var _custo: ProgressBar
var _vagas: ProgressBar
var _remoto: ProgressBar
var _custo_n: Label
var _vagas_n: Label
var _remoto_n: Label
var _piada: Label
var _arte: TextureRect
var _botoes_lugar: Array[Button] = []


func montar() -> void:
	var esquerda := janela(Vector2.ZERO, Vector2(404, ALTURA), 8)
	var topo := HFlowContainer.new()
	topo.add_theme_constant_override("h_separation", 4)
	esquerda.add_child(topo)
	var lista := []
	for g in Catalogo.ORDEM_REGIOES:
		lista.append([g, "Am. Latina" if g == "latam" else Catalogo.REGIOES[g]["nome"]])
	var grupo_atual := str(escolhas.get("regiao_grupo", ""))
	_grupos = botoes(topo, lista, grupo_atual if Catalogo.REGIOES.has(grupo_atual) else "", _escolher_grupo, 88)

	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	esquerda.add_child(rolagem)
	_lugares = GridContainer.new()
	_lugares.columns = 2
	_lugares.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lugares.add_theme_constant_override("h_separation", 5)
	_lugares.add_theme_constant_override("v_separation", 5)
	rolagem.add_child(_lugares)

	var direita := janela(Vector2(416, 0), Vector2(404, ALTURA), 6)
	var cabeca := HBoxContainer.new()
	direita.add_child(cabeca)
	var textos := VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabeca.add_child(textos)
	_nome = rotulo(textos, "", "Titulo")
	_idioma = rotulo(textos, "", "Sub")
	_arte = TextureRect.new()
	_arte.custom_minimum_size = Vector2(168, 72)
	_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cabeca.add_child(_arte)
	_salario = _linha_valor(direita, "Salário médio de pleno", Paleta.AMARELO, "networking")
	_aluguel = _linha_valor(direita, "Aluguel da quitinete", Paleta.ROSA, "aquario")
	_custo = _barra(direita, "Custo de vida", Paleta.ROSA)
	_custo_n = _ultimo_numero(direita)
	_vagas = _barra(direita, "Vagas abertas", Paleta.VERDE)
	_vagas_n = _ultimo_numero(direita)
	_remoto = _barra(direita, "Vagas remotas", Paleta.AZUL_FOCO)
	_remoto_n = _ultimo_numero(direita)
	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	direita.add_child(espaco)
	_piada = caixa_dica(direita, "")
	var nota := rotulo(direita, "Valores do jogo", "Sub", Paleta.LILAS)
	nota.add_theme_font_size_override("font_size", 15)

	_montar_lugares()
	_atualizar()


func primeiro_foco() -> Control:
	var indice := Catalogo.ORDEM_REGIOES.find(str(escolhas.get("regiao_grupo", "")))
	if indice < 0:
		return _grupos[0]
	return _grupos[indice]


func campo_invalido() -> Control:
	for botao in _botoes_lugar:
		if botao.text == str(escolhas.get("regiao_lugar", "")):
			return botao
	if not _botoes_lugar.is_empty():
		return _botoes_lugar[0]
	return primeiro_foco()


func mostrar_erros(erros: Array) -> void:
	var falhou := false
	for erro in erros:
		if str(erro.get("campo", "")) == "regiao":
			falhou = true
	for botao in _botoes_lugar:
		TemaNovoJogoV2.marcar_erro_botao(botao, falhou)
	for grupo in _grupos:
		TemaNovoJogoV2.marcar_erro_botao(grupo, falhou)


func _linha_valor(pai: Control, texto: String, cor: Color, _icone: String) -> Label:
	var caixa := HBoxContainer.new()
	pai.add_child(caixa)
	var r := rotulo(caixa, texto)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return rotulo(caixa, "", "", cor)


func _barra(pai: Control, texto: String, cor: Color) -> ProgressBar:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	pai.add_child(caixa)
	var r := rotulo(caixa, texto)
	r.custom_minimum_size = Vector2(120, 0)
	var barra := ProgressBar.new()
	barra.show_percentage = false
	barra.max_value = 100
	barra.custom_minimum_size = Vector2(0, 12)
	barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	barra.add_theme_stylebox_override("fill", cheio)
	caixa.add_child(barra)
	var n := rotulo(caixa, "", "Sub")
	n.custom_minimum_size = Vector2(48, 0)
	return barra


func _ultimo_numero(pai: Control) -> Label:
	var caixa: HBoxContainer = pai.get_child(pai.get_child_count() - 1)
	return caixa.get_child(caixa.get_child_count() - 1)


func _escolher_grupo(grupo: String) -> void:
	escolhas["regiao_grupo"] = grupo
	escolhas["regiao_lugar"] = Catalogo.REGIOES[grupo]["lugares"][0]["nome"]
	_limpar_destaque()
	_montar_lugares()
	_atualizar()


func _montar_lugares() -> void:
	for filho in _lugares.get_children():
		filho.queue_free()
	_botoes_lugar.clear()
	var grupo_id := str(escolhas.get("regiao_grupo", ""))
	if not Catalogo.REGIOES.has(grupo_id):
		return
	var grupo := ButtonGroup.new()
	for l in Catalogo.REGIOES[grupo_id]["lugares"]:
		var b := Button.new()
		b.text = l["nome"]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = l["nome"] == escolhas["regiao_lugar"]
		b.custom_minimum_size = Vector2(178, 32)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.theme_type_variation = "Aba"
		b.pressed.connect(_escolher_lugar.bind(l["nome"]))
		_lugares.add_child(b)
		_botoes_lugar.append(b)


func _escolher_lugar(nome: String) -> void:
	escolhas["regiao_lugar"] = nome
	_limpar_destaque()
	_atualizar()


func _limpar_destaque() -> void:
	for botao in _botoes_lugar:
		TemaNovoJogoV2.marcar_erro_botao(botao, false)
	for grupo in _grupos:
		TemaNovoJogoV2.marcar_erro_botao(grupo, false)


func _atualizar() -> void:
	var grupo := str(escolhas.get("regiao_grupo", ""))
	if not Catalogo.REGIOES.has(grupo):
		return
	var r: Dictionary = Catalogo.REGIOES[grupo]
	var l := Catalogo.lugar(grupo, str(escolhas.get("regiao_lugar", "")))
	var moeda: String = r["moeda"]
	_nome.text = str(l["nome"]).to_upper()
	_idioma.text = "%s · %s" % [r["idioma"], moeda]
	_salario.text = Finance.formatar_curto(l["salario_pleno"], moeda) + "/mês"
	_aluguel.text = Finance.formatar_curto(Catalogo.aluguel(grupo, l["nome"]), moeda) + " a cada 30 dias"
	_custo.value = l["custo"]
	_vagas.value = l["vagas"]
	_remoto.value = l["remoto"]
	_custo_n.text = "~%d%%" % int(l["custo"])
	_vagas_n.text = "~%d%%" % int(l["vagas"])
	_remoto_n.text = "~%d%%" % int(l["remoto"])
	_piada.text = l["piada"]
	_arte.texture = CatalogoNovoJogoV2.ilustracao_regiao(grupo, str(l["nome"]))
	for b in _botoes_lugar:
		b.set_pressed_no_signal(b.text == escolhas["regiao_lugar"])
