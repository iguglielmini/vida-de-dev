extends EtapaNovoJogo
## Etapa 1: aparência e nome, em três abas (Corpo, Rosto, Roupa), com prévia ao vivo.

var _aba := "corpo"
var _linhas: VBoxContainer
var _vitrine: Vitrine
var _abas: Array[Button] = []


func montar() -> void:
	var coluna := janela(Vector2.ZERO, Vector2(548, ALTURA), 10)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 4)
	coluna.add_child(topo)
	_abas = botoes(topo, [["corpo", "Corpo"], ["rosto", "Rosto"], ["roupa", "Roupa"]], _aba, _trocar_aba, 96)
	_linhas = VBoxContainer.new()
	_linhas.add_theme_constant_override("separation", 8)
	coluna.add_child(_linhas)

	_vitrine = Vitrine.new()
	_vitrine.position = Vector2(560, 0)
	add_child(_vitrine)
	_montar_aba()
	_atualizar()


func primeiro_foco() -> Control:
	return _abas[0]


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
			botoes(linha(_linhas, "Corpo"), Catalogo.CORPOS, p["corpo"], _escolher.bind("corpo"))
			botoes(linha(_linhas, "Altura"), Catalogo.ALTURAS, p["altura"], _escolher.bind("altura"))
			campo_nome(_linhas, "Nome", p["nome"] if p["nome"] != "Dev" else "", "Como te chamam no Slack", _mudar_nome)
		"rosto":
			if not CatalogoPaper.prova_pronta():
				_aviso("Corte não muda esta pintura. Aguarda os PNGs da prova.")
			amostras(linha(_linhas, "Pele"), Catalogo.PELES, p["pele"], _escolher.bind("pele"))
			botoes(linha(_linhas, "Cabelo"), _lista_cabelo(str(p["sexo"])), str(p["cabelo"]), _escolher.bind("cabelo"), 86)
			amostras(linha(_linhas, "Cor"), Catalogo.CORES_CABELO, p["cor_cabelo"], _escolher.bind("cor_cabelo"))
			var detalhes := linha(_linhas, "Detalhes")
			alternar(detalhes, "Óculos", p["oculos"], _escolher.bind("oculos"))
			if str(p["sexo"]) != "f":
				alternar(detalhes, "Barba", p["barba"], _escolher.bind("barba"))
		"roupa":
			if not CatalogoPaper.prova_pronta():
				_aviso("A peça não muda esta pintura. Aguarda os PNGs da prova.")
			botoes(linha(_linhas, "Peça"), _lista_peca(p), p["peca"], _escolher.bind("peca"), 100)
			amostras(linha(_linhas, "Cor"), Catalogo.CORES_ROUPA, p["cor_roupa"], _escolher.bind("cor_roupa"))
			amostras(linha(_linhas, "Calça"), Catalogo.CORES_CALCA, p["cor_calca"], _escolher.bind("cor_calca"))


## Recebe o valor escolhido e a chave (o bind vem depois do argumento do sinal).
func _escolher(valor, chave: String) -> void:
	escolhas["personagem"][chave] = valor
	if chave == "sexo":
		var lista := _lista_cabelo(str(valor))
		var ids: Array[String] = []
		for item in lista:
			ids.append(str(item[0]))
		if str(escolhas["personagem"]["cabelo"]) not in ids:
			escolhas["personagem"]["cabelo"] = ids[0]
		if str(valor) == "f":
			escolhas["personagem"]["barba"] = false
		if _aba == "rosto":
			_montar_aba()
	_atualizar()


func _mudar_nome(texto: String) -> void:
	escolhas["personagem"]["nome"] = texto
	_atualizar()


func _aviso(texto: String) -> void:
	var aviso := Label.new()
	aviso.text = texto
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size", 16)
	aviso.add_theme_color_override("font_color", Paleta.AMARELO)
	_linhas.add_child(aviso)


func _lista_cabelo(sexo: String) -> Array:
	if CatalogoPaper.prova_pronta():
		return CatalogoPaper.opcoes_cabelo(sexo)
	return Catalogo.cabelos_de(sexo)


func _lista_peca(p: Dictionary) -> Array:
	if CatalogoPaper.prova_pronta():
		return CatalogoPaper.opcoes_peca(str(p["sexo"]), str(p["corpo"]), str(p["altura"]))
	return Catalogo.PECAS


func _atualizar() -> void:
	var p: Dictionary = escolhas["personagem"]
	var nome := str(p["nome"]).strip_edges()
	_vitrine.mostrar(p, {}, nome if nome != "" else "Dev")
