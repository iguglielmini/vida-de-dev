class_name TemaHudV1
extends RefCounted
## Estilos da HUD e do modal de pausa. Cores alinhadas ao celular V4.

const CREME := Color("#F4E4BE")
const OURO := Color("#F8BC45")
const LILAS := Color("#B48BE5")
const AZUL := Color("#71C9FF")
const VERDE := Color("#63E4A8")
const CORAL := Color("#F27F99")
const FUNDO := Color("#0C1426")
const CARD := Color("#172442")
const HUMOR := Color("#71C9FF")
const ESTRESSE := Color("#E0475A")

const ICONE_SOL := "res://assets/art/ui/hud_v1/icones/sol.png"
const ICONE_LUA := "res://assets/art/ui/hud_v1/icones/lua.png"
const ICONE_PAUSA := "res://assets/art/ui/hud_v1/icones/pausa.png"
const ICONE_NORMAL := "res://assets/art/ui/hud_v1/icones/normal.png"
const ICONE_RAPIDO := "res://assets/art/ui/hud_v1/icones/rapido.png"
const ICONE_MUITO_RAPIDO := "res://assets/art/ui/hud_v1/icones/muito_rapido.png"
const ICONE_CONTINUAR := "res://assets/art/ui/hud_v1/icones/continuar.png"
const ICONE_OPCOES := "res://assets/art/ui/hud_v1/icones/opcoes.png"
const ICONE_SALVAR := "res://assets/art/ui/hud_v1/icones/salvar.png"
const ICONE_ENERGIA := "res://assets/art/ui/evolucao_v1/icones/energia.png"
const ICONE_HUMOR := "res://assets/art/ui/evolucao_v1/icones/humor.png"
const ICONE_ESTRESSE := "res://assets/art/ui/hud_v1/icones/estresse.png"
const PAINEL := "res://assets/art/ui/celular_v4/componentes/painel.png"


static func caixa(fill: Color, stroke: Color, width: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(width)
	s.border_color = stroke
	s.set_corner_radius_all(0)
	s.corner_detail = 1
	s.anti_aliasing = false
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s


static func painel() -> StyleBox:
	if ResourceLoader.exists(PAINEL):
		var tex: Texture2D = load(PAINEL)
		var s := StyleBoxTexture.new()
		s.texture = tex
		s.texture_margin_left = 18
		s.texture_margin_right = 18
		s.texture_margin_top = 16
		s.texture_margin_bottom = 16
		s.content_margin_left = 16
		s.content_margin_right = 16
		s.content_margin_top = 12
		s.content_margin_bottom = 12
		return s
	return caixa(FUNDO, LILAS, 2)


static func aplicar_botao(botao: Button, ativo: bool = false, primario: bool = false) -> void:
	var ouro := ativo or primario
	botao.add_theme_stylebox_override("normal", caixa(OURO if ouro else CARD, OURO if ouro else LILAS, 2))
	botao.add_theme_stylebox_override("hover", caixa(OURO.lightened(0.12) if ouro else CARD.lightened(0.08), OURO, 2))
	botao.add_theme_stylebox_override("pressed", caixa(OURO.darkened(0.16) if ouro else CARD.darkened(0.16), OURO, 2))
	botao.add_theme_stylebox_override("disabled", caixa(FUNDO, Color("#4A5060"), 2))
	botao.add_theme_stylebox_override("focus", caixa(Color(0, 0, 0, 0), AZUL, 2))
	var texto := FUNDO if ouro else CREME
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		botao.add_theme_color_override(chave, texto)
	botao.add_theme_color_override("font_disabled_color", Color("#818595"))
	botao.focus_mode = Control.FOCUS_ALL
	botao.clip_text = false


static func barra(preenchimento: Color) -> void:
	pass


static func aplicar_barra(barra_no: ProgressBar, preenchimento: Color) -> void:
	var fundo := caixa(FUNDO, LILAS, 1)
	fundo.content_margin_left = 1
	fundo.content_margin_right = 1
	fundo.content_margin_top = 1
	fundo.content_margin_bottom = 1
	var frente := caixa(preenchimento, preenchimento, 0)
	frente.content_margin_left = 0
	frente.content_margin_right = 0
	frente.content_margin_top = 0
	frente.content_margin_bottom = 0
	barra_no.add_theme_stylebox_override("background", fundo)
	barra_no.add_theme_stylebox_override("fill", frente)
	barra_no.show_percentage = false
	barra_no.max_value = 100.0


static func icone(caminho: String) -> Texture2D:
	if ResourceLoader.exists(caminho):
		return load(caminho)
	return null


# ---------- HUD V1.1 (redesign 2026-12-24): painéis leves, sem moldura do celular ----------
# Fundo azul-escuro, borda roxa de 1 px e cantos de 2 px. Nada de 9-patch do painel do celular.

const ICONE_CELULAR := "res://assets/art/ui/hud_v1/icones/celular.png"
const ICONE_TRABALHAR := "res://assets/art/ui/hud_v1/icones/trabalhar.png"
const BORDA := Color(0.706, 0.545, 0.898, 0.75)  # LILAS a 75%: roxo discreto sobre o cenário
const FUNDO_HUD := Color(0.047, 0.078, 0.149, 0.9)
const TRILHO := Color("#26304A")


static func caixa_leve(fill: Color, stroke: Color, width: int = 1, mx := 6, my := 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.set_border_width_all(width)
	s.border_color = stroke
	s.set_corner_radius_all(2)
	s.corner_detail = 1
	s.anti_aliasing = false
	s.content_margin_left = mx
	s.content_margin_right = mx
	s.content_margin_top = my
	s.content_margin_bottom = my
	return s


## Painel do relógio e dos indicadores.
static func painel_hud() -> StyleBox:
	return caixa_leve(FUNDO_HUD, BORDA, 1, 6, 4)


## Controle de tempo: só o selecionado fica dourado; os outros são contorno discreto.
static func aplicar_botao_tempo(botao: Button, ativo: bool) -> void:
	var normal := caixa_leve(OURO if ativo else Color(CARD, 0.55), OURO if ativo else Color(BORDA, 0.55), 1, 4, 2)
	botao.add_theme_stylebox_override("normal", normal)
	botao.add_theme_stylebox_override("hover", caixa_leve(OURO.lightened(0.1) if ativo else Color(CARD, 0.9), OURO if ativo else LILAS, 1, 4, 2))
	botao.add_theme_stylebox_override("pressed", caixa_leve(OURO.darkened(0.15), OURO, 1, 4, 2))
	botao.add_theme_stylebox_override("disabled", caixa_leve(Color(FUNDO, 0.6), Color("#3A4058"), 1, 4, 2))
	botao.add_theme_stylebox_override("focus", caixa_leve(Color(0, 0, 0, 0), AZUL, 1, 4, 2))
	botao.add_theme_color_override("icon_normal_color", FUNDO if ativo else CREME)
	botao.add_theme_color_override("icon_hover_color", FUNDO if ativo else Color.WHITE)
	botao.add_theme_color_override("icon_pressed_color", FUNDO)
	botao.add_theme_color_override("icon_focus_color", FUNDO if ativo else CREME)
	botao.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.3))
	botao.focus_mode = Control.FOCUS_ALL


