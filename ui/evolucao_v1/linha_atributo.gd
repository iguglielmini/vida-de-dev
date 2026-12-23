class_name LinhaAtributo
extends PanelContainer
## Uma linha de atributo: ícone, nome, valor "n/100" e botão "+". Não existe "−".
## Só mostra e pede: o "+" emite `pedir(id)`; quem confirma e grava é o domínio.

signal pedir(id: String)

var id := ""
var _valor: Label
var _mais: Button
var _icone: TextureRect


func _init(atributo: String, altura: float) -> void:
	id = atributo
	name = "Linha_" + atributo
	custom_minimum_size = Vector2(0, altura)
	add_theme_stylebox_override("panel", TemaEvolucao.caixa("linha_atributo", 6))
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
	add_child(linha)
	_icone = TextureRect.new()
	_icone.name = "Icone"
	_icone.texture = TemaEvolucao.icone_atributo(atributo)
	_icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icone.custom_minimum_size = Vector2(24, 24)
	_icone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linha.add_child(_icone)
	var nome := TemaEvolucao.rotulo(str(Progressao.NOMES.get(atributo, atributo)), 18, TemaCelularV4.CREME)
	nome.name = "Nome"
	nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nome.clip_text = true
	linha.add_child(nome)
	_valor = TemaEvolucao.rotulo("1/100", 18, TemaCelularV4.CREME)
	_valor.name = "Valor"
	_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	# Largura do maior valor possível ("100/100") medida, não estimada: não pula ao mudar.
	_valor.custom_minimum_size = Vector2(56, 0)
	linha.add_child(_valor)
	_mais = Button.new()
	_mais.name = "Mais"
	_mais.tooltip_text = "Atribuir 1 ponto em " + str(Progressao.NOMES.get(atributo, atributo))
	TemaEvolucao.aplicar_mais(_mais)
	_mais.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_mais.pressed.connect(func() -> void: pedir.emit(id))
	linha.add_child(_mais)


func _ready() -> void:
	var fonte: Font = _valor.get_theme_font("font")
	if fonte:
		var largura := fonte.get_string_size("100/100", HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		_valor.custom_minimum_size.x = ceilf(largura) + 2


## Valor atual e se o "+" pode ser usado agora (regra do domínio, nunca da tela).
func atualizar(valor: int, ativo: bool, esmaecido := false) -> void:
	_valor.text = "%d/%d" % [valor, Progressao.MAX_ATRIBUTO]
	_mais.disabled = not ativo
	# O "+" do pacote é escuro para o fundo dourado; desabilitado, vira "+" cinza em texto
	# para continuar visível sobre o botão cinza (como na referência).
	_mais.icon = TemaEvolucao.icone("mais") if ativo else null
	_mais.text = "" if ativo else "+"
	_mais.focus_mode = Control.FOCUS_ALL if ativo else Control.FOCUS_NONE
	modulate = Color(1, 1, 1, 0.55) if esmaecido else Color.WHITE


func botao() -> Button:
	return _mais


func texto_valor() -> String:
	return _valor.text
