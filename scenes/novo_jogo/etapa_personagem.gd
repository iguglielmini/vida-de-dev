extends EtapaNovoJogo
## Etapa 1: aparência e nome, em três abas (Corpo, Rosto, Roupa), com prévia ao vivo.

var _aba := "corpo"
var _linhas: VBoxContainer
var _vitrine: Vitrine
var _abas: Array[Button] = []
var _campo: LineEdit
var _padrao_aparencia: Dictionary = {}


func montar() -> void:
	_padrao_aparencia = escolhas["personagem"].duplicate(true)
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	_campo = _vitrine.montar_campo_nome("Nome do dev *", _nome_visivel(), "Como te chamam no Slack", _mudar_nome)
	_vitrine.mostrar_acoes_aparencia(true)
	_vitrine.sortear_pedido.connect(_sortear)
	_vitrine.resetar_pedido.connect(_resetar)

	var coluna := janela(Vector2(312, 0), Vector2(508, ALTURA), 6)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 4)
	coluna.add_child(topo)
	_abas = botoes(topo, [["corpo", "Corpo"], ["rosto", "Rosto"], ["roupa", "Roupa"]], _aba, _trocar_aba, 150)
	_linhas = VBoxContainer.new()
	_linhas.add_theme_constant_override("separation", 6)
	coluna.add_child(_linhas)
	_montar_aba()
	_atualizar()


func encerrar() -> void:
	if _vitrine:
		_vitrine.cancelar_animacao()


func primeiro_foco() -> Control:
	return _campo if _campo else _abas[0]


func campo_invalido() -> Control:
	return _campo


func mostrar_erros(erros: Array) -> void:
	var falhou := false
	for erro in erros:
		if str(erro.get("campo", "")) == "nome_dev":
			falhou = true
	TemaNovoJogoV2.marcar_erro(_campo, falhou)


func _nome_visivel() -> String:
	var nome := str(escolhas["personagem"].get("nome", ""))
	if nome == "Dev":
		return ""
	return nome


func _trocar_aba(aba: String) -> void:
	_aba = aba
	_montar_aba()
	_atualizar()


func _montar_aba() -> void:
	for filho in _linhas.get_children():
		filho.queue_free()
	var p: Dictionary = escolhas["personagem"]
	match _aba:
		"corpo":
			botoes(linha(_linhas, "Sexo"), Catalogo.SEXOS, p["sexo"], _escolher.bind("sexo"), 110)
			_cartoes_corpo()
			_cartoes_altura()
			_amostras_cor(linha(_linhas, "Pele"), Catalogo.PELES, "pele")
		"rosto":
			_avisar_se_incompleta(p)
			_cartoes_cabelo()
			_amostras_cor(linha(_linhas, "Cor"), Catalogo.CORES_CABELO, "cor_cabelo")
			if str(p["sexo"]) != "f":
				_escolhas_paper(linha(_linhas, "Barba"), _opcoes_barba_rosto(), _estilo_barba_rosto(p), "barba_estilo", 72)
				_bigode_e_oculos(p)
			else:
				var detalhes := linha(_linhas, "Óculos")
				_acessorio(detalhes, "Óculos", bool(p["oculos"]), CatalogoPaper.oculos(true, str(p["sexo"])), _escolher.bind("oculos"))
		"roupa":
			_avisar_se_incompleta(p)
			_cartoes_roupa()
			_amostras_cor(linha(_linhas, "Roupa"), Catalogo.CORES_ROUPA, "cor_roupa")
			_amostras_cor(linha(_linhas, "Calça"), Catalogo.CORES_CALCA, "cor_calca")


