class_name TemaNovoJogoV2
extends RefCounted
## Tema local do fluxo Novo Jogo. Não substitui o tema global do jogo.

const TINTA := Color("21132e")
const CREME := Color("f6e7c1")
const OURO := Color("ffd05a")


static func aplicar(raiz: Control) -> void:
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tema := Theme.new()
	var fonte: Font = load("res://assets/fonts/VT323-Regular.ttf")
	var titulo: Font = load("res://assets/fonts/PressStart2P-Regular.ttf")
	tema.default_font = fonte
	tema.default_font_size = 20
	tema.set_font("font", "Label", fonte)
	tema.set_color("font_color", "Label", CREME)
	tema.set_type_variation("Titulo", "Label")
	tema.set_font("font", "Titulo", titulo)
	tema.set_font_size("font_size", "Titulo", 10)
	tema.set_color("font_color", "Titulo", OURO)
	tema.set_type_variation("Sub", "Label")
	tema.set_font_size("font_size", "Sub", 16)
	tema.set_color("font_color", "Sub", Color("e1d4f9"))

	_botao(tema, "Button", "botao_normal", "botao_selecionado", "botao_desabilitado")
	tema.set_type_variation("Primario", "Button")
	_botao(tema, "Primario", "botao_selecionado", "botao_selecionado", "botao_desabilitado")
	tema.set_font_size("font_size", "Primario", 21)
	tema.set_type_variation("Aba", "Button")
	_botao(tema, "Aba", "botao_normal", "botao_selecionado", "botao_desabilitado")
	tema.set_type_variation("Cartao", "Button")
	_botao(tema, "Cartao", "cartao", "cartao", "botao_desabilitado")
	var cartao_sel := StyleBoxFlat.new()
	cartao_sel.bg_color = Color("2a1848")
	cartao_sel.border_color = OURO
	cartao_sel.set_border_width_all(3)
	cartao_sel.set_content_margin_all(6)
	tema.set_stylebox("pressed", "Cartao", cartao_sel)
	tema.set_stylebox("hover_pressed", "Cartao", cartao_sel)
	for estado in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		tema.set_color(estado, "Cartao", CREME)
	var foco_cartao := StyleBoxFlat.new()
	foco_cartao.draw_center = false
	foco_cartao.border_color = Color("7cc4f0")
	foco_cartao.set_border_width_all(2)
	foco_cartao.set_expand_margin_all(3)
	tema.set_stylebox("focus", "Cartao", foco_cartao)
	tema.set_type_variation("EtapaFeita", "Button")
	_botao(tema, "EtapaFeita", "etapa_concluida", "etapa_concluida", "botao_desabilitado")
	_fonte_etapa(tema, "EtapaFeita", CREME)
	tema.set_type_variation("EtapaAtual", "Button")
	_botao(tema, "EtapaAtual", "botao_selecionado", "botao_selecionado", "botao_desabilitado")
	tema.set_type_variation("EtapaPendente", "Button")
	_botao(tema, "EtapaPendente", "etapa_pendente", "etapa_pendente", "botao_desabilitado")
	_fonte_etapa(tema, "EtapaPendente", CREME)

	tema.set_type_variation("Janela", "PanelContainer")
	tema.set_stylebox("panel", "Janela", nine("painel"))
	tema.set_type_variation("Dica", "PanelContainer")
	tema.set_stylebox("panel", "Dica", nine("painel"))
	tema.set_type_variation("Chip", "PanelContainer")
	tema.set_stylebox("panel", "Chip", nine("cartao"))

	tema.set_stylebox("normal", "LineEdit", nine("campo"))
	tema.set_stylebox("focus", "LineEdit", nine("campo"))
	tema.set_stylebox("read_only", "LineEdit", nine("campo"))
	tema.set_color("font_color", "LineEdit", TINTA)
	tema.set_color("font_placeholder_color", "LineEdit", Color("6a5a78"))
	tema.set_color("caret_color", "LineEdit", TINTA)
	tema.set_type_variation("CampoErro", "LineEdit")
	tema.set_stylebox("normal", "CampoErro", nine("campo_erro"))
	tema.set_stylebox("focus", "CampoErro", nine("campo_erro"))
	tema.set_color("font_color", "CampoErro", TINTA)

	var fundo_barra := StyleBoxFlat.new()
	fundo_barra.bg_color = Color("1a1230")
	fundo_barra.set_corner_radius_all(2)
	tema.set_stylebox("background", "ProgressBar", fundo_barra)
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color("5ee0a0")
	tema.set_stylebox("fill", "ProgressBar", cheio)
	raiz.theme = tema


static func nine(nome: String) -> StyleBoxTexture:
	var estilo := CatalogoNovoJogoV2.estilo_ui(nome)
	var caixa := StyleBoxTexture.new()
	var relativo := str(estilo.get("path", "ui/%s.png" % nome))
	caixa.texture = CatalogoNovoJogoV2.textura(relativo)
	var margens: Array = estilo.get("ninepatch", [8, 8, 8, 8])
	caixa.texture_margin_left = float(margens[0])
	caixa.texture_margin_top = float(margens[1])
	caixa.texture_margin_right = float(margens[2])
	caixa.texture_margin_bottom = float(margens[3])
	var conteudo: Array = estilo.get("content_margin", [7, 4, 7, 4])
	caixa.content_margin_left = float(conteudo[0]) + 4.0
	caixa.content_margin_top = float(conteudo[1]) + 2.0
	caixa.content_margin_right = float(conteudo[2]) + 4.0
	caixa.content_margin_bottom = float(conteudo[3]) + 2.0
	return caixa


static func marcar_erro(campo: LineEdit, erro: bool) -> void:
	campo.theme_type_variation = "CampoErro" if erro else ""


static func marcar_erro_botao(botao: Button, erro: bool) -> void:
	if botao == null:
		return
	if not erro:
		botao.remove_theme_stylebox_override("normal")
		botao.remove_theme_stylebox_override("hover")
		botao.remove_theme_stylebox_override("pressed")
		botao.remove_theme_stylebox_override("hover_pressed")
		return
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = Color("2a1848")
	caixa.border_color = Paleta.ROSA
	caixa.set_border_width_all(3)
	caixa.set_content_margin_all(6)
	botao.add_theme_stylebox_override("normal", caixa)
	botao.add_theme_stylebox_override("hover", caixa)
	botao.add_theme_stylebox_override("pressed", caixa)
	botao.add_theme_stylebox_override("hover_pressed", caixa)


static func _botao(tema: Theme, tipo: String, normal: String, selecionado: String, desabilitado: String) -> void:
	tema.set_stylebox("normal", tipo, nine(normal))
	tema.set_stylebox("hover", tipo, nine(selecionado))
	tema.set_stylebox("pressed", tipo, nine(selecionado))
	tema.set_stylebox("hover_pressed", tipo, nine(selecionado))
	tema.set_stylebox("disabled", tipo, nine(desabilitado))
	var foco := StyleBoxFlat.new()
	foco.draw_center = false
	foco.border_color = Color("7cc4f0")
	foco.set_border_width_all(2)
	foco.set_expand_margin_all(2)
	tema.set_stylebox("focus", tipo, foco)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		tema.set_color(estado, tipo, TINTA)
	tema.set_color("font_disabled_color", tipo, Color("6a6a7a"))


static func _fonte_etapa(tema: Theme, tipo: String, cor: Color) -> void:
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		tema.set_color(estado, tipo, cor)
