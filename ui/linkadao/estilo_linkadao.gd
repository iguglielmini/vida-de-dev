class_name EstiloLinkadao
extends RefCounted
## Peças visuais do Linkadão: caixas, rótulos, ícones, logos e as animações curtas.
## Só aparência. Nenhuma regra de jogo passa por aqui.
## Toda animação consulta sem_movimento(): com "Reduzir movimento" (ou sem janela) fica parada.

const PASTA_UI := "res://assets/art/linkadao/ui/"
const DURACAO_TROCA := 0.16
const DURACAO_PRESSAO := 0.08
const PULSO := 0.55


static func sem_movimento(no: Node) -> bool:
	var configs: Node = no.get_node_or_null("/root/Settings") if no and no.is_inside_tree() else null
	if configs != null and bool(configs.get("reduzir_movimento")):
		return true
	return DisplayServer.get_name() == "headless"


static func caixa(fundo: Color, borda: Color, largura := 2, margem := 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fundo
	sb.border_color = borda
	sb.set_border_width_all(largura)
	sb.set_content_margin_all(margem)
	return sb


static func rotulo(texto: String, tamanho: int, cor: Color, quebra := false) -> Label:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_color_override("font_color", cor)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if quebra:
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		r.clip_text = true
		r.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	return r


static func textura(nome: String) -> Texture2D:
	var caminho := PASTA_UI + nome + ".png"
	return load(caminho) if ResourceLoader.exists(caminho) else null


## Ícone de 12 px da pasta do Linkadão, em escala inteira para manter o pixel nítido.
static func icone(nome: String, escala := 1) -> TextureRect:
	var t := TextureRect.new()
	t.texture = textura("icone_" + nome)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.custom_minimum_size = Vector2(12, 12) * escala
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## Logo da empresa fictícia (32 px). Sem arte, cai num selo com as iniciais na cor da vaga.
static func logo(empresa_id: String, nome: String, cor: String, escala := 1) -> Control:
	var textura_logo: Texture2D = CatalogoLinkadao.logo(empresa_id) if not empresa_id.is_empty() else null
	if textura_logo:
		var t := TextureRect.new()
		t.texture = textura_logo
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(32, 32) * escala
		t.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.name = "Logo"
		return t
	var selo := Label.new()
	selo.name = "Logo"
	var iniciais := ""
	for letra in nome:
		if iniciais.length() < 2 and letra != letra.to_lower():
			iniciais += letra
	if iniciais.length() < 2:
		iniciais = nome.left(2).to_upper()
	selo.text = iniciais
	selo.theme_type_variation = "Titulo"
	selo.add_theme_font_size_override("font_size", 8 * escala)
	selo.add_theme_color_override("font_color", Paleta.PAPEL)
	selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	selo.custom_minimum_size = Vector2(32, 32) * escala
	selo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := caixa(Color(cor) if Color.html_is_valid(cor) else Paleta.AZUL, Paleta.TINTA, 2, 0)
	selo.add_theme_stylebox_override("normal", fundo)
	return selo


## Selo curto (chip) com texto: estado, nova, filtro ativo.
static func chip(texto: String, cor: Color, tamanho := 13) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", caixa(Paleta.TINTA, cor, 1, 2))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := rotulo(texto, tamanho, cor)
	r.clip_text = false
	p.add_child(r)
	return p


## Botão das telas do app: texto curto e o retorno de toque (encolhe um instante).
static func botao(texto: String, primario := false, tamanho := 15) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", tamanho)
	if primario:
		b.theme_type_variation = "Primario"
	retorno_de_toque(b)
	return b


static func retorno_de_toque(b: Control) -> void:
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	if b is BaseButton:
		(b as BaseButton).button_down.connect(func(): _escala(b, Vector2(0.96, 0.96)))
		(b as BaseButton).button_up.connect(func(): _escala(b, Vector2.ONE))


static func _escala(b: Control, alvo: Vector2) -> void:
	if not b.is_inside_tree() or sem_movimento(b):
		b.scale = Vector2.ONE
		return
	b.create_tween().tween_property(b, "scale", alvo, DURACAO_PRESSAO)


## Pisca suave em laço (indicador de novidade, destaque da seleção). Devolve o tween para parar.
static func pulsar(no: CanvasItem, minimo := PULSO, periodo := 0.7) -> Tween:
	if not no.is_inside_tree() or sem_movimento(no):
		no.modulate.a = 1.0
		return null
	var t := no.create_tween().set_loops()
	t.tween_property(no, "modulate:a", minimo, periodo)
	t.tween_property(no, "modulate:a", 1.0, periodo)
	return t


## Entrada de uma tela: desliza alguns pixels e acende. Parada com reduzir movimento.
## A posição de repouso fica guardada no nó: abrir de novo no meio da animação
## (Enter e Esc rápidos) não acumula deslocamento.
static func entrar(no: Control, de := Vector2(0, 6)) -> void:
	if no.has_meta("_tween_entrar"):
		var anterior: Variant = no.get_meta("_tween_entrar")
		if anterior is Tween and (anterior as Tween).is_valid():
			(anterior as Tween).kill()
	var destino: Vector2 = no.get_meta("_pos_repouso", no.position)
	no.set_meta("_pos_repouso", destino)
	no.position = destino
	if not no.is_inside_tree() or sem_movimento(no):
		no.modulate.a = 1.0
		return
	no.position = destino + de
	no.modulate.a = 0.0
	var t := no.create_tween().set_parallel()
	t.tween_property(no, "position", destino, DURACAO_TROCA).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(no, "modulate:a", 1.0, DURACAO_TROCA)
	no.set_meta("_tween_entrar", t)


## Pulo de confirmação (candidatura enviada).
static func estourar(no: Control) -> void:
	no.pivot_offset = no.size / 2.0
	if not no.is_inside_tree() or sem_movimento(no):
		return
	no.scale = Vector2(1.25, 1.25)
	no.create_tween().tween_property(no, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