func _escolher(valor, chave: String) -> void:
	escolhas["personagem"][chave] = valor
	if chave in ["pele", "cor_cabelo", "cor_roupa", "cor_calca"]:
		_marcar_cor(chave, true)
	if chave == "barba_estilo":
		escolhas["personagem"]["barba"] = str(valor) != "nenhuma"
	if chave == "sexo":
		var lista := _lista_cabelo(str(valor))
		var ids: Array[String] = []
		for item in lista:
			ids.append(str(item[0]))
		if str(escolhas["personagem"]["cabelo"]) not in ids:
			escolhas["personagem"]["cabelo"] = "careca"
		if str(valor) == "f":
			escolhas["personagem"]["barba"] = false
			escolhas["personagem"]["barba_estilo"] = "nenhuma"
	_montar_aba()
	_atualizar()


func _mudar_nome(texto: String) -> void:
	escolhas["personagem"]["nome"] = texto
	if ValidacaoNovoJogo.nome_dev_valido(texto):
		TemaNovoJogoV2.marcar_erro(_campo, false)
	_atualizar()


func _sortear() -> void:
	var p: Dictionary = escolhas["personagem"]
	var nome := str(p.get("nome", ""))
	p["sexo"] = ["m", "f"].pick_random()
	p["corpo"] = ["magro", "medio", "musculoso", "gordo"].pick_random()
	p["altura"] = ["baixo", "medio", "alto"].pick_random()
	p["cabelo"] = ["careca", "curto", "longo", "cacheado"].pick_random()
	p["pele"] = str(Catalogo.PELES.pick_random()[0])
	p["cor_cabelo"] = str(Catalogo.CORES_CABELO.pick_random()[0])
	p["peca"] = ["camiseta", "moletom", "camisa"].pick_random()
	p["cor_roupa"] = str(Catalogo.CORES_ROUPA.pick_random()[0])
	p["cor_calca"] = str(Catalogo.CORES_CALCA.pick_random()[0])
	p["oculos"] = randf() > 0.5
	if str(p["sexo"]) == "f":
		p["barba"] = false
		p["barba_estilo"] = "nenhuma"
	else:
		var estilos := ["nenhuma", "curta", "longa", "bigode"]
		p["barba_estilo"] = estilos.pick_random()
		p["barba"] = str(p["barba_estilo"]) != "nenhuma"
	p["cores_personalizadas"] = []
	p["nome"] = nome
	escolhas["personagem"] = p
	_montar_aba()
	_atualizar()


func _resetar() -> void:
	var nome := str(escolhas["personagem"].get("nome", ""))
	escolhas["personagem"] = _padrao_aparencia.duplicate(true)
	escolhas["personagem"]["nome"] = nome
	_montar_aba()
	_atualizar()


func _aviso(texto: String) -> void:
	var aviso := Label.new()
	aviso.text = texto
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 16)
	aviso.add_theme_color_override("font_color", Paleta.AMARELO)
	_linhas.add_child(aviso)


func _estilo_barba(p: Dictionary) -> String:
	if not bool(p.get("barba", false)):
		return "nenhuma"
	var estilo := str(p.get("barba_estilo", ""))
	if estilo in ["", "barba"]:
		return "curta"
	return estilo


func _estilo_barba_rosto(p: Dictionary) -> String:
	var estilo := _estilo_barba(p)
	if estilo == "bigode":
		return "nenhuma"
	return estilo


func _opcoes_barba_rosto() -> Array:
	var saida: Array = []
	for item in CatalogoPaper.opcoes_barba():
		if str(item[0]) == "bigode":
			continue
		saida.append(item)
	return saida


func _voltar_pintada(chave: String) -> void:
	_marcar_cor(chave, false)
	_montar_aba()
	_atualizar()


func _marcar_cor(chave: String, ligada: bool) -> void:
	var lista: Array = escolhas["personagem"].get("cores_personalizadas", [])
	lista = lista.duplicate()
	if ligada and chave not in lista:
		lista.append(chave)
	elif not ligada:
		lista.erase(chave)
	escolhas["personagem"]["cores_personalizadas"] = lista


