extends EtapaNovoJogo
## Etapa 2: tipo de pet (ou nenhum), raça e nome. Bônus e ônus são proposta visual.

const SEM_PET_TEXTO := "Sem pet. Só você e os bugs por enquanto."

var _tipos: Array[Button] = []
var _racas: GridContainer
var _traco: Label
var _campo: LineEdit
var _vitrine: Vitrine
var _linha_nome: Control
var _proposta: Label
var _sem_pet_arte: TextureRect
var _peixe_painel: HBoxContainer
var _peixe_arte: TextureRect
var _peixe_cuidados: TextureRect
var _peixe_bonus: Label
var _peixe_onus: Label
var _descricao: Label


func montar() -> void:
	_vitrine = Vitrine.new()
	_vitrine.position = Vector2.ZERO
	add_child(_vitrine)
	_campo = _vitrine.montar_campo_nome("Nome do pet *", escolhas["pet"].get("nome", ""), "", _mudar_nome)
	_linha_nome = _campo.get_parent()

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

	_peixe_painel = HBoxContainer.new()
	_peixe_painel.add_theme_constant_override("separation", 8)
	_peixe_painel.visible = false
	coluna.add_child(_peixe_painel)
	var cartao_peixe := PanelContainer.new()
	cartao_peixe.theme_type_variation = "Chip"
	cartao_peixe.custom_minimum_size = Vector2(200, 188)
	_peixe_painel.add_child(cartao_peixe)
	var coluna_peixe := VBoxContainer.new()
	cartao_peixe.add_child(coluna_peixe)
	_peixe_arte = TextureRect.new()
	_peixe_arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_peixe_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_peixe_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_peixe_arte.custom_minimum_size = Vector2(160, 112)
	coluna_peixe.add_child(_peixe_arte)
	rotulo(coluna_peixe, "Peixinho", "Titulo")
	_peixe_bonus = rotulo(coluna_peixe, "", "", Paleta.VERDE)
	_peixe_onus = rotulo(coluna_peixe, "", "", Paleta.ROSA)
	var lado := VBoxContainer.new()
	lado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_peixe_painel.add_child(lado)
	rotulo(lado, "Ajuda a sobreviver ao código legado.", "Sub")
	_peixe_cuidados = TextureRect.new()
	_peixe_cuidados.texture = CatalogoNovoJogoV2.prop("cuidados_peixe")
	_peixe_cuidados.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_peixe_cuidados.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_peixe_cuidados.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_peixe_cuidados.custom_minimum_size = Vector2(0, 120)
	lado.add_child(_peixe_cuidados)

	_sem_pet_arte = TextureRect.new()
	_sem_pet_arte.texture = CatalogoNovoJogoV2.prop("sem_pet")
	_sem_pet_arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sem_pet_arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sem_pet_arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_sem_pet_arte.custom_minimum_size = Vector2(0, 120)
	coluna.add_child(_sem_pet_arte)

	_descricao = caixa_dica(coluna, "")
	_proposta = rotulo(coluna, "Proposta em revisão. Não concede ponto nesta versão.", "Sub")
	_proposta.add_theme_font_size_override("font_size", 14)
	_traco = _descricao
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
	falhou = falhou and not escolhas["pet"].is_empty()
	if _campo:
		TemaNovoJogoV2.marcar_erro(_campo, falhou)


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
	_racas.visible = tipo in ["gato", "cachorro"]
	_peixe_painel.visible = tipo == "peixe"
	_linha_nome.visible = tipo != "nenhum"
	_sem_pet_arte.visible = tipo == "nenhum"
	_proposta.visible = tipo != "nenhum"
	if tipo == "nenhum":
		_campo.placeholder_text = ""
		return
	_campo.placeholder_text = Catalogo.EXEMPLO_NOME_PET[tipo]
	if tipo == "peixe":
		_peixe_arte.texture = CatalogoPets.sprite("peixe")
		var proposta := CatalogoNovoJogoV2.proposta_pet("peixe")
		_peixe_bonus.text = "+2 %s" % str(proposta.get("bonus", ""))
		_peixe_onus.text = str(proposta.get("onus", ""))
		return
	var grupo := ButtonGroup.new()
	for r in Catalogo.RACAS[tipo]:
		_racas.add_child(_cartao_raca(r, grupo))


