extends Node
## Monta o tema visual (fontes pixeladas, botões, janelas) e aplica no jogo inteiro.
## Variações para usar no Inspector em "Theme Type Variation":
##   Janela (PanelContainer), Chip (PanelContainer), ItemMenu (Button),
##   Titulo (Label), Sub (Label), Terminal (Label)

# load() em vez de preload(): o preload falha na primeira importação do projeto,
# quando o autoload é criado antes das fontes serem importadas.
const CAMINHO_FONTE_TEXTO := "res://assets/fonts/VT323-Regular.ttf"
const CAMINHO_FONTE_TITULO := "res://assets/fonts/PressStart2P-Regular.ttf"

var FONTE_TEXTO: FontFile
var FONTE_TITULO: FontFile
var tema: Theme


func _ready() -> void:
	FONTE_TEXTO = load(CAMINHO_FONTE_TEXTO)
	FONTE_TITULO = load(CAMINHO_FONTE_TITULO)
	for fonte in [FONTE_TEXTO, FONTE_TITULO]:
		_pixelar(fonte)
	tema = criar_tema()
	get_tree().root.theme = tema


func _pixelar(fonte: FontFile) -> void:
	fonte.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	fonte.hinting = TextServer.HINTING_NONE
	fonte.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED


func criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font = FONTE_TEXTO
	t.default_font_size = 20

	# Rótulos
	t.set_color("font_color", "Label", Paleta.PAPEL)
	t.set_type_variation("Titulo", "Label")
	t.set_font("font", "Titulo", FONTE_TITULO)
	t.set_font_size("font_size", "Titulo", 10)
	t.set_color("font_color", "Titulo", Paleta.AMARELO)
	t.set_type_variation("Sub", "Label")
	t.set_font_size("font_size", "Sub", 16)
	t.set_color("font_color", "Sub", Paleta.CINZA_CLARO)
	t.set_type_variation("Terminal", "Label")
	t.set_font_size("font_size", "Terminal", 22)

	# Botões
	t.set_stylebox("normal", "Button", _caixa(Paleta.PAPEL, Paleta.TINTA))
	t.set_stylebox("hover", "Button", _caixa(Paleta.AMARELO, Paleta.TINTA))
	t.set_stylebox("pressed", "Button", _caixa(Paleta.AMARELO_ESCURO, Paleta.TINTA))
	t.set_stylebox("hover_pressed", "Button", _caixa(Paleta.AMARELO_ESCURO, Paleta.TINTA))
	t.set_stylebox("disabled", "Button", _caixa(Paleta.DESATIVADO, Paleta.TINTA))
	t.set_stylebox("focus", "Button", _foco())
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		t.set_color(estado, "Button", Paleta.TINTA)
	t.set_color("font_disabled_color", "Button", Paleta.TEXTO_DESATIVADO)

	# Item do menu principal: texto solto, amarelo quando selecionado
	t.set_type_variation("ItemMenu", "Button")
	for estado in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		t.set_stylebox(estado, "ItemMenu", StyleBoxEmpty.new())
	t.set_stylebox("focus", "ItemMenu", StyleBoxEmpty.new())
	t.set_font_size("font_size", "ItemMenu", 26)
	t.set_color("font_color", "ItemMenu", Paleta.PAPEL)
	for estado in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		t.set_color(estado, "ItemMenu", Paleta.AMARELO)

	# Janelas e chips
	t.set_type_variation("Janela", "PanelContainer")
	var janela := _caixa(Paleta.AZUL_NOITE, Paleta.PAPEL, 4, 12)
	t.set_stylebox("panel", "Janela", janela)
	t.set_type_variation("Chip", "PanelContainer")
	var chip := _caixa(Color(Paleta.TINTA, 0.85), Paleta.PAPEL, 2, 6)
	chip.border_width_bottom = 2
	t.set_stylebox("panel", "Chip", chip)

	# Barras (energia, progresso)
	var fundo_barra := _caixa(Paleta.TINTA, Paleta.PAPEL, 2, 0)
	fundo_barra.border_width_bottom = 2
	t.set_stylebox("background", "ProgressBar", fundo_barra)
	var preenchimento := StyleBoxFlat.new()
	preenchimento.bg_color = Paleta.VERDE
	t.set_stylebox("fill", "ProgressBar", preenchimento)
	# Botão principal (avançar, confirmar): amarelo
	t.set_type_variation("Primario", "Button")
	t.set_stylebox("normal", "Primario", _caixa(Paleta.AMARELO, Paleta.TINTA, 2, 6))
	t.set_stylebox("hover", "Primario", _caixa(Paleta.AMARELO_ESCURO, Paleta.TINTA, 2, 6))
	t.set_stylebox("pressed", "Primario", _caixa(Paleta.AMARELO_ESCURO, Paleta.TINTA, 2, 6))
	t.set_font_size("font_size", "Primario", 21)

	# Cartão escolhível (origem): janela azul que acende a borda quando escolhida
	t.set_type_variation("Cartao", "Button")
	t.set_stylebox("normal", "Cartao", _caixa(Paleta.AZUL_NOITE, Paleta.PAPEL, 4, 12))
	t.set_stylebox("hover", "Cartao", _caixa(Paleta.AZUL_NOITE, Paleta.AMARELO_ESCURO, 4, 12))
	t.set_stylebox("pressed", "Cartao", _caixa(Paleta.AZUL_NOITE, Paleta.AMARELO, 4, 12))
	t.set_stylebox("hover_pressed", "Cartao", _caixa(Paleta.AZUL_NOITE, Paleta.AMARELO, 4, 12))

	# Campo de texto (nomes)
	var campo := _caixa(Color("14213d"), Paleta.PAPEL, 2, 4)
	t.set_stylebox("normal", "LineEdit", campo)
	var campo_foco := _caixa(Color("14213d"), Paleta.AZUL_FOCO, 2, 4)
	t.set_stylebox("focus", "LineEdit", campo_foco)
	t.set_color("font_color", "LineEdit", Paleta.PAPEL)
	t.set_color("font_placeholder_color", "LineEdit", Paleta.LILAS)
	t.set_color("caret_color", "LineEdit", Paleta.AMARELO)

	# Caixa de dica (texto explicativo dentro das janelas)
	t.set_type_variation("Dica", "PanelContainer")
	var dica := _caixa(Color("14213d"), Paleta.AZUL_FOCO, 2, 6)
	dica.border_width_bottom = 2
	t.set_stylebox("panel", "Dica", dica)

	# Controles deslizantes (volume)
	var trilho := _caixa(Paleta.TINTA, Paleta.PAPEL, 2, 0)
	trilho.border_width_bottom = 2
	trilho.content_margin_top = 4
	trilho.content_margin_bottom = 4
	t.set_stylebox("slider", "HSlider", trilho)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Paleta.VERDE
	t.set_stylebox("grabber_area", "HSlider", cheio)
	var cheio_foco := StyleBoxFlat.new()
	cheio_foco.bg_color = Paleta.AMARELO
	t.set_stylebox("grabber_area_highlight", "HSlider", cheio_foco)
	t.set_stylebox("focus", "HSlider", _foco())
	return t


## Caixa no estilo dos protótipos: borda de tinta e base mais grossa, que imita a sombra.
func _caixa(fundo: Color, borda: Color, largura := 2, margem := 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fundo
	sb.border_color = borda
	sb.set_border_width_all(largura)
	sb.border_width_bottom = largura + 2
	sb.content_margin_left = margem + 4
	sb.content_margin_right = margem + 4
	sb.content_margin_top = margem - 2 if margem > 2 else margem
	sb.content_margin_bottom = margem
	return sb


func _foco() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Paleta.AZUL_FOCO
	sb.set_border_width_all(3)
	sb.set_expand_margin_all(3)
	return sb
