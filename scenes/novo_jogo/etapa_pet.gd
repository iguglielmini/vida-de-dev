extends EtapaNovoJogo
## Etapa 2: tipo de pet (ou nenhum), raça e nome.

const SEM_PET_TEXTO := "Sem pet: menos responsabilidade, menos humor. Dá pra adotar um depois."

var _tipos: Array[Button] = []
var _racas: GridContainer
var _traco: Label
var _campo: LineEdit
var _vitrine: Vitrine
var _linha_nome: Control


func montar() -> void:
	var coluna := janela(Vector2.ZERO, Vector2(548, ALTURA), 8)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 4)
	coluna.add_child(topo)
	_tipos = botoes(topo, Catalogo.TIPOS_PET, _tipo_atual(), _escolher_tipo, 100)

	_racas = GridContainer.new()
	_racas.columns = 4
	_racas.add_theme_constant_override("h_separation", 6)
	_racas.add_theme_constant_override("v_separation", 6)
	coluna.add_child(_racas)

	_traco = caixa_dica(coluna, "")
	_campo = campo_nome(coluna, "Nome do pet", escolhas["pet"].get("nome", ""), "", _mudar_nome)
	_linha_nome = _campo.get_parent()

	_vitrine = Vitrine.new()
	_vitrine.position = Vector2(560, 0)
	add_child(_vitrine)
	_montar_racas()
	_atualizar()


func primeiro_foco() -> Control:
	return _tipos[0]


func _tipo_atual() -> String:
	var pet: Dictionary = escolhas["pet"]
	return "nenhum" if pet.is_empty() else pet["tipo"]


func _escolher_tipo(tipo: String) -> void:
	if tipo == "nenhum":
		escolhas["pet"] = {}
	else:
		var nome: String = escolhas["pet"].get("nome", "")
		escolhas["pet"] = {"tipo": tipo, "raca": Catalogo.RACAS[tipo][0]["id"], "nome": nome}
	_montar_racas()
	_atualizar()


func _montar_racas() -> void:
	for filho in _racas.get_children():
		filho.queue_free()
	var tipo := _tipo_atual()
	_racas.visible = tipo != "nenhum"
	_linha_nome.visible = tipo != "nenhum"
	if tipo == "nenhum":
		return
	_campo.placeholder_text = Catalogo.EXEMPLO_NOME_PET[tipo]
	var grupo := ButtonGroup.new()
	for r in Catalogo.RACAS[tipo]:
		var b := Button.new()
		b.text = r["nome"]
		b.icon = CatalogoPets.icone(str(r["id"]))
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.add_theme_constant_override("icon_max_width", 80)
		b.custom_minimum_size = Vector2(122, 96)
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = r["id"] == escolhas["pet"]["raca"]
		b.pressed.connect(_escolher_raca.bind(r["id"]))
		_racas.add_child(b)


func _escolher_raca(id: String) -> void:
	escolhas["pet"]["raca"] = id
	_atualizar()


func _mudar_nome(texto: String) -> void:
	if not escolhas["pet"].is_empty():
		escolhas["pet"]["nome"] = texto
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
	var nome_pet := str(pet.get("nome", "")).strip_edges()
	_vitrine.mostrar(p, pet, "%s e %s" % [nome_dev, nome_pet if nome_pet != "" else r["nome"]])