func _cartao_raca(r: Dictionary, grupo: ButtonGroup) -> Button:
	var proposta := CatalogoNovoJogoV2.proposta_pet(str(r["id"]))
	var b := Button.new()
	b.theme_type_variation = "Cartao"
	b.toggle_mode = true
	b.button_group = grupo
	b.button_pressed = r["id"] == escolhas["pet"]["raca"]
	b.custom_minimum_size = Vector2(118, 176)
	b.clip_contents = true
	b.pressed.connect(_escolher_raca.bind(r["id"]))
	var coluna := VBoxContainer.new()
	coluna.position = Vector2(4, 4)
	coluna.size = Vector2(110, 160)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(coluna)
	var arte := TextureRect.new()
	arte.texture = CatalogoPets.sprite(str(r["id"]))
	arte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	arte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arte.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arte.custom_minimum_size = Vector2(110, 72)
	arte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_child(arte)
	var nome := Label.new()
	nome.text = str(r["nome"])
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if b.button_pressed:
		nome.add_theme_color_override("font_color", Paleta.TINTA)
		var faixa := StyleBoxFlat.new()
		faixa.bg_color = Paleta.AMARELO
		nome.add_theme_stylebox_override("normal", faixa)
	coluna.add_child(nome)
	coluna.add_child(_linha_proposta("+2 %s" % str(proposta.get("bonus", "")), str(proposta.get("icone_bonus", "")), Paleta.VERDE))
	coluna.add_child(_linha_proposta(str(proposta.get("onus", "")), str(proposta.get("icone_onus", "")), Paleta.ROSA))
	b.text = str(r["nome"])
	b.add_theme_color_override("font_color", Color(0, 0, 0, 0))
	b.add_theme_color_override("font_pressed_color", Color(0, 0, 0, 0))
	b.add_theme_color_override("font_hover_color", Color(0, 0, 0, 0))
	b.add_theme_color_override("font_focus_color", Color(0, 0, 0, 0))
	return b


func _linha_proposta(texto: String, icone_id: String, cor: Color) -> HBoxContainer:
	var linha_ui := HBoxContainer.new()
	linha_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha_ui.add_theme_constant_override("separation", 4)
	var icone := TextureRect.new()
	icone.texture = CatalogoNovoJogoV2.icone(icone_id)
	icone.custom_minimum_size = Vector2(16, 16)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha_ui.add_child(icone)
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", 13)
	r.add_theme_color_override("font_color", cor)
	r.autowrap_mode = TextServer.AUTOWRAP_OFF
	r.clip_text = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha_ui.add_child(r)
	return linha_ui


func _escolher_raca(id: String) -> void:
	_vitrine.cancelar_animacao()
	escolhas["pet"]["raca"] = id
	_montar_racas()
	_atualizar()


func _mudar_nome(texto: String) -> void:
	if not escolhas["pet"].is_empty():
		escolhas["pet"]["nome"] = texto
		if ValidacaoNovoJogo.nome_pet_valido(escolhas["pet"]):
			TemaNovoJogoV2.marcar_erro(_campo, false)
		_atualizar()


func _atualizar() -> void:
	var pet: Dictionary = escolhas["pet"]
	var p: Dictionary = escolhas["personagem"]
	var nome_dev := str(p["nome"]).strip_edges()
	if nome_dev == "":
		nome_dev = "Dev"
	if pet.is_empty():
		_descricao.text = SEM_PET_TEXTO
		_vitrine.mostrar(p, {}, nome_dev)
		return
	var r := Catalogo.raca(pet["tipo"], pet["raca"])
	_descricao.text = "%s: %s" % [r["nome"], r["traco"]]
	var nome_pet := str(pet.get("nome", "")).strip_edges()
	_vitrine.mostrar(p, pet, "%s e %s" % [nome_dev, nome_pet if nome_pet != "" else r["nome"]])
	_vitrine.apresentar_interacao()
