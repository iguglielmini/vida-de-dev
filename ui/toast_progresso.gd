extends CanvasLayer
## Expediente V2, lote 3 (ADR 0025): aviso de XP e de nível.
## Área segura: faixa central abaixo da HUD da casa e do título do expediente,
## acima do quadro e do rodapé. Não cobre textos, indicadores nem botões.
## Não bloqueia toque, entra em fila sem duplicar e some sozinho.
## Com "Reduzir movimento" aparece e some sem deslizar.
const DURACAO := 3.2
const LARGURA := 400.0
const ALTURA_MAX := 28.0
## Casa: chips da HUD terminam em y=66. Expediente: título termina em y=44; o desktop começa em y=76.
const AREA_SEGURA := Rect2(222, 46, 400, 28)

var _painel: PanelContainer
var _titulo: Label
var _texto: Label
var _fila: Array[Dictionary] = []
var _mostrando := false

func _ready() -> void:
	layer = 35 # abaixo do convite da daily (40)
	var raiz := Control.new()
	raiz.name = "Raiz"
	raiz.theme = UiTheme.tema
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	_painel = PanelContainer.new()
	_painel.name = "Toast"
	_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = Color(Paleta.FUNDO_MENU, 0.96)
	caixa.border_color = Paleta.AMARELO
	caixa.set_border_width_all(2)
	caixa.border_width_left = 5
	caixa.content_margin_left = 10
	caixa.content_margin_right = 10
	caixa.content_margin_top = 2
	caixa.content_margin_bottom = 2
	_painel.add_theme_stylebox_override("panel", caixa)
	raiz.add_child(_painel)
	var linhas := HBoxContainer.new()
	linhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linhas.add_theme_constant_override("separation", 8)
	_painel.add_child(linhas)
	_titulo = Label.new()
	_titulo.name = "Titulo"
	_titulo.add_theme_font_size_override("font_size", 16)
	_titulo.add_theme_color_override("font_color", Paleta.AMARELO)
	linhas.add_child(_titulo)
	_texto = Label.new()
	_texto.name = "Texto"
	_texto.clip_text = true
	_texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto.add_theme_font_size_override("font_size", 14)
	_texto.add_theme_color_override("font_color", Paleta.PAPEL)
	linhas.add_child(_texto)
	_painel.hide()
	Game.evento.connect(_evento)

func _evento(nome: String) -> void:
	var s: GameState = Game.state
	if s == null:
		return
	if nome == "xp_ganho":
		var x: Dictionary = s.trabalho.get("ultimo_xp", {})
		if not x.is_empty():
			avisar("+%d XP" % int(x["xp"]), "%s · %d/%d XP no nível %d." % [str(x.get("card", "Atividade")), Progressao.xp_da_faixa(s), Progressao.xp_da_proxima(s), Progressao.level(s)])
	elif nome == "level_up":
		avisar("Nível %d!" % Progressao.level(s), "Pontos novos no app Evolução.")

## Também usado por testes. Entra na fila; não repete um aviso idêntico já na fila.
func avisar(titulo: String, texto: String) -> void:
	for item in _fila:
		if item["titulo"] == titulo and item["texto"] == texto:
			return
	_fila.append({"titulo": titulo, "texto": texto})
	if not _mostrando:
		_proximo()

func visivel() -> bool:
	return _painel.visible

func painel() -> PanelContainer:
	return _painel

func area_segura() -> Rect2:
	return AREA_SEGURA

func _proximo() -> void:
	if _fila.is_empty():
		_mostrando = false
		_painel.hide()
		return
	_mostrando = true
	var item: Dictionary = _fila.pop_front()
	_titulo.text = item["titulo"]
	_texto.text = item["texto"]
	_painel.show()
	_painel.reset_size()
	_posicionar.call_deferred()
	var referencia: WeakRef = weakref(self)
	get_tree().create_timer(DURACAO, true, false, true).timeout.connect(func():
		var eu = referencia.get_ref()
		if eu != null:
			eu._proximo())

func _posicionar() -> void:
	var tela := _painel.get_viewport_rect().size
	var escala := tela.x / 844.0
	var area := Rect2(AREA_SEGURA.position * escala, AREA_SEGURA.size * escala)
	_painel.size = Vector2(minf(LARGURA * escala, area.size.x), minf(ALTURA_MAX * escala, area.size.y))
	var destino := Vector2(area.position.x + (area.size.x - _painel.size.x) * 0.5, area.position.y)
	if Settings.reduzir_movimento:
		_painel.position = destino
		_painel.modulate.a = 1.0
		return
	_painel.position = destino + Vector2(0, -8)
	_painel.modulate.a = 0.0
	var t := create_tween().set_parallel(true)
	t.tween_property(_painel, "position", destino, 0.18)
	t.tween_property(_painel, "modulate:a", 1.0, 0.18)
