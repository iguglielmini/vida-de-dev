extends EtapaNovoJogo
## Etapa 3: como o dev aprendeu a programar. Muda dívida inicial e stacks.

const LARGURA_CARTAO := 266.0

var _cartoes: Array[Button] = []
var _titulos: Dictionary = {}


func montar() -> void:
	var grupo := ButtonGroup.new()
	var x := 0.0
	for id in Catalogo.ORDEM_ORIGENS:
		var o: Dictionary = Catalogo.ORIGENS[id]
		var cartao := Button.new()
		cartao.theme_type_variation = "Cartao"
		cartao.clip_contents = true
		cartao.toggle_mode = true
		cartao.button_group = grupo
		cartao.button_pressed = id == escolhas["origem"]
		cartao.position = Vector2(x, 0)
		cartao.size = Vector2(LARGURA_CARTAO, ALTURA)
		cartao.tooltip_text = "%s: %s" % [o["nome"], o["tempo"]]
		cartao.pressed.connect(_escolher.bind(id))
		add_child(cartao)
		_cartoes.append(cartao)
		_montar_conteudo(cartao, id, o)
		x += LARGURA_CARTAO + 11
	_atualizar()


func primeiro_foco() -> Control:
	return _cartoes[Catalogo.ORDEM_ORIGENS.find(escolhas["origem"])]


func _montar_conteudo(cartao: Button, id: String, o: Dictionary) -> void:
	var coluna := VBoxContainer.new()
	coluna.position = Vector2(12, 10)
	coluna.size = Vector2(LARGURA_CARTAO - 24, ALTURA - 20)
	coluna.add_theme_constant_override("separation", 4)
	cartao.add_child(coluna)

	var icone := TextureRect.new()
	icone.texture = CatalogoNovoJogoV2.origem(id)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	icone.custom_minimum_size = Vector2(LARGURA_CARTAO - 24, 108)
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coluna.add_child(icone)
	_titulos[id] = rotulo(coluna, o["nome"].to_upper(), "Titulo")
	rotulo(coluna, o["tempo"], "Sub")

	for pro in o["pros"]:
		rotulo(coluna, "+ " + pro, "", Paleta.VERDE)
	for contra in o["contras"]:
		rotulo(coluna, "− " + contra, "", Paleta.ROSA)
	var espaco := Control.new()
	espaco.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(espaco)
	var frase := rotulo(coluna, o["frase"], "Sub")
	frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	frase.custom_minimum_size = Vector2(LARGURA_CARTAO - 24, 0)
	_ignorar_mouse(coluna)


func _ignorar_mouse(no: Node) -> void:
	if no is Control:
		no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for filho in no.get_children():
		_ignorar_mouse(filho)


func _escolher(id: String) -> void:
	escolhas["origem"] = id
	_atualizar()


func _atualizar() -> void:
	for id in _titulos:
		var cor := Paleta.AMARELO if id == escolhas["origem"] else Paleta.PAPEL
		_titulos[id].add_theme_color_override("font_color", cor)
