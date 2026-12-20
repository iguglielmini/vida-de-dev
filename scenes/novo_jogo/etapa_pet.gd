extends EtapaNovoJogo
## Etapa 2: tipo de pet (ou nenhum), raça e nome. Bônus e ônus são proposta visual.

const SEM_PET_TEXTO := "Sem pet: menos responsabilidade, menos humor. Dá pra adotar um depois."

var _tipos: Array[Button] = []
var _racas: GridContainer
var _traco: Label
var _campo: LineEdit
var _vitrine: Vitrine
var _linha_nome: Control
var _erro: Label
var _bonus: Label
var _onus: Label
var _icone_bonus: TextureRect
var _icone_onus: TextureRect
var _proposta: Label
var _sem_pet_arte: TextureRect


func montar() -> void:
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	_campo = _vitrine.montar_campo_nome("Nome do pet *", escolhas["pet"].get("nome", ""), "", _mudar_nome)
	_linha_nome = _campo.get_parent()
	_erro = Label.new()
	_erro.position = Vector2(8, 36)
	_erro.size = Vector2(284, 28)
	_erro.add_theme_font_size_override("font_size", 14)
	_erro.add_theme_color_override("font_color", Paleta.ROSA)
	_erro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_erro.visible = false
	_vitrine.add_child(_erro)

	var coluna := janela(Vector2(312, 0), Vector2(508, ALTURA), 6)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 4)
	coluna.add_child(topo)
	_tipos = botoes(topo, Catalogo.TIPOS_PET, _tipo_atual(), _escolher_tipo, 118)

	_racas = GridContainer.new()
	_racas.columns = 4
	_racas.add_theme_constant_override("h_separation", 6)
	_racas.add_theme_constant_override("v_separation", 6)
	coluna.add_child(_racas)

	_sem_pet_arte = TextureRect.new()
	_sem_pet_arte.texture = CatalogoNovoJogoV2.prop("sem_pet")
	_sem_pet_arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sem_pet_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sem_pet_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sem_pet_arte.custom_minimum_size = Vector2(0, 92)
	coluna.add_child(_sem_pet_arte)

	var faixa := HBoxContainer.new()
	faixa.add_theme_constant_override("separation", 8)
	coluna.add_child(faixa)
	_icone_bonus = _icone()
	faixa.add_child(_icone_bonus)
	_bonus = rotulo(faixa, "", "Sub", Paleta.VERDE)
	_icone_onus = _icone()
	faixa.add_child(_icone_onus)
	_onus = rotulo(faixa, "", "Sub", Paleta.AMARELO)
	_proposta = rotulo(coluna, "Proposta em revisão. Não concede ponto nesta versão.", "Sub")
	_proposta.add_theme_font_size_override("font_size", 14)
	_traco = caixa_dica(coluna, "")
	_montar_racas()
	_atualizar()
	_sincronizar_tipos()


func encerrar() -> void:
	if _vitrine:
		_vitrine.cancelar_animacao()


func primeiro_foco() -> Control:
	return _tipos[0]


func campo_invalido() -> Control:
	return _campo


func mostrar_erros(erros: Array) -> void:
	var falhou := false
	for erro in erros:
		if str(erro.get("campo", "")) == "nome_pet":
			falhou = true
			_erro.text = str(erro.get("mensagem", ValidacaoNovoJogo.MSG_NOME_PET))
	_erro.visible = falhou and not escolhas["pet"].is_empty()
	if _campo:
		TemaNovoJogoV2.marcar_erro(_campo, _erro.visible)
	if _erro.visible:
		_campo.grab_focus()


func _tipo_atual() -> String:
	var pet: Dictionary = escolhas["pet"]
	return "nenhum" if pet.is_empty() else pet["tipo"]


func _escolher_tipo(tipo: String) -> void:
	_vitrine.cancelar_animacao()
	if tipo == "nenhum":
		escolhas["pet"] = {}
	else:
		var nome: String = escolhas["pet"].get("nome", "")
		escolhas["pet"] = {"tipo": tipo, "raca": Catalogo.RACAS[tipo][0]["id"], "nome": nome}
	_montar_racas()
	_atualizar()
	_sincronizar_tipos()


func _sincronizar_tipos() -> void:
	var atual := _tipo_atual()
	for i in _tipos.size():
		_tipos[i].set_pressed_no_signal(str(Catalogo.TIPOS_PET[i][0]) == atual)


func _montar_racas() -> void:
	for filho in _racas.get_children():
		filho.queue_free()
	var tipo := _tipo_atual()
	_racas.visible = tipo != "nenhum"
	_linha_nome.visible = tipo != "nenhum"
	_sem_pet_arte.visible = tipo == "nenhum"
	_bonus.visible = tipo != "nenhum"
	_onus.visible = tipo != "nenhum"
	_icone_bonus.visible = tipo != "nenhum"
	_icone_onus.visible = tipo != "nenhum"
	_proposta.visible = tipo != "nenhum"
	if tipo == "nenhum":
		return
	_campo.placeholder_text = Catalogo.EXEMPLO_NOME_PET[tipo]
	var grupo := ButtonGroup.new()
	for r in Catalogo.RACAS[tipo]:
		var b := Button.new()
		b.theme_type_variation = "Cartao"
		b.text = r["nome"]
		b.icon = CatalogoPets.icone(str(r["id"]))
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.add_theme_constant_override("icon_max_width", 64)
		b.custom_minimum_size = Vector2(118, 88)
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = r["id"] == escolhas["pet"]["raca"]
		b.pressed.connect(_escolher_raca.bind(r["id"]))
		_racas.add_child(b)


func _escolher_raca(id: String) -> void:
	_vitrine.cancelar_animacao()
	escolhas["pet"]["raca"] = id
	_atualizar()


func _mudar_nome(texto: String) -> void:
	if not escolhas["pet"].is_empty():
		escolhas["pet"]["nome"] = texto
		if ValidacaoNovoJogo.nome_pet_valido(escolhas["pet"]):
			_erro.visible = false
			TemaNovoJogoV2.marcar_erro(_campo, false)
		_atualizar()


func _atualizar() -> void:
	var pet: Dictionary = escolhas["pet"]
	var p: Dictionary = escolhas["personagem"]
	var nome_dev := str(p["nome"]).strip_edges()
	if nome_dev == "":
		nome_dev = "Dev"
	if pet.is_empty():
		_traco.text = SEM_PET_TEXTO
		_vitrine.mostrar(p, {}, nome_dev)
		return
	var r := Catalogo.raca(pet["tipo"], pet["raca"])
	_traco.text = "%s: %s" % [r["nome"], r["traco"]]
	var proposta := CatalogoNovoJogoV2.proposta_pet(str(pet["raca"]))
	_bonus.text = "+2 %s" % str(proposta.get("bonus", ""))
	_onus.text = str(proposta.get("onus", ""))
	_icone_bonus.texture = CatalogoNovoJogoV2.icone(str(proposta.get("icone_bonus", "")))
	_icone_onus.texture = CatalogoNovoJogoV2.icone(str(proposta.get("icone_onus", "")))
	var nome_pet := str(pet.get("nome", "")).strip_edges()
	_vitrine.mostrar(p, pet, "%s e %s" % [nome_dev, nome_pet if nome_pet != "" else r["nome"]])
	_vitrine.apresentar_interacao()


func _icone() -> TextureRect:
	var icone := TextureRect.new()
	icone.custom_minimum_size = Vector2(20, 20)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return icone
