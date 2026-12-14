extends Control
## Entrevista por chamada de vídeo com a Lia, do RH.
## 5 perguntas comportamentais: cada resposta mexe na impressão e no nervoso.
## No fim, impressão (menos 10 se o nervoso passou de 80) contra o mínimo do nível.
## A chamada gasta 1 hora do dia do jogo.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const FUNDO := "res://assets/art/entrevista/chamada.png"
const MINUTOS_GASTOS := 60
const TEMPO_BARRA := 0.35

# Regiões da arte de fundo (844×390), medidas no PNG.
const PLACA := Rect2(184, 56, 72, 44)          # placa da empresa na parede
const CAMERA := Rect2(640, 204, 116, 72)       # sua câmera, canto inferior direito
const LEGENDA := Rect2(84, 226, 546, 56)       # legenda por cima do vídeo
const OPCOES := Rect2(466, 32, 300, 164)       # por cima da estante
const BARRAS := Vector2(84, 292)
const RODAPE := Rect2(520, 292, 244, 48)

var _candidatura: Dictionary
var _perguntas: Array = []
var _indice := -1          # -1 = chamada conectando
var _impressao := 0
var _nervoso := 0
var _terminou := false

var _palco: Control
var _legenda: Label
var _caixa_legenda: PanelContainer
var _opcoes: VBoxContainer
var _barra_impressao: ProgressBar
var _barra_nervoso: ProgressBar
var _progresso: Label
var _proxima: Button
var _botoes: Array[Button] = []
var _ordem: Array = []     # opções embaralhadas da pergunta atual


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # rodar a cena direto no editor (F6)
	_candidatura = ProcessoSeletivo.candidatura(Game.state, Game.entrevista_candidatura)
	if _candidatura.is_empty() or _candidatura["etapa"] != "entrevista":
		_candidatura = {"id": "", "empresa": "Exemplo", "cargo": "Júnior React", "nivel": "junior", "exemplo": true}
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_perguntas = BancoPerguntas.sortear_entrevista(ProcessoSeletivo.PERGUNTAS_ENTREVISTA, rng)
	_impressao = ProcessoSeletivo.impressao_inicial(Game.state, _candidatura)
	_nervoso = ProcessoSeletivo.nervoso_inicial(Game.state)
	_palco = $Palco
	_montar()
	_conectando()


func _unhandled_input(event: InputEvent) -> void:
	# Teclas 1 a 4 respondem, como no teste técnico.
	if event is InputEventKey and event.pressed and not event.echo and _opcoes.visible:
		var n: int = event.keycode - KEY_1
		if n >= 0 and n < _botoes.size():
			_responder(n)


# ---------- Montagem ----------

func _montar() -> void:
	var fundo := TextureRect.new()
	fundo.texture = load(FUNDO)
	fundo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(fundo)

	# Nome da empresa na placa da parede (a arte vem com a placa vazia).
	var placa := Label.new()
	placa.position = PLACA.position
	placa.size = PLACA.size
	placa.text = str(_candidatura["empresa"]).to_upper()
	placa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	placa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	placa.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	placa.add_theme_font_size_override("font_size", 18)
	placa.add_theme_color_override("font_color", Paleta.PAPEL)
	placa.add_theme_constant_override("line_spacing", -6)
	_palco.add_child(placa)

	# Sua câmera: o seu personagem, do peito para cima.
	var camera := Control.new()
	camera.position = CAMERA.position
	camera.size = CAMERA.size
	camera.clip_contents = true
	camera.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(camera)
	var voce := BonecoDev.new()
	voce.escala = 2
	voce.aparencia = Game.state.personagem
	voce.position = Vector2((CAMERA.size.x - BonecoDev.LARGURA * 2) / 2.0, -2)
	camera.add_child(voce)

	var etiqueta := PanelContainer.new()
	etiqueta.theme_type_variation = "Chip"
	etiqueta.position = Vector2(84, 30)
	_palco.add_child(etiqueta)
	var nome := Label.new()
	nome.text = "● Lia · RH %s" % _candidatura["empresa"]
	nome.add_theme_font_size_override("font_size", 15)
	nome.add_theme_color_override("font_color", Paleta.VERMELHO)
	etiqueta.add_child(nome)

	# Legenda: o que a Lia fala.
	var caixa := PanelContainer.new()
	caixa.position = LEGENDA.position
	caixa.custom_minimum_size = LEGENDA.size
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(Paleta.TINTA, 0.82)
	estilo.set_content_margin_all(6)
	caixa.add_theme_stylebox_override("panel", estilo)
	# Cresce para cima, como legenda de vídeo, para não cobrir as barras.
	caixa.resized.connect(func(): caixa.position.y = LEGENDA.end.y - caixa.size.y)
	_palco.add_child(caixa)
	_caixa_legenda = caixa
	_legenda = Label.new()
	_legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legenda.custom_minimum_size = Vector2(LEGENDA.size.x - 12, 0)
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.add_theme_font_size_override("font_size", 19)
	_legenda.add_theme_color_override("font_color", Paleta.PAPEL)
	caixa.add_child(_legenda)

	_opcoes = VBoxContainer.new()
	_opcoes.position = OPCOES.position
	_opcoes.custom_minimum_size = Vector2(OPCOES.size.x, 0)
	_opcoes.add_theme_constant_override("separation", 4)
	_palco.add_child(_opcoes)

	# Barras na barra de ferramentas da chamada.
	var barras := GridContainer.new()
	barras.columns = 2
	barras.position = BARRAS
	barras.add_theme_constant_override("h_separation", 8)
	barras.add_theme_constant_override("v_separation", 6)
	_palco.add_child(barras)
	_barra_impressao = _barra(barras, "Impressão", Paleta.VERDE)
	_barra_nervoso = _barra(barras, "Nervoso", Paleta.ROSA)
	_barra_impressao.value = _impressao
	_barra_nervoso.value = _nervoso

	var rodape := HBoxContainer.new()
	rodape.position = RODAPE.position
	rodape.custom_minimum_size = RODAPE.size
	rodape.alignment = BoxContainer.ALIGNMENT_END
	rodape.add_theme_constant_override("separation", 8)
	_palco.add_child(rodape)
	_progresso = Label.new()
	_progresso.add_theme_font_size_override("font_size", 16)
	_progresso.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	_progresso.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rodape.add_child(_progresso)
	_proxima = Button.new()
	_proxima.theme_type_variation = "Primario"
	_proxima.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_proxima.pressed.connect(_avancar)
	rodape.add_child(_proxima)


