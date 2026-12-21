class_name TemaCelularV4
extends RefCounted
## Estilos nativos do Godot. Fonte aprovada é injetada pelo jogo.
const CREME := Color("#F4E4BE")
const OURO := Color("#F8BC45")
const LILAS := Color("#B48BE5")
const AZUL := Color("#71C9FF")
const VERDE := Color("#63E4A8")
const CORAL := Color("#F27F99")
const FUNDO := Color("#0C1426")
const CARD := Color("#172442")

static func caixa(fill: Color, stroke: Color, width: int = 1, corner: int = 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(width)
	s.border_color = stroke
	s.set_corner_radius_all(corner)
	s.corner_detail = 1
	s.anti_aliasing = false
	s.content_margin_left = 5
	s.content_margin_right = 5
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s

static func aplicar(botao: Button, selected: bool = false, primary: bool = false) -> void:
	var gold := selected or primary
	var normal := caixa(OURO if gold else CARD, OURO if gold else LILAS, 2 if gold else 1)
	botao.add_theme_stylebox_override("normal", normal)
	botao.add_theme_stylebox_override("hover", caixa(OURO.lightened(0.13) if gold else CARD.lightened(0.09), OURO, 2))
	botao.add_theme_stylebox_override("pressed", caixa(OURO.darkened(0.15) if gold else CARD.darkened(0.15), OURO, 2))
	botao.add_theme_stylebox_override("disabled", caixa(FUNDO.darkened(0.05), Color("#4A5060")))
	var focus := caixa(Color(0,0,0,0), AZUL, 2)
	botao.add_theme_stylebox_override("focus", focus)
	var text := FUNDO if gold else CREME
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		botao.add_theme_color_override(key, text)
	botao.add_theme_color_override("font_disabled_color", Color("#818595"))

static func criar(fonte: Font = null) -> Theme:
	var theme := Theme.new()
	if fonte != null:
		theme.default_font = fonte
	theme.default_font_size = 13
	theme.set_color("font_color","Label",CREME)
	theme.set_color("font_color","LineEdit",CREME)
	theme.set_color("font_placeholder_color","LineEdit",Color("#C3BBD0"))
	theme.set_stylebox("normal","LineEdit",caixa(FUNDO,LILAS))
	theme.set_stylebox("focus","LineEdit",caixa(FUNDO,AZUL,2))
	theme.set_stylebox("scroll","VScrollBar",caixa(FUNDO,Color("#57476F"),1,3))
	theme.set_stylebox("grabber","VScrollBar",caixa(LILAS,LILAS,1,3))
	theme.set_stylebox("grabber_highlight","VScrollBar",caixa(OURO,OURO,1,3))
	theme.set_stylebox("grabber_pressed","VScrollBar",caixa(OURO.darkened(0.15),OURO,1,3))
	theme.set_stylebox("panel","PopupPanel",caixa(CARD,LILAS,2))
	return theme