func _amostras_cor(pai: Control, opcoes: Array, chave: String) -> void:
	var p: Dictionary = escolhas["personagem"]
	var lista: Array = p.get("cores_personalizadas", [])
	var atual := str(p.get(chave, "")) if chave in lista else ""
	var pintada := Button.new()
	pintada.text = "Pintada"
	pintada.toggle_mode = true
	pintada.button_pressed = atual == ""
	pintada.custom_minimum_size = Vector2(78, 34)
	pintada.tooltip_text = "Cor original do desenho"
	pintada.theme_type_variation = "Aba"
	pintada.pressed.connect(_voltar_pintada.bind(chave))
	pai.add_child(pintada)
	amostras(pai, opcoes, atual, _escolher.bind(chave))


func _lista_cabelo(sexo: String) -> Array:
	return CatalogoPaper.opcoes_cabelo(sexo)


func _lista_peca(p: Dictionary) -> Array:
	return CatalogoPaper.opcoes_peca(str(p["sexo"]), str(p["corpo"]), str(p["altura"]))


func _avisar_se_incompleta(p: Dictionary) -> void:
	if CatalogoPaper.combinacao_pronta(p):
		return
	_aviso("Prévia antiga, combinação incompleta. Falta: " + ", ".join(CatalogoPaper.faltas_da_combinacao(p)))


func _escolhas_paper(pai: Control, opcoes: Array, atual: String, chave: String, largura: int) -> void:
	var rotulos: Array = []
	for item in opcoes:
		var texto := str(item[1])
		if not bool(item[2]):
			texto += " · falta"
		rotulos.append([item[0], texto])
	var botoes_ui := botoes(pai, rotulos, atual, _escolher.bind(chave), largura)
	for i in botoes_ui.size():
		if bool(opcoes[i][2]):
			continue
		botoes_ui[i].disabled = true
		if str(opcoes[i][0]) != atual:
			botoes_ui[i].button_pressed = false
		botoes_ui[i].tooltip_text = "PNG ainda não existe"


func _acessorio(pai: Control, texto: String, ligado: bool, relativo: String, ao_mudar: Callable) -> void:
	var botao := alternar(pai, texto, ligado, ao_mudar)
	if CatalogoPaper.existe(relativo):
		return
	botao.text = texto + " · falta"
	botao.disabled = true
	botao.tooltip_text = "PNG ainda não existe"


func _cartoes_corpo() -> void:
	var p: Dictionary = escolhas["personagem"]
	var faixa := linha(_linhas, "Físico")
	var grupo := ButtonGroup.new()
	for item in CatalogoPaper.opcoes_corpo(str(p["sexo"]), str(p["altura"])):
		var copia := p.duplicate(true)
		copia["corpo"] = item[0]
		var b := _cartao_figura(str(item[1]), copia, Rect2i(20, 88, 88, 88), str(item[0]) == str(p["corpo"]), grupo)
		b.disabled = not bool(item[2])
		b.pressed.connect(_escolher.bind(item[0], "corpo"))
		faixa.add_child(b)


func _cartoes_altura() -> void:
	var p: Dictionary = escolhas["personagem"]
	var faixa := linha(_linhas, "Altura")
	var grupo := ButtonGroup.new()
	for item in CatalogoPaper.opcoes_altura(str(p["sexo"]), str(p["corpo"])):
		var copia := p.duplicate(true)
		copia["altura"] = item[0]
		var b := _cartao_figura(str(item[1]), copia, Rect2i(28, 8, 72, 200), str(item[0]) == str(p["altura"]), grupo)
		b.custom_minimum_size = Vector2(92, 72)
		b.disabled = not bool(item[2])
		b.pressed.connect(_escolher.bind(item[0], "altura"))
		faixa.add_child(b)


