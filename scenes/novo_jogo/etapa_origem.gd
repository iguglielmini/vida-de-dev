extends EtapaNovoJogo
## Etapa 3: como o dev aprendeu a programar. Muda dívida inicial e stacks.

const LARGURA_CARTAO := 266.0

var _cartoes: Array[Button] = []
var _titulos: Dictionary = {}
var _faixas: Dictionary = {}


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
		cartao.button_pressed = id == str(escolhas.get("origem", ""))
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
	return campo_invalido()


func campo_invalido() -> Control:
	var indice := Catalogo.ORDEM_ORIGENS.find(str(escolhas.get("origem", "")))
	if indice < 0:
		return _cartoes[0]
	return _cartoes[indice]


func mostrar_erros(erros: Array) -> void:
	var falhou := false
	for erro in erros:
		if str(erro.get("campo", "")) == "origem":
			falhou = true
	for cartao in _cartoes:
		TemaNovoJogoV2.marcar_erro_botao(cartao, falhou)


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
	icone.custom_minimum_size = Vector2(LARGURA_CARTAO - 24, 96)
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	coluna.add_child(icone)
	var faixa := Label.new()
	faixa.text = o["nome"].to_upper()
	faixa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	faixa.theme_type_variation = "Titulo"
	_faixas[id] = faixa
	coluna.add_child(faixa)
	_titulos[id] = faixa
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
	for cartao in _cartoes:
		TemaNovoJogoV2.marcar_erro_botao(cartao, false)
	_atualizar()


func _atualizar() -> void:
	for i in _cartoes.size():
		var id: String = Catalogo.ORDEM_ORIGENS[i]
		var escolhido: bool = id == escolhas["origem"]
		_cartoes[i].set_pressed_no_signal(escolhido)
		var faixa: Label = _faixas[id]
		if escolhido:
			faixa.add_theme_color_override("font_color", Paleta.TINTA)
			var ouro := StyleBoxFlat.new()
			ouro.bg_color = Paleta.AMARELO
			faixa.add_theme_stylebox_override("normal", ouro)
		else:
			faixa.add_theme_color_override("font_color", Paleta.PAPEL)
			var creme := StyleBoxFlat.new()
			creme.bg_color = Color("f6e7c1")
			faixa.add_theme_stylebox_override("normal", creme)
			faixa.add_theme_color_override("font_color", Paleta.TINTA)
