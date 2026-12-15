extends AppCelular
## Garagem com confirmação de compra; valores e posse vêm das regras puras.
var _lista: VBoxContainer
var _confirmar := ""

func titulo() -> String:
	return "GARAGEM"

func subtitulo() -> String:
	return Finance.formatar_moeda(Game.state.saldo, Game.state.moeda)

func montar() -> void:
	clip_contents = true
	if not Settings.reduzir_movimento:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.18)
	var scroll := ScrollContainer.new()
	scroll.size = Vector2(LARGURA, ALTURA)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_lista)
	_mostrar()

func _mostrar() -> void:
	for filho in _lista.get_children():
		_lista.remove_child(filho)
		filho.queue_free()
	for modo in ["bicicleta", "moto", "carro"]:
		var dados: Dictionary = Transporte.MODOS[modo]
		var texto := Label.new()
		texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texto.add_theme_font_size_override("font_size", 17)
		texto.text = "%s · %d min por trecho · −%d energia\n%s" % [dados["nome"], dados["minutos"], dados["energia"],
			"A pedalada vem com cansaço incluso." if modo == "bicicleta" else "Combustível de ida e volta cobrado ao sair."]
		_lista.add_child(texto)
		var botao := Button.new()
		botao.custom_minimum_size.y = 32
		botao.clip_text = true
		var preco := Transporte.preco(Game.state, modo)
		botao.text = "Comprado" if Game.state.veiculos.has(modo) else ("Confirmar compra · " if _confirmar == modo else "Comprar · ") + Finance.formatar_moeda(preco, Game.state.moeda)
		botao.disabled = Game.state.veiculos.has(modo) or Game.state.saldo < preco
		botao.pressed.connect(_comprar.bind(modo))
		_lista.add_child(botao)
	if not _confirmar.is_empty():
		var cancelar := Button.new()
		cancelar.text = "Cancelar compra"
		cancelar.pressed.connect(func():
			_confirmar = ""
			_mostrar())
		_lista.add_child(cancelar)

func _comprar(modo: String) -> void:
	if _confirmar == modo:
		if Game.comprar_veiculo(modo):
			celular.avisar("Veículo comprado. Comprovante no Banco.")
		_confirmar = ""
	else:
		_confirmar = modo
	_mostrar()
	celular.atualizar_cabecalho()