func _cartoes_cabelo() -> void:
	var p: Dictionary = escolhas["personagem"]
	var faixa := linha(_linhas, "Cabelo")
	var grupo := ButtonGroup.new()
	for item in CatalogoPaper.opcoes_cabelo(str(p["sexo"])):
		var copia := p.duplicate(true)
		copia["cabelo"] = item[0]
		var b := _cartao_figura(str(item[1]), copia, Rect2i(16, 4, 96, 96), str(item[0]) == str(p["cabelo"]), grupo)
		b.disabled = not bool(item[2])
		b.pressed.connect(_escolher.bind(item[0], "cabelo"))
		faixa.add_child(b)


func _cartoes_roupa() -> void:
	var p: Dictionary = escolhas["personagem"]
	var faixa := HBoxContainer.new()
	faixa.add_theme_constant_override("separation", 8)
	_linhas.add_child(faixa)
	var grupo := ButtonGroup.new()
	for item in _lista_peca(p):
		var copia := p.duplicate(true)
		copia["peca"] = item[0]
		var b := _cartao_figura(str(item[1]), copia, Rect2i(16, 8, 96, 220), str(item[0]) == str(p["peca"]), grupo)
		b.custom_minimum_size = Vector2(150, 168)
		b.disabled = not bool(item[2])
		b.pressed.connect(_escolher.bind(item[0], "peca"))
		faixa.add_child(b)


func _bigode_e_oculos(p: Dictionary) -> void:
	var faixa := HBoxContainer.new()
	faixa.add_theme_constant_override("separation", 16)
	_linhas.add_child(faixa)
	faixa.add_child(_par_sim_nao("Bigode", _estilo_barba(p) == "bigode", _escolher_bigode))
	faixa.add_child(_par_sim_nao("Óculos", bool(p["oculos"]), _escolher_oculos))


func _par_sim_nao(titulo: String, ligado: bool, ao_escolher: Callable) -> HBoxContainer:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 6)
	var r := Label.new()
	r.text = titulo
	r.theme_type_variation = "Sub"
	caixa.add_child(r)
	botoes(caixa, [["nao", "Não"], ["sim", "Sim"]], "sim" if ligado else "nao", ao_escolher, 56)
	return caixa


func _escolher_bigode(valor: String) -> void:
	if valor == "sim":
		escolhas["personagem"]["barba"] = true
		escolhas["personagem"]["barba_estilo"] = "bigode"
	elif _estilo_barba(escolhas["personagem"]) == "bigode":
		escolhas["personagem"]["barba"] = false
		escolhas["personagem"]["barba_estilo"] = "nenhuma"
	_montar_aba()
	_atualizar()


func _escolher_oculos(valor: String) -> void:
	escolhas["personagem"]["oculos"] = valor == "sim"
	_montar_aba()
	_atualizar()


func _cartao_figura(texto: String, aparencia: Dictionary, recorte: Rect2i, selecionado: bool, grupo: ButtonGroup) -> Button:
	var b := Button.new()
	b.theme_type_variation = "Cartao"
	b.text = texto
	b.toggle_mode = true
	b.button_group = grupo
	b.button_pressed = selecionado
	b.custom_minimum_size = Vector2(92, 78)
	b.icon = _miniatura(aparencia, recorte)
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	b.add_theme_constant_override("icon_max_width", 56)
	return b


func _miniatura(aparencia: Dictionary, recorte: Rect2i) -> Texture2D:
	if not CatalogoPaper.combinacao_pronta(aparencia):
		return null
	var montagem := PaperDoll.montar(aparencia)
	var img: Image = montagem.get("imagem", null)
	if img == null:
		return null
	var area := recorte.intersection(Rect2i(0, 0, img.get_width(), img.get_height()))
	if area.size.x <= 0 or area.size.y <= 0:
		return ImageTexture.create_from_image(img)
	return ImageTexture.create_from_image(img.get_region(area))


func _atualizar() -> void:
	var p: Dictionary = escolhas["personagem"]
	var nome := str(p["nome"]).strip_edges()
	_vitrine.definir_zoom_rosto(_aba == "rosto")
	_vitrine.mostrar(p, {}, nome if nome != "" else "Dev")
