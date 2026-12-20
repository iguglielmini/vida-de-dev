extends EtapaNovoJogo
## Etapa 1: aparência e nome, em três abas (Corpo, Rosto, Roupa), com prévia ao vivo.

var _aba := "corpo"
var _linhas: VBoxContainer
var _vitrine: Vitrine
var _abas: Array[Button] = []
var _campo: LineEdit
var _erro: Label


func montar() -> void:
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	_campo = _vitrine.montar_campo_nome("Nome do dev *", _nome_visivel(), "Como te chamam no Slack", _mudar_nome)
	_erro = Label.new()
	_erro.position = Vector2(8, 36)
	_erro.size = Vector2(284, 28)
	_erro.add_theme_font_size_override("font_size", 14)
	_erro.add_theme_color_override("font_color", Paleta.ROSA)
	_erro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_erro.visible = false
	_vitrine.add_child(_erro)

	var coluna := janela(Vector2(312, 0), Vector2(508, ALTURA), 8)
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
			_erro.text = str(erro.get("mensagem", ValidacaoNovoJogo.MSG_NOME_DEV))
	_erro.visible = falhou
	TemaNovoJogoV2.marcar_erro(_campo, falhou)
	if falhou:
		_campo.grab_focus()


func _nome_visivel() -> String:
	var nome := str(escolhas["personagem"].get("nome", ""))
	if nome == "Dev":
		return ""
	return nome


func _trocar_aba(aba: String) -> void:
	_aba = aba
	_montar_aba()


func _montar_aba() -> void:
	for filho in _linhas.get_children():
		filho.queue_free()
	var p: Dictionary = escolhas["personagem"]
	match _aba:
		"corpo":
			botoes(linha(_linhas, "Sexo"), Catalogo.SEXOS, p["sexo"], _escolher.bind("sexo"), 110)
			_escolhas_paper(linha(_linhas, "Físico"), CatalogoPaper.opcoes_corpo(str(p["sexo"]), str(p["altura"])), str(p["corpo"]), "corpo", 88)
			_escolhas_paper(linha(_linhas, "Altura"), CatalogoPaper.opcoes_altura(str(p["sexo"]), str(p["corpo"])), str(p["altura"]), "altura", 88)
		"rosto":
			_avisar_se_incompleta(p)
			_amostras_cor(linha(_linhas, "Pele"), Catalogo.PELES, "pele")
			_escolhas_paper(linha(_linhas, "Cabelo"), _lista_cabelo(str(p["sexo"])), str(p["cabelo"]), "cabelo", 100)
			_amostras_cor(linha(_linhas, "Cor"), Catalogo.CORES_CABELO, "cor_cabelo")
			var detalhes := linha(_linhas, "Detalhes")
			_acessorio(detalhes, "Óculos", bool(p["oculos"]), CatalogoPaper.oculos(true, str(p["sexo"])), _escolher.bind("oculos"))
			if str(p["sexo"]) != "f":
				_escolhas_paper(linha(_linhas, "Barba"), CatalogoPaper.opcoes_barba(), _estilo_barba(p), "barba_estilo", 72)
		"roupa":
			_avisar_se_incompleta(p)
			_escolhas_paper(linha(_linhas, "Peça"), _lista_peca(p), str(p["peca"]), "peca", 110)
			_amostras_cor(linha(_linhas, "Cor"), Catalogo.CORES_ROUPA, "cor_roupa")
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
		if _aba == "rosto":
			_montar_aba()
	if chave in ["pele", "cor_cabelo", "cor_roupa", "cor_calca"] and _aba in ["rosto", "roupa"]:
		_montar_aba()
	_atualizar()


func _mudar_nome(texto: String) -> void:
	escolhas["personagem"]["nome"] = texto
	if ValidacaoNovoJogo.nome_dev_valido(texto):
		_erro.visible = false
		TemaNovoJogoV2.marcar_erro(_campo, false)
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


func _atualizar() -> void:
	var p: Dictionary = escolhas["personagem"]
	var nome := str(p["nome"]).strip_edges()
	_vitrine.mostrar(p, {}, nome if nome != "" else "Dev")
