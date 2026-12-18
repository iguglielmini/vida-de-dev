extends Control
## Entrevista por chamada de vídeo. Quem entrevista muda a cada vez (Catalogo.RECRUTADORES):
## aparência, jeito de falar e quanto deixa você nervoso.
## 5 perguntas comportamentais: cada resposta mexe na impressão e no nervoso.
## Animações (conexão, respiração, fala, reações, tremedeira de nervoso, legenda digitada)
## somem com "Reduzir movimento".
## No fim, impressão (menos 10 se o nervoso passou de 80) contra o mínimo do nível.
## A chamada gasta 1 hora do dia do jogo.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const FUNDO := "res://assets/art/entrevista/chamada.png"
const MINUTOS_GASTOS := 60
const TEMPO_BARRA := 0.35
const LETRAS_POR_SEGUNDO := 55.0
const PX := 2                                  # 1 pixel de arte de quem entrevista na tela

# Regiões da arte de fundo (844×390), medidas no PNG.
const VIDEO := Rect2(72, 24, 700, 260)        # área do vídeo, sem a barra de ferramentas
const PESSOA := Vector2(326, 101)              # canto do boneco (96×160 ×2); as pernas passam da mesa
const PLACA := Rect2(184, 56, 72, 44)          # placa da empresa na parede
const CAMERA := Rect2(640, 204, 116, 72)       # sua câmera, canto inferior direito
const LEGENDA := Rect2(84, 226, 546, 56)       # legenda por cima do vídeo
const OPCOES := Rect2(466, 32, 300, 164)       # por cima da estante
const BARRAS := Vector2(84, 292)
const RODAPE := Rect2(520, 292, 244, 48)

var _candidatura: Dictionary
var _recrutador: Dictionary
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
var _pessoa: FiguraPersonagem
var _voce: FiguraPersonagem
var _ao_vivo: Label
var _conexao: ColorRect
var _tween_fala: Tween
var _tween_corpo: Tween
var _tremendo := 0.0
var _vez := 0


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # rodar a cena direto no editor (F6)
	_candidatura = ProcessoSeletivo.candidatura(Game.state, Game.entrevista_candidatura)
	if _candidatura.is_empty() or _candidatura["etapa"] != "entrevista":
		var r: Dictionary = Catalogo.RECRUTADORES[randi() % Catalogo.RECRUTADORES.size()]
		_candidatura = {"id": "", "empresa": "Exemplo", "cargo": "Júnior React", "nivel": "junior", "exemplo": true, "recrutador": r["id"]}
	_recrutador = Catalogo.recrutador(_candidatura.get("recrutador", "lia"))
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_perguntas = BancoPerguntas.sortear_entrevista(ProcessoSeletivo.PERGUNTAS_ENTREVISTA, rng)
	_impressao = ProcessoSeletivo.impressao_inicial(Game.state, _candidatura)
	_nervoso = ProcessoSeletivo.nervoso_inicial(Game.state, _candidatura)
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

	# Quem entrevista, recortado pelo vídeo (as pernas ficam atrás da mesa).
	var video := Control.new()
	video.position = VIDEO.position
	video.size = VIDEO.size
	video.clip_contents = true
	video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(video)
	_pessoa = FiguraPersonagem.new()
	_pessoa.definir(_recrutador["aparencia"], false, PX)
	_pessoa.definir_base(Expressoes.do_cargo(str(_recrutador.get("cargo", ""))))
	_pessoa.position = PESSOA - VIDEO.position
	video.add_child(_pessoa)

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
	_voce = FiguraPersonagem.new()
	_voce.definir(Game.state.personagem)
	_voce.position = _voce.posicao_do_rosto(CAMERA.size)
	_rostos_da_chamada("pergunta")
	camera.add_child(_voce)

	var etiqueta := PanelContainer.new()
	etiqueta.theme_type_variation = "Chip"
	etiqueta.position = Vector2(84, 30)
	_palco.add_child(etiqueta)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	etiqueta.add_child(linha)
	_ao_vivo = Label.new()
	_ao_vivo.text = "●"
	_ao_vivo.add_theme_font_size_override("font_size", 15)
	_ao_vivo.add_theme_color_override("font_color", Paleta.VERMELHO)
	linha.add_child(_ao_vivo)
	var nome := Label.new()
	nome.text = "%s · %s" % [_recrutador["nome"], _recrutador["cargo"]]
	nome.add_theme_font_size_override("font_size", 15)
	nome.add_theme_color_override("font_color", Paleta.PAPEL)
	linha.add_child(nome)

	# Legenda: o que cada um fala.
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

	# Tela de "conectando" por cima do vídeo.
	_conexao = ColorRect.new()
	_conexao.position = VIDEO.position
	_conexao.size = VIDEO.size
	_conexao.color = Paleta.TINTA
	_conexao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var aviso := Label.new()
	aviso.name = "Aviso"
	aviso.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 22)
	aviso.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	_conexao.add_child(aviso)
	_palco.add_child(_conexao)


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
	_proxima.hide()
	var aviso: Label = _conexao.get_node("Aviso")
	aviso.text = "Conectando com %s..." % _recrutador["nome"]
	if Settings.reduzir_movimento:
		_conexao.hide()
		_comecar_chamada()
		return
	# Pontinhos girando, a imagem chega, a luz de "ao vivo" começa a piscar.
	var t := create_tween()
	for i in 6:
		t.tween_callback(func(): aviso.text = "Conectando com %s%s" % [_recrutador["nome"], ".".repeat(i % 3 + 1)])
		t.tween_interval(0.25)
	t.tween_property(_conexao, "modulate:a", 0.0, 0.3)
	t.tween_callback(_conexao.hide)
	t.tween_callback(_comecar_chamada)


