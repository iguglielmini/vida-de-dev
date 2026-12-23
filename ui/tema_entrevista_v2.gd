class_name TemaEntrevistaV2
extends RefCounted
## Peças visuais da Entrevista V2 (ADR 0023): layout em dados, 9-patch do pacote,
## cenários em "cover" e tema local. Não substitui o tema global do jogo.
##
## Os retângulos vêm de assets/art/ui/entrevista_v2/layout.json (pixels lógicos do
## palco 844×390). Os cenários são pinturas grandes (1536×1024): reduzidos uma vez,
## com filtro de qualidade, para o tamanho exato do quadro e desenhados 1:1 em
## Nearest. Assim o "cover" não distorce e não serrilha.

const PASTA := "res://assets/art/ui/entrevista_v2/"
const LAYOUT := PASTA + "layout.json"
const CATALOGO_UI := PASTA + "catalogo_ui.json"
const NOTEBOOK := PASTA + "ui/notebook.png"
const CENARIOS := {"escritorio": PASTA + "cenarios/escritorio.png", "quitinete": PASTA + "cenarios/quitinete.png"}
## Abertura da tela do notebook.png (medida no PNG): o fundo escuro fica atrás dela.
const TELA := Rect2(30, 20, 784, 346)

const FONTE_TITULO := 18
const FONTE_TEXTO := 16
const FONTE_ROTULO := 14
const FONTE_MINIMA := 13

static var _layout: Dictionary = {}
static var _catalogo: Dictionary = {}
static var _cenarios: Dictionary = {}


static func _json(caminho: String) -> Dictionary:
	var recurso = load(caminho) if ResourceLoader.exists(caminho) else null
	var lido = recurso.data if recurso is JSON else (JSON.parse_string(FileAccess.get_file_as_string(caminho)) if FileAccess.file_exists(caminho) else null)
	if lido is Dictionary:
		return lido
	push_error("Entrevista V2: arquivo ilegível %s" % caminho)
	return {}


static func layout() -> Dictionary:
	if _layout.is_empty():
		_layout = _json(LAYOUT)
	return _layout


static func catalogo() -> Dictionary:
	if _catalogo.is_empty():
		_catalogo = _json(CATALOGO_UI)
	return _catalogo


## Retângulo absoluto no palco. fase: "comum", "introducao", "conversa", "encerramento".
static func rect(fase: String, nome: String) -> Rect2:
	var v = layout().get(fase, {}).get(nome, null)
	if not (v is Array) or v.size() != 4:
		push_error("Entrevista V2: retângulo ausente %s/%s" % [fase, nome])
		return Rect2()
	return Rect2(float(v[0]), float(v[1]), float(v[2]), float(v[3]))


static func valor(fase: String, nome: String, padrao: float) -> float:
	return float(layout().get(fase, {}).get(nome, padrao))


static func textura(nome: String) -> Texture2D:
	var item: Dictionary = catalogo().get(nome, {})
	var caminho := "res://" + str(item.get("arquivo", "assets/art/ui/entrevista_v2/ui/%s.png" % nome))
	return load(caminho) as Texture2D


## 9-patch do pacote. conteudo: [esquerda, cima, direita, baixo] em pixels lógicos.
static func nine(nome: String, conteudo: Array = [8, 4, 8, 4]) -> StyleBoxTexture:
	var item: Dictionary = catalogo().get(nome, {})
	var margens: Array = item.get("margens_9patch", [6, 6, 6, 6])
	var caixa := StyleBoxTexture.new()
	caixa.texture = textura(nome)
	caixa.texture_margin_left = float(margens[0])
	caixa.texture_margin_top = float(margens[1])
	caixa.texture_margin_right = float(margens[2])
	caixa.texture_margin_bottom = float(margens[3])
	caixa.content_margin_left = float(conteudo[0])
	caixa.content_margin_top = float(conteudo[1])
	caixa.content_margin_right = float(conteudo[2])
	caixa.content_margin_bottom = float(conteudo[3])
	return caixa


## Cover central: escala única que cobre o destino, e deslocamento do recorte.
static func cover(origem: Vector2, destino: Vector2) -> Dictionary:
	var escala := maxf(destino.x / origem.x, destino.y / origem.y)
	var coberto := (origem * escala).ceil()
	return {"escala": escala, "tamanho": coberto, "deslocamento": ((coberto - destino) / 2.0).floor()}


## Cenário já recortado no tamanho do quadro (cache por cenário e tamanho).
static func cenario(nome: String, tamanho: Vector2) -> Texture2D:
	var chave := "%s|%dx%d" % [nome, int(tamanho.x), int(tamanho.y)]
	if _cenarios.has(chave):
		return _cenarios[chave]
	var tex := load(str(CENARIOS.get(nome, ""))) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var c := cover(Vector2(img.get_size()), tamanho)
	var coberto: Vector2 = c["tamanho"]
	img.resize(int(coberto.x), int(coberto.y), Image.INTERPOLATE_LANCZOS)
	var d: Vector2 = c["deslocamento"]
	var recorte := img.get_region(Rect2i(int(d.x), int(d.y), int(tamanho.x), int(tamanho.y)))
	var resultado := ImageTexture.create_from_image(recorte)
	_cenarios[chave] = resultado
	return resultado


