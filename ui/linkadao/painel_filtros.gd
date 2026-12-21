class_name PainelFiltrosLinkadao
extends PanelContainer
## Painel de filtros do Linkadão, por cima da lista dentro do app.
## As opções vêm de Linkadao.opcoes (só o que existe no feed agora). Não filtra nada sozinho:
## devolve o dicionário de filtros no sinal "aplicado". Esc e Voltar passam pelo app (voltar()).

signal aplicado(filtros: Dictionary)

var _seletores := {}
var _contador: Label
var _estado: GameState


func montar(s: GameState, filtros: Dictionary, largura: float, altura: float) -> void:
	_estado = s
	size = Vector2(largura, altura)
	custom_minimum_size = size
	add_theme_stylebox_override("panel", EstiloLinkadao.caixa(Paleta.FUNDO_MENU, Paleta.AMARELO, 2, 6))
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 4)
	add_child(coluna)
	var topo := HBoxContainer.new()
	topo.add_theme_constant_override("separation", 6)
	coluna.add_child(topo)
	topo.add_child(EstiloLinkadao.icone("filtro"))
	var titulo := EstiloLinkadao.rotulo(CatalogoLinkadao.texto("filtros.titulo", "Filtros"), 17, Paleta.AMARELO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)

	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 8)
	grade.add_theme_constant_override("v_separation", 2)
	grade.size_flags_vertical = Control.SIZE_EXPAND_FILL
	coluna.add_child(grade)
	# Inteiro e com folga: o contêiner arredonda cada coluna para cima e não pode passar da tela.
	var largura_campo := floorf((largura - 12 - 16 - 6) / 3.0)
	for campo in Linkadao.FILTROS:
		var caixa := VBoxContainer.new()
		caixa.add_theme_constant_override("separation", 0)
		caixa.custom_minimum_size = Vector2(largura_campo, 0)
		grade.add_child(caixa)
		caixa.add_child(EstiloLinkadao.rotulo(CatalogoLinkadao.texto("filtros." + campo, campo), 14, Paleta.CINZA_CLARO))
		var opcao := OptionButton.new()
		opcao.name = "Filtro_" + campo
		opcao.add_theme_font_size_override("font_size", 14)
		opcao.custom_minimum_size = Vector2(largura_campo, 24)
		opcao.clip_text = true
		opcao.fit_to_longest_item = false
		opcao.add_item(CatalogoLinkadao.texto("filtros.todos", "Todos"))
		opcao.set_item_metadata(0, "")
		var escolhido := str(filtros.get(campo, ""))
		for item in Linkadao.opcoes(s, campo):
			opcao.add_item(str(item[1]))
			var i := opcao.item_count - 1
			opcao.set_item_metadata(i, item[0])
			if item[0] == escolhido:
				opcao.select(i)
		opcao.item_selected.connect(func(_i): _atualizar_contador())
		caixa.add_child(opcao)
		_seletores[campo] = opcao

	var rodape := HBoxContainer.new()
	rodape.alignment = BoxContainer.ALIGNMENT_END
	rodape.add_theme_constant_override("separation", 8)
	coluna.add_child(rodape)
	_contador = EstiloLinkadao.rotulo("", 14, Paleta.VERDE)
	_contador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rodape.add_child(_contador)
	var limpar := EstiloLinkadao.botao(CatalogoLinkadao.texto("filtros.limpar", "Limpar"))
	limpar.name = "Limpar"
	limpar.pressed.connect(limpar_tudo)
	rodape.add_child(limpar)
	var aplicar := EstiloLinkadao.botao(CatalogoLinkadao.texto("filtros.aplicar", "Ver vagas"), true)
	aplicar.name = "Aplicar"
	aplicar.pressed.connect(func(): aplicado.emit(filtros_escolhidos()))
	rodape.add_child(aplicar)
	_atualizar_contador()


func primeiro_foco() -> Control:
	return _seletores.get(Linkadao.FILTROS[0])


func seletor(campo: String) -> OptionButton:
	return _seletores.get(campo)


func filtros_escolhidos() -> Dictionary:
	var f := {}
	for campo in _seletores:
		var opcao: OptionButton = _seletores[campo]
		var valor := str(opcao.get_item_metadata(maxi(opcao.selected, 0)))
		if not valor.is_empty():
			f[campo] = valor
	return f


func limpar_tudo() -> void:
	for campo in _seletores:
		(_seletores[campo] as OptionButton).select(0)
	_atualizar_contador()


func _atualizar_contador() -> void:
	var n := Linkadao.filtrar(_estado, filtros_escolhidos()).size()
	_contador.text = CatalogoLinkadao.texto("lista.vagas", "%d vagas") % n
	_contador.add_theme_color_override("font_color", Paleta.VERDE if n > 0 else Paleta.ROSA)