func _comecar_chamada() -> void:
	if not Settings.reduzir_movimento:
		var pisca := create_tween().set_loops()
		pisca.tween_interval(0.6)
		pisca.tween_callback(func(): _ao_vivo.modulate.a = 0.25)
		pisca.tween_interval(0.6)
		pisca.tween_callback(func(): _ao_vivo.modulate.a = 1.0)
		_respirar()
	var linhas := ["%s: %s" % [_recrutador["nome"], str(_recrutador["saudacao"]) % Game.state.nome]]
	if _candidatura.get("remarcada", false):
		linhas.append("(Anotaram que você remarcou. A impressão já começa menor.)")
	elif Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO:
		linhas.append("(Você está cansado e começa mais nervoso.)")
	elif int(_recrutador["nervoso"]) > 0:
		linhas.append("(Esse jeito já te deixa mais nervoso.)")
	elif int(_recrutador["nervoso"]) < 0:
		linhas.append("(O clima leve te deixa mais tranquilo.)")
	_falar(" ".join(linhas))
	_progresso.text = "Mínimo %d" % ProcessoSeletivo.IMPRESSAO_MINIMA[_candidatura["nivel"]]
	_proxima.text = "Começar ▶"
	_proxima.show()
	_proxima.grab_focus()


func _avancar() -> void:
	# Tocar enquanto a legenda é digitada só completa o texto.
	if _tween_fala and _tween_fala.is_running():
		_tween_fala.kill()
		_legenda.visible_ratio = 1.0
		return
	if _terminou:
		Transicao.ir_para(CENA_CASA)
		return
	_indice += 1
	if _indice >= _perguntas.size():
		_finalizar()
		return
	_mostrar_pergunta(_perguntas[_indice])


func _mostrar_pergunta(p: Dictionary) -> void:
	_rostos_da_chamada("pergunta")
	_falar("%s: %s" % [_recrutador["nome"], p["pergunta"]])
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
	_falar("Você: %s\n%s: %s" % [o["texto"], _recrutador["nome"], o["fala"]], 1)
	_animar_barras()
	_reagir(int(o["impressao"]))
	_rostos_da_resposta(int(o["impressao"]))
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
	var fala := "%s: %s" % [_recrutador["nome"], _recrutador["aprovado"] if aprovado else _recrutador["reprovado"]]
	_reagir(10 if aprovado else -10)
	_rostos_da_chamada("aprovado" if aprovado else "reprovado")
	if nervoso_pesou:
		fala += "\nO nervosismo pesou: menos 10 na impressão."
	_falar(fala)
	_progresso.text = "Nota %d · mín. %d" % [nota, ProcessoSeletivo.IMPRESSAO_MINIMA[nivel]]
	_progresso.add_theme_color_override("font_color", Paleta.VERDE if aprovado else Paleta.ROSA)
	_proxima.text = "Desligar ▶"
	_proxima.show()
	_proxima.grab_focus()


## Mostra a fala na legenda. Com movimento, o texto é digitado e a pessoa mexe a cabeça.
## pular_linhas: quantas linhas já aparecem inteiras (a sua resposta, por exemplo).
func _falar(texto: String, pular_linhas := 0) -> void:
	_legenda.text = texto
	_caixa_legenda.reset_size()
	if _tween_fala:
		_tween_fala.kill()
	_vez += 1
	var vez := _vez
	_dar_a_vez(texto, pular_linhas)
	if Settings.reduzir_movimento:
		_legenda.visible_ratio = 1.0
		_calar()
		return
	var inicio := 0
	var partes := texto.split("\n")
	for i in mini(pular_linhas, partes.size()):
		inicio += partes[i].length() + 1
	var total := texto.length()
	_legenda.visible_characters = inicio
	var duracao := (total - inicio) / LETRAS_POR_SEGUNDO
	_tween_fala = create_tween()
	_tween_fala.tween_property(_legenda, "visible_characters", total, duracao)
	_tween_fala.finished.connect(func() -> void:
		if vez == _vez:
			_calar()
	, CONNECT_ONE_SHOT)
	_falando(duracao)