## Botões do rodapé (Celular, Dormir, Trabalhar): 30 px, ícone 16 px, borda fina.
static func aplicar_botao_rodape(botao: Button, icone_caminho: String) -> void:
	botao.icon = icone(icone_caminho)
	botao.expand_icon = false
	botao.add_theme_constant_override("h_separation", 6)
	botao.add_theme_font_size_override("font_size", 17)
	botao.custom_minimum_size = Vector2(maxf(botao.custom_minimum_size.x, 84), 30)
	botao.add_theme_stylebox_override("normal", caixa_leve(FUNDO_HUD, BORDA, 1, 10, 3))
	botao.add_theme_stylebox_override("hover", caixa_leve(Color(CARD, 0.95), OURO, 1, 10, 3))
	botao.add_theme_stylebox_override("pressed", caixa_leve(CARD.darkened(0.2), OURO, 1, 10, 3))
	botao.add_theme_stylebox_override("disabled", caixa_leve(Color(FUNDO, 0.7), Color("#3A4058"), 1, 10, 3))
	botao.add_theme_stylebox_override("focus", caixa_leve(Color(0, 0, 0, 0), AZUL, 1, 10, 3))
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		botao.add_theme_color_override(chave, CREME)
	botao.add_theme_color_override("font_disabled_color", Color("#818595"))
	botao.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, 0.35))
	botao.focus_mode = Control.FOCUS_ALL
	botao.clip_text = false


## Minibarra de 4 px: trilho escuro e preenchimento na cor do medidor, sem contorno.
static func aplicar_minibarra(barra_no: ProgressBar, preenchimento: Color) -> void:
	var fundo := caixa_leve(TRILHO, TRILHO, 0, 0, 0)
	var frente := caixa_leve(preenchimento, preenchimento, 0, 0, 0)
	fundo.set_corner_radius_all(0)
	frente.set_corner_radius_all(0)
	barra_no.add_theme_stylebox_override("background", fundo)
	barra_no.add_theme_stylebox_override("fill", frente)
	barra_no.show_percentage = false
	barra_no.min_value = 0.0
	barra_no.max_value = 100.0
