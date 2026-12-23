class_name TemaEvolucao
extends RefCounted
## Peças visuais do lote Evolução V1 (assets/art/ui/evolucao_v1). Moldura 9-patch,
## ícones dos oito atributos e o botão "+" dourado. Usado pela distribuição inicial e
## pelo app Evolução. Cores e fonte seguem o Celular V4 (TemaCelularV4, VT323).

const PASTA := "res://assets/art/ui/evolucao_v1/"
const ICONE_DO_ATRIBUTO := {
	"front": "front", "back": "backend", "devops": "devops", "ia": "ia", "qa": "qa",
	"carisma": "carisma", "humor": "humor", "energia": "energia",
}
## Margens 9-patch do catálogo do pacote.
const MARGENS := {
	"moldura_inicial": 20, "grupo_hard": 9, "grupo_pessoal": 9, "linha_atributo": 7,
	"botao_ouro": 7, "botao_ouro_hover": 7, "botao_ouro_pressed": 7, "botao_neutro": 7,
	"botao_desabilitado": 7, "trilho_xp": 6,
}
const AVISO := "Pontos atribuídos são permanentes. Na vida de dev, nem tudo tem Ctrl+Z."


static func icone(nome: String) -> Texture2D:
	var caminho := PASTA + "icones/" + nome + ".png"
	return load(caminho) if ResourceLoader.exists(caminho) else null


static func icone_atributo(id: String) -> Texture2D:
	return icone(str(ICONE_DO_ATRIBUTO.get(id, "aviso")))


## StyleBoxTexture com as margens do catálogo; o centro estica, a borda fica inteira.
static func caixa(componente: String, conteudo := -1) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(PASTA + "componentes/" + componente + ".png")
	var m := int(MARGENS.get(componente, 6))
	sb.texture_margin_left = m
	sb.texture_margin_top = m
	sb.texture_margin_right = m
	sb.texture_margin_bottom = m
	var c := m if conteudo < 0 else conteudo
	sb.content_margin_left = c
	sb.content_margin_right = c
	sb.content_margin_top = maxi(2, c - 4)
	sb.content_margin_bottom = maxi(2, c - 4)
	return sb


## Botão "+" (alvo mínimo 28×26). Desabilitado fica cinza; nunca existe botão "−".
static func aplicar_mais(b: Button) -> void:
	b.text = ""
	b.icon = icone("mais")
	b.expand_icon = true
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("icon_max_width", 18)
	b.custom_minimum_size = Vector2(30, 26)
	b.add_theme_stylebox_override("normal", caixa("botao_ouro", 4))
	b.add_theme_stylebox_override("hover", caixa("botao_ouro_hover", 4))
	b.add_theme_stylebox_override("pressed", caixa("botao_ouro_pressed", 4))
	b.add_theme_stylebox_override("disabled", caixa("botao_desabilitado", 4))
	var foco := TemaCelularV4.caixa(Color(0, 0, 0, 0), TemaCelularV4.AZUL, 2, 4)
	b.add_theme_stylebox_override("focus", foco)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_disabled_color", Color("#7E7E8E"))


## Botão principal dourado (Começar carreira) ou neutro, com estados reais.
static func aplicar_botao(b: Button, primario: bool) -> void:
	b.add_theme_stylebox_override("normal", caixa("botao_ouro" if primario else "botao_neutro", 8))
	b.add_theme_stylebox_override("hover", caixa("botao_ouro_hover" if primario else "botao_neutro", 8))
	b.add_theme_stylebox_override("pressed", caixa("botao_ouro_pressed" if primario else "botao_neutro", 8))
	b.add_theme_stylebox_override("disabled", caixa("botao_desabilitado", 8))
	b.add_theme_stylebox_override("focus", TemaCelularV4.caixa(Color(0, 0, 0, 0), TemaCelularV4.AZUL, 2, 4))
	var texto := TemaCelularV4.FUNDO if primario else TemaCelularV4.CREME
	for chave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(chave, texto)
	b.add_theme_color_override("font_disabled_color", Color("#9A9AA8"))


static func rotulo(texto: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l