func _dar_a_vez(texto: String, pular_linhas: int) -> void:
	var partes := texto.split("\n")
	var indice := mini(pular_linhas, maxi(0, partes.size() - 1))
	var linha := partes[indice] if not partes.is_empty() else texto
	if _pessoa != null:
		_pessoa.parar_fala()
	if _voce != null:
		_voce.parar_fala()
	if linha.begins_with("Você:"):
		if _voce != null:
			_voce.comecar_fala()
	elif _pessoa != null:
		_pessoa.comecar_fala()


func _calar() -> void:
	if _pessoa != null:
		_pessoa.parar_fala()
	if _voce != null:
		_voce.parar_fala()


# ---------- Animações (todas desligadas com Reduzir movimento) ----------

## Sobe e desce um pixel de arte bem devagar, como quem respira.
func _respirar() -> void:
	if Settings.reduzir_movimento:
		return
	_parar_corpo()
	_tween_corpo = create_tween().set_loops()
	_tween_corpo.tween_interval(0.9)
	_tween_corpo.tween_callback(func(): _pessoa.position.y = _y_base() + PX)
	_tween_corpo.tween_interval(0.9)
	_tween_corpo.tween_callback(func(): _pessoa.position.y = _y_base())


## Enquanto fala, a cabeça balança em passos curtos.
func _falando(duracao: float) -> void:
	if Settings.reduzir_movimento or _pessoa == null:
		return
	_parar_corpo()
	_tween_corpo = create_tween()
	var passos := maxi(2, int(duracao / 0.16))
	for i in passos:
		_tween_corpo.tween_callback(func(): _pessoa.position.y = _y_base() + (PX if i % 2 == 0 else 0))
		_tween_corpo.tween_interval(0.16)
	_tween_corpo.tween_callback(_respirar)


## Resposta boa: acena que sim. Ruim: balança a cabeça. Neutra: nada.
func _rostos_da_chamada(momento: String) -> void:
	_pessoa.resetar_expressao()
	_voce.resetar_expressao()
	if momento == "aprovado":
		_pessoa.definir_expressao("feliz")
		_voce.definir_expressao("feliz")
		return
	if momento == "reprovado":
		_pessoa.definir_expressao("entediado")
		_voce.definir_expressao("desesperado")
		return
	_pessoa.definir_expressao(Expressoes.do_cargo(str(_recrutador.get("cargo", ""))))
	var cansado := Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO or _nervoso >= ProcessoSeletivo.NERVOSO_LIMITE
	_voce.definir_expressao("cansado" if cansado else "concentrado")


func _rostos_da_resposta(impressao: int) -> void:
	if impressao > 0:
		_pessoa.definir_expressao("feliz")
		_voce.definir_expressao("feliz")
	elif impressao < 0:
		_pessoa.definir_expressao("irritado")
		_voce.definir_expressao("confuso")


func _reagir(delta_impressao: int) -> void:
	if Settings.reduzir_movimento or abs(delta_impressao) < 6:
		return
	_parar_corpo()
	_tween_corpo = create_tween()
	var x := PESSOA.x - VIDEO.position.x
	for i in 4:
		if delta_impressao > 0:
			_tween_corpo.tween_callback(func(): _pessoa.position.y = _y_base() + (PX if i % 2 == 0 else 0))
		else:
			_tween_corpo.tween_callback(func(): _pessoa.position.x = x + (PX if i % 2 == 0 else -PX))
		_tween_corpo.tween_interval(0.14)
	_tween_corpo.tween_callback(func(): _pessoa.position = Vector2(x, _y_base()))
	_tween_corpo.tween_callback(_respirar)


func _parar_corpo() -> void:
	if _tween_corpo:
		_tween_corpo.kill()
	_pessoa.position = PESSOA - VIDEO.position


func _y_base() -> float:
	return PESSOA.y - VIDEO.position.y


## Nervoso alto: sua câmera treme um pouquinho.
func _process(delta: float) -> void:
	if Settings.reduzir_movimento or _voce == null:
		return
	var base_x := _voce.posicao_do_rosto(CAMERA.size).x
	if _nervoso < 70:
		_voce.position.x = base_x
		return
	_tremendo += delta
	if _tremendo >= 0.08:
		_tremendo = 0.0
		_voce.position.x = base_x + [-2, 0, 2].pick_random()