## Placa vazia do escritório dentro do quadro, ou Rect2() se o cover a recortar.
static func placa(tamanho: Vector2) -> Rect2:
	var uv = layout().get("renderizacao", {}).get("placa_uv", [0.20, 0.11, 0.32, 0.20])
	var tex := load(str(CENARIOS["escritorio"])) as Texture2D
	var origem := Vector2(tex.get_size()) if tex else Vector2(1536, 1024)
	var c := cover(origem, tamanho)
	var coberto: Vector2 = c["tamanho"]
	var r := Rect2(Vector2(float(uv[0]), float(uv[1])) * coberto, Vector2(float(uv[2]), float(uv[3])) * coberto)
	r.position -= c["deslocamento"]
	r = Rect2(r.position.round(), r.size.round())
	if not Rect2(Vector2.ZERO, tamanho).encloses(r):
		return Rect2()
	return r


static func aplicar(raiz: Control) -> void:
	raiz.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var tema := Theme.new()
	var fonte: Font = load(UiTheme.CAMINHO_FONTE_TEXTO)
	tema.default_font = fonte
	tema.default_font_size = FONTE_TEXTO
	tema.set_color("font_color", "Label", Paleta.PAPEL)
	for v in [["TituloV2", FONTE_TITULO, Paleta.PAPEL], ["TextoV2", FONTE_TEXTO, Paleta.PAPEL],
			["RotuloV2", FONTE_ROTULO, Paleta.CINZA_CLARO], ["DestaqueV2", FONTE_TITULO, Paleta.AMARELO]]:
		tema.set_type_variation(v[0], "Label")
		tema.set_font_size("font_size", v[0], v[1])
		tema.set_color("font_color", v[0], v[2])

	# Alternativas: as quatro idênticas; foco e hover não dizem nada sobre a resposta.
	tema.set_type_variation("RespostaV2", "Button")
	_estados(tema, "RespostaV2", "botao_normal", "botao_hover", "botao_pressionado", "botao_desabilitado", [10, 6, 10, 6])
	tema.set_font_size("font_size", "RespostaV2", FONTE_TEXTO)
	_cores(tema, "RespostaV2", Paleta.PAPEL)
	tema.set_type_variation("AcaoV2", "Button")
	_estados(tema, "AcaoV2", "botao_acao", "botao_acao_hover", "botao_acao_pressionado", "botao_desabilitado", [10, 2, 10, 2])
	tema.set_font_size("font_size", "AcaoV2", FONTE_TEXTO)
	_cores(tema, "AcaoV2", Paleta.TINTA)
	tema.set_type_variation("SecundarioV2", "Button")
	_estados(tema, "SecundarioV2", "botao_normal", "botao_hover", "botao_pressionado", "botao_desabilitado", [10, 2, 10, 2])
	tema.set_font_size("font_size", "SecundarioV2", FONTE_TEXTO)
	_cores(tema, "SecundarioV2", Paleta.PAPEL)
	tema.set_type_variation("IconeV2", "Button")
	_estados(tema, "IconeV2", "botao_normal", "botao_hover", "botao_pressionado", "botao_desabilitado", [9, 1, 9, 1])
	tema.set_type_variation("EncerrarV2", "Button")
	_estados(tema, "EncerrarV2", "botao_encerrar", "botao_encerrar", "botao_encerrar", "botao_desabilitado", [9, 1, 9, 1])
	# Confirmação de desligar: botão de texto com a moldura vermelha do encerrar.
	tema.set_type_variation("PerigoV2", "Button")
	_estados(tema, "PerigoV2", "botao_encerrar", "botao_encerrar", "botao_encerrar", "botao_desabilitado", [10, 2, 10, 2])
	tema.set_font_size("font_size", "PerigoV2", FONTE_TEXTO)
	_cores(tema, "PerigoV2", Paleta.PAPEL)
	for tipo in ["IconeV2", "EncerrarV2"]:
		tema.set_constant("icon_max_width", tipo, 24)

	tema.set_type_variation("PainelV2", "PanelContainer")
	tema.set_stylebox("panel", "PainelV2", nine("painel", [8, 4, 8, 4]))
	tema.set_type_variation("CaixaV2", "PanelContainer")
	tema.set_stylebox("panel", "CaixaV2", nine("caixa_dialogo", [10, 4, 10, 4]))
	tema.set_type_variation("EtiquetaV2", "PanelContainer")
	tema.set_stylebox("panel", "EtiquetaV2", nine("painel", [6, 0, 6, 0]))

	var rolagem := StyleBoxEmpty.new()
	tema.set_stylebox("panel", "ScrollContainer", rolagem)
	raiz.theme = tema


static func _estados(tema: Theme, tipo: String, normal: String, hover: String, pressionado: String, desabilitado: String, conteudo: Array) -> void:
	tema.set_stylebox("normal", tipo, nine(normal, conteudo))
	tema.set_stylebox("hover", tipo, nine(hover, conteudo))
	tema.set_stylebox("pressed", tipo, nine(pressionado, conteudo))
	tema.set_stylebox("hover_pressed", tipo, nine(pressionado, conteudo))
	tema.set_stylebox("disabled", tipo, nine(desabilitado, conteudo))
	tema.set_stylebox("focus", tipo, nine("foco", [0, 0, 0, 0]))


static func _cores(tema: Theme, tipo: String, cor: Color) -> void:
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		tema.set_color(estado, tipo, cor)
	tema.set_color("font_disabled_color", tipo, Paleta.TEXTO_DESATIVADO)