func _barra(pai: Control, texto: String, cor: Color) -> ProgressBar:
	var r := Label.new()
	r.text = texto
	r.add_theme_font_size_override("font_size", 15)
	r.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	pai.add_child(r)
	var b := ProgressBar.new()
	b.custom_minimum_size = Vector2(130, 12)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.show_percentage = false
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = cor
	b.add_theme_stylebox_override("fill", cheio)
	pai.add_child(b)
	return b


# ---------- Fluxo ----------

func _conectando() -> void:
	_opcoes.hide()
	var linhas := ["Lia: Oi, %s! Tá me ouvindo? Ótimo. Vou te fazer %d perguntas rapidinhas." % [Game.state.nome, _perguntas.size()]]
	if _candidatura.get("remarcada", false):
		linhas.append("(Ela comenta que você remarcou. A impressão já começa menor.)")
	elif Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO:
		linhas.append("(Você está cansado e começa mais nervoso.)")
	_falar(" ".join(linhas))
	_progresso.text = "Mínimo %d" % ProcessoSeletivo.IMPRESSAO_MINIMA[_candidatura["nivel"]]
	_proxima.text = "Começar ▶"
	_proxima.show()
	_proxima.grab_focus()


func _avancar() -> void:
	if _terminou:
		Transicao.ir_para(CENA_CASA)
		return
	_indice += 1
	if _indice >= _perguntas.size():
		_finalizar()
		return
	_mostrar_pergunta(_perguntas[_indice])


func _mostrar_pergunta(p: Dictionary) -> void:
	_falar("Lia: " + str(p["pergunta"]))
	_progresso.text = "Pergunta %d de %d" % [_indice + 1, _perguntas.size()]
	_proxima.hide()
	for b in _botoes:
		b.queue_free()
	_botoes.clear()
	# Embaralha para a melhor resposta não ficar sempre no mesmo lugar.
	_ordem = p["opcoes"].duplicate()
	_ordem.shuffle()
	for i in _ordem.size():
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, _ordem[i]["texto"]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(OPCOES.size.x, 36)
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(_responder.bind(i))
		_opcoes.add_child(b)
		_botoes.append(b)
	_opcoes.show()
	_botoes[0].grab_focus()


func _responder(i: int) -> void:
	if not _opcoes.visible:
		return
	var o: Dictionary = _ordem[i]
	_impressao = clampi(_impressao + int(o["impressao"]), 0, 100)
	_nervoso = clampi(_nervoso + int(o["nervoso"]), 0, 100)
	_opcoes.hide()
	_falar("Você: %s\nLia: %s" % [o["texto"], o["fala"]])
	_animar_barras()
	var ultima := _indice == _perguntas.size() - 1
	_proxima.text = "Encerrar ▶" if ultima else "Próxima ▶"
	_proxima.show()
	_proxima.grab_focus()


func _animar_barras() -> void:
	if Settings.reduzir_movimento:
		_barra_impressao.value = _impressao
		_barra_nervoso.value = _nervoso
		return
	var t := create_tween().set_parallel()
	t.tween_property(_barra_impressao, "value", float(_impressao), TEMPO_BARRA)
	t.tween_property(_barra_nervoso, "value", float(_nervoso), TEMPO_BARRA)


func _finalizar() -> void:
	_terminou = true
	var nivel: String = _candidatura["nivel"]
	var nota := ProcessoSeletivo.nota_final_entrevista(_impressao, _nervoso)
	var aprovado: bool = nota >= ProcessoSeletivo.IMPRESSAO_MINIMA[nivel]
	if not _candidatura.get("exemplo", false):
		ProcessoSeletivo.registrar_entrevista(Game.state, _candidatura["id"], _impressao, _nervoso)
		Simulation.avancar_tempo(Game.state, MINUTOS_GASTOS)
		Game.salvar()
	var nervoso_pesou := _nervoso >= ProcessoSeletivo.NERVOSO_LIMITE
	var fala := "Lia: Adorei a conversa! Te mando o retorno por mensagem em breve. (Spoiler: é bom.)" if aprovado \
		else "Lia: Obrigada pelo seu tempo! Qualquer novidade a gente avisa. (Ela não vai avisar.)"
	if nervoso_pesou:
		fala += "\nO nervosismo pesou: menos 10 na impressão."
	_falar(fala)
	_progresso.text = "Nota %d · mín. %d" % [nota, ProcessoSeletivo.IMPRESSAO_MINIMA[nivel]]
	_progresso.add_theme_color_override("font_color", Paleta.VERDE if aprovado else Paleta.ROSA)
	_proxima.text = "Desligar ▶"
	_proxima.show()
	_proxima.grab_focus()


func _falar(texto: String) -> void:
	_legenda.text = texto
	_caixa_legenda.reset_size()
