class_name EtapaNovoJogo
extends Control
## Base das etapas do Novo jogo. Cada etapa monta a própria interface em montar()
## e grava as escolhas no dicionário compartilhado "escolhas".

const LARGURA := 820.0
const ALTURA := 282.0

var escolhas: Dictionary


func _ready() -> void:
	size = Vector2(LARGURA, ALTURA)
	montar()


## Sobrescrever nas etapas.
func montar() -> void:
	pass


## Primeiro controle que recebe o foco ao abrir a etapa.
func primeiro_foco() -> Control:
	return null


# ---------- Peças de interface ----------

func janela(posicao: Vector2, tamanho: Vector2, separacao := 8) -> VBoxContainer:
	var painel := PanelContainer.new()
	painel.theme_type_variation = "Janela"
	painel.position = posicao
	painel.custom_minimum_size = tamanho
	painel.size = tamanho
	add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", separacao)
	painel.add_child(coluna)
	return coluna


## Linha com rótulo à esquerda e as opções à direita (quebrando linha se precisar).
func linha(pai: Control, titulo: String) -> HFlowContainer:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	pai.add_child(caixa)
	var r := Label.new()
	r.text = titulo
	r.theme_type_variation = "Sub"
	r.add_theme_font_size_override("font_size", 18)
	r.custom_minimum_size = Vector2(96, 0)
	caixa.add_child(r)
	var opcoes := HFlowContainer.new()
	opcoes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opcoes.add_theme_constant_override("h_separation", 5)
	opcoes.add_theme_constant_override("v_separation", 5)
	caixa.add_child(opcoes)
	return opcoes


## Botões de escolha única. "opcoes" é uma lista de [id, texto].
func botoes(pai: Control, opcoes: Array, atual: String, ao_escolher: Callable, largura := 80) -> Array[Button]:
	var grupo := ButtonGroup.new()
	var lista: Array[Button] = []
	for opcao in opcoes:
		var b := Button.new()
		b.text = opcao[1]
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = opcao[0] == atual
		b.custom_minimum_size = Vector2(largura, 34)
		b.pressed.connect(ao_escolher.bind(opcao[0]))
		pai.add_child(b)
		lista.append(b)
	return lista


## Quadradinhos de cor. "opcoes" é uma lista de [hex, nome da cor].
func amostras(pai: Control, opcoes: Array, atual: String, ao_escolher: Callable) -> void:
	var grupo := ButtonGroup.new()
	for opcao in opcoes:
		var cor := Color(opcao[0])
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = grupo
		b.button_pressed = opcao[0] == atual
		b.custom_minimum_size = Vector2(34, 34)
		b.tooltip_text = opcao[1]
		b.add_theme_stylebox_override("normal", _amostra(cor, Paleta.TINTA))
		b.add_theme_stylebox_override("hover", _amostra(cor, Paleta.AMARELO_ESCURO))
		b.add_theme_stylebox_override("pressed", _amostra(cor, Paleta.AMARELO))
		b.add_theme_stylebox_override("hover_pressed", _amostra(cor, Paleta.AMARELO))
		b.pressed.connect(ao_escolher.bind(opcao[0]))
		pai.add_child(b)


## Botão liga e desliga (óculos, barba).
func alternar(pai: Control, texto: String, ligado: bool, ao_mudar: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.toggle_mode = true
	b.button_pressed = ligado
	b.custom_minimum_size = Vector2(80, 34)
	b.toggled.connect(ao_mudar)
	pai.add_child(b)
	return b


func campo_nome(pai: Control, titulo: String, valor: String, exemplo: String, ao_mudar: Callable) -> LineEdit:
	var caixa := HBoxContainer.new()
	caixa.add_theme_constant_override("separation", 8)
	pai.add_child(caixa)
	var r := Label.new()
	r.text = titulo
	r.theme_type_variation = "Sub"
	r.add_theme_font_size_override("font_size", 18)
	r.custom_minimum_size = Vector2(96, 0)
	caixa.add_child(r)
	var campo := LineEdit.new()
	campo.text = valor
	campo.placeholder_text = exemplo
	campo.max_length = 16
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	campo.text_changed.connect(ao_mudar)
	caixa.add_child(campo)
	return campo


func caixa_dica(pai: Control, texto: String) -> Label:
	var painel := PanelContainer.new()
	painel.theme_type_variation = "Dica"
	pai.add_child(painel)
	var r := Label.new()
	r.text = texto
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	painel.add_child(r)
	return r


func rotulo(pai: Control, texto: String, variacao := "", cor := Color(0, 0, 0, 0)) -> Label:
	var r := Label.new()
	r.text = texto
	if variacao != "":
		r.theme_type_variation = variacao
	if cor.a > 0.0:
		r.add_theme_color_override("font_color", cor)
	pai.add_child(r)
	return r


func _amostra(cor: Color, borda: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = cor
	sb.border_color = borda
	sb.set_border_width_all(3)
	return sb
