extends Control
## Entrevista V2 (ADR 0023): videochamada dentro de um notebook, em três fases
## (apresentação → conversa → encerramento), com diálogos ramificados.
##
## A cena só mostra e repassa toques. Regras e dados ficam em DialogoEntrevista
## (core/dialogo_entrevista.gd) e data/entrevista_v2/dialogos.json; o resultado vai para
## ProcessoSeletivo.registrar_entrevista, como antes. Aprovação gera proposta; contrato
## só quando a proposta é aceita no celular.
##
## Layout em assets/art/ui/entrevista_v2/layout.json. Cada alternativa é um Button real
## (texto quebrável, altura mínima 42) numa rolagem própria; o id fica no botão, nunca o
## índice. Microfone e câmera são simulados na tela: nada é capturado nem transmitido.
## Animações (conexão, ao vivo, legenda digitada, acenos) somem com "Reduzir movimento".
## A chamada gasta 1 hora do dia do jogo, como na V1.

const CENA_CASA := "res://scenes/casa/casa.tscn"
const MINUTOS_GASTOS := 60
const TEMPO_BARRA := 0.35
const TEMPO_CONEXAO := 1.0
const LETRAS_POR_SEGUNDO := 60.0
const ETAPAS := {"comportamental": "ETAPA COMPORTAMENTAL", "tecnica": "ETAPA TÉCNICA", "fechamento": "FECHAMENTO"}
const FASES := ["introducao", "conversa", "encerramento"]

var _candidatura: Dictionary
var _recrutador: Dictionary
var _sessao: Dictionary
var _pergunta: Dictionary = {}
var _fase := ""             # conectando, introducao, conversa, encerramento
var _aguardando := ""       # na conversa: "pergunta" ou "reacao"
var _estado_final := ""     # do domínio, depois do registro
var _microfone := true
var _camera := true
var _teclado := false
var _saindo := false
var _vez := 0

var _palco: Control
var _cabecalho: Control
var _aba: PanelContainer
var _aba_texto: Label
var _ao_vivo_icone: TextureRect
var _ao_vivo: Label
var _quadro_entrevistador: Dictionary
var _quadro_jogador: Dictionary
var _conexao: ColorRect
var _indicadores: PanelContainer
var _nome_impressao: Label
var _barra_impressao: TextureProgressBar
var _numero_impressao: Label
var _meta: Label
var _barra_nervoso: TextureProgressBar
var _numero_nervoso: Label
var _penalidade: Label
var _dialogo: PanelContainer
var _legenda: Label
var _traducao: Label
var _fala: PanelContainer
var _fala_texto: Label
var _rolagem: ScrollContainer
var _lista: VBoxContainer
var _botoes: Array[Button] = []
var _resposta_dada: PanelContainer
var _resposta_texto: Label
var _resposta_efeito: Label
var _status: PanelContainer
var _status_titulo: Label
var _status_texto: Label
var _botao_microfone: Button
var _botao_camera: Button
var _botao_encerrar: Button
var _progresso: Label
var _acao: Button
var _dica: Label
var _confirmacao: Control
var _confirmacao_texto: Label
var _ficar: Button
var _desligar: Button
var _tween_fala: Tween
var _tween_ao_vivo: Tween
var _tween_barras: Tween
var _tween_corpo: Tween
var _medidor: Label
var _recolocar_pendente := false


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # rodar a cena direto no editor (F6)
	_candidatura = ProcessoSeletivo.candidatura(Game.state, Game.entrevista_candidatura)
	var semente = null
	if _candidatura.is_empty() or _candidatura["etapa"] != "entrevista":
		var r: Dictionary = Catalogo.RECRUTADORES[randi() % Catalogo.RECRUTADORES.size()]
		_candidatura = {"id": "", "empresa": "Exemplo", "cargo": "Júnior React", "nivel": "junior",
			"stack": "front", "exemplo": true, "recrutador": r["id"]}
		semente = randi()
	_recrutador = Catalogo.recrutador(str(_candidatura.get("recrutador", "lia")))
	_sessao = DialogoEntrevista.nova_sessao(Game.state, _candidatura, {}, semente)
	_palco = $Palco
	TemaEntrevistaV2.aplicar(_palco)
	_montar()
	_aplicar_fase("introducao")
	_conectar()
	Game.rodando = false
	Game.pausar(Game.MOTIVO_ENTREVISTA, Game.TIPO_AUTOMATICA)


# ---------- Consultas (testes e verificadores) ----------

func fase() -> String:
	return _fase


func aguardando() -> String:
	return _aguardando


func sessao() -> Dictionary:
	return _sessao


func botoes_resposta() -> Array[Button]:
	return _botoes


func acao() -> Button:
	return _acao


func estado_final() -> String:
	return _estado_final


func confirmacao_aberta() -> bool:
	return _confirmacao.visible


func no(nome: String) -> Control:
	return _palco.get_node_or_null(nome) as Control


# ---------- Entrada ----------

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		_teclado = true
	elif event is InputEventMouseButton or event is InputEventScreenTouch:
		_teclado = false


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or _saindo:
		return
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if _confirmacao.visible:
		if event.is_action("ui_cancel"):
			_fechar_confirmacao()
			get_viewport().set_input_as_handled()
		return
	if event.is_action("ui_cancel"):
		# Marca antes: sair troca de cena e esta tela deixa a árvore.
		get_viewport().set_input_as_handled()
		if _fase in ["introducao", "conversa"]:
			_pedir_desligar()
		elif _fase == "encerramento":
			_sair(true)
		return
	# Teclas 1 a 4: a alternativa na posição mostrada (o id vem do botão).
	if _fase == "conversa" and _aguardando == "pergunta":
		var k: int = (event as InputEventKey).keycode
		var n := -1
		if k >= KEY_1 and k <= KEY_9:
			n = k - KEY_1
		elif k >= KEY_KP_1 and k <= KEY_KP_9:
			n = k - KEY_KP_1
		if n >= 0 and n < _botoes.size():
			get_viewport().set_input_as_handled()
			_responder(str(_botoes[n].get_meta("opcao")))


func _notification(what: int) -> void:
	# Celular em segundo plano: nada corre na chamada (o tempo só anda no fim);
	# só a legenda é completada para não continuar digitando escondida.
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready():
		_completar_fala()


# ---------- Montagem ----------

func _montar() -> void:
	var tela := ColorRect.new()
	tela.name = "Tela"
	tela.color = Paleta.FUNDO_TERMINAL
	tela.position = TemaEntrevistaV2.TELA.position
	tela.size = TemaEntrevistaV2.TELA.size
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(tela)
	var notebook := TextureRect.new()
	notebook.name = "Notebook"
	notebook.texture = TemaEntrevistaV2.textura("notebook")
	notebook.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(notebook)
	_medidor = _rotulo("TextoV2", true)
	_medidor.name = "Medidor"
	_medidor.visible = false
	_palco.add_child(_medidor)

	_montar_cabecalho()
	_linha(TemaEntrevistaV2.rect("comum", "cabecalho").end.y + 2)
	_linha(TemaEntrevistaV2.rect("comum", "rodape").position.y - 3)

	_quadro_entrevistador = _criar_quadro("Entrevistador", "escritorio", _recrutador["aparencia"],
		"%s • %s" % [_recrutador["nome"], _recrutador["cargo"]], true)
	_quadro_jogador = _criar_quadro("Jogador", "quitinete", Game.state.personagem, "Você", false)
	var e: FiguraPersonagem = _quadro_entrevistador["figura"]
	e.definir_base(Expressoes.do_cargo(str(_recrutador.get("cargo", ""))))
	_rostos("pergunta")

	_conexao = ColorRect.new()
	_conexao.name = "Conexao"
	_conexao.color = Paleta.FUNDO_TERMINAL
	_conexao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_conexao.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var aviso := Label.new()
	aviso.name = "Aviso"
	aviso.theme_type_variation = "TextoV2"
	aviso.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_conexao.add_child(aviso)
	(_quadro_entrevistador["raiz"] as Control).add_child(_conexao)
	(_quadro_entrevistador["raiz"] as Control).move_child(_conexao, (_quadro_entrevistador["moldura"] as Control).get_index())
	_conexao.hide()

	_montar_indicadores()

	_dialogo = _caixa("Dialogo", "CaixaV2")
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 0)
	_dialogo.add_child(linhas)
	_legenda = _rotulo("TextoV2", true)
	_legenda.name = "Legenda"
	linhas.add_child(_legenda)
	_traducao = _rotulo("RotuloV2", true)
	_traducao.name = "Traducao"
	linhas.add_child(_traducao)

	_fala = _caixa("Fala", "CaixaV2")
	_fala_texto = _rotulo("TextoV2", true)
	_fala_texto.name = "Texto"
	_fala_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_fala.add_child(_fala_texto)

	_rolagem = ScrollContainer.new()
	_rolagem.name = "Respostas"
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_rolagem.follow_focus = true
	_palco.add_child(_rolagem)
	_lista = VBoxContainer.new()
	_lista.name = "Lista"
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", int(TemaEntrevistaV2.valor("conversa", "separacao_respostas", 6)))
	_rolagem.add_child(_lista)

	_resposta_dada = _caixa("RespostaDada", "PainelV2")
	var rd := VBoxContainer.new()
	rd.add_theme_constant_override("separation", 4)
	_resposta_dada.add_child(rd)
	_resposta_texto = _rotulo("TextoV2", true)
	_resposta_texto.name = "Texto"
	rd.add_child(_resposta_texto)
	_resposta_efeito = _rotulo("RotuloV2", true)
	_resposta_efeito.name = "Efeito"
	rd.add_child(_resposta_efeito)

	_status = _caixa("Status", "PainelV2")
	var st := VBoxContainer.new()
	st.add_theme_constant_override("separation", 2)
	st.alignment = BoxContainer.ALIGNMENT_CENTER
	_status.add_child(st)
	_status_titulo = _rotulo("DestaqueV2", true)
	_status_titulo.name = "Titulo"
	_status_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_child(_status_titulo)
	_status_texto = _rotulo("TextoV2", true)
	_status_texto.name = "Texto"
	_status_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	st.add_child(_status_texto)

	_montar_rodape()
	_montar_confirmacao()


func _montar_cabecalho() -> void:
	var r := TemaEntrevistaV2.rect("comum", "cabecalho")
	_cabecalho = Control.new()
	_cabecalho.name = "Cabecalho"
	_cabecalho.position = r.position
	_cabecalho.size = r.size
	_cabecalho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(_cabecalho)

	var esquerda := HBoxContainer.new()
	esquerda.name = "Titulo"
	esquerda.add_theme_constant_override("separation", 6)
	_cabecalho.add_child(esquerda)
	esquerda.add_child(_icone("icone_notebook"))
	var titulo := _rotulo("TituloV2")
	titulo.text = "ENTREVISTA REMOTA"
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	esquerda.add_child(titulo)
	esquerda.position = Vector2(4, 0)
	esquerda.size = Vector2(esquerda.get_combined_minimum_size().x, r.size.y)

	var direita := HBoxContainer.new()
	direita.name = "Estado"
	direita.add_theme_constant_override("separation", 4)
	_cabecalho.add_child(direita)
	_ao_vivo_icone = _icone("icone_ao_vivo")
	direita.add_child(_ao_vivo_icone)
	_ao_vivo = _rotulo("TituloV2")
	_ao_vivo.name = "Texto"
	_ao_vivo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	direita.add_child(_ao_vivo)

	_aba = PanelContainer.new()
	_aba.name = "Aba"
	_aba.theme_type_variation = "EtiquetaV2"
	_aba.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cabecalho.add_child(_aba)
	_aba_texto = _rotulo("DestaqueV2")
	_aba_texto.name = "Texto"
	_aba_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aba.add_child(_aba_texto)


func _montar_indicadores() -> void:
	_indicadores = _caixa("Indicadores", "PainelV2")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_indicadores.add_child(v)
	var linha_i := _linha_indicador(v, "Impressao")
	_nome_impressao = linha_i[0]
	_numero_impressao = linha_i[1]
	_barra_impressao = _barra(v, "BarraImpressao", "barra_impressao", _numero_impressao)
	_meta = _rotulo("RotuloV2")
	_meta.name = "Meta"
	v.add_child(_meta)
	var linha_n := _linha_indicador(v, "Nervoso")
	(linha_n[0] as Label).text = "Nervoso"
	_numero_nervoso = linha_n[1]
	_barra_nervoso = _barra(v, "BarraNervoso", "barra_nervoso", _numero_nervoso)
	_penalidade = _rotulo("RotuloV2")
	_penalidade.name = "Penalidade"
	_penalidade.add_theme_color_override("font_color", Paleta.ROSA)
	v.add_child(_penalidade)
	_barra_impressao.value = int(_sessao["impressao"])
	_barra_nervoso.value = int(_sessao["nervoso"])


func _linha_indicador(pai: Control, nome: String) -> Array:
	var h := HBoxContainer.new()
	h.name = "Linha" + nome
	h.add_theme_constant_override("separation", 4)
	pai.add_child(h)
	var rotulo := _rotulo("RotuloV2")
	rotulo.name = "Nome"
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(rotulo)
	var numero := _rotulo("RotuloV2")
	numero.name = "Numero"
	numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	h.add_child(numero)
	return [rotulo, numero]


## Trilho 9-patch com o preenchimento por dentro. Um valor só: o numeral lê a barra.
func _barra(pai: Control, nome: String, preenchimento: String, numero: Label) -> TextureProgressBar:
	var trilho := NinePatchRect.new()
	trilho.name = nome
	trilho.texture = TemaEntrevistaV2.textura("barra_trilho")
	for lado in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		trilho.set_patch_margin(lado, 4)
	trilho.custom_minimum_size = Vector2(40, 12)
	trilho.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(trilho)
	var b := TextureProgressBar.new()
	b.name = "Valor"
	b.min_value = 0
	b.max_value = 100
	b.step = 1
	b.texture_progress = TemaEntrevistaV2.textura(preenchimento)
	b.nine_patch_stretch = true
	b.stretch_margin_left = 1
	b.stretch_margin_right = 1
	b.stretch_margin_top = 1
	b.stretch_margin_bottom = 2
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.offset_left = 2
	b.offset_top = 2
	b.offset_right = -2
	b.offset_bottom = -2
	trilho.add_child(b)
	b.value_changed.connect(func(v: float) -> void: numero.text = _numero(int(v)))
	return b


func _numero(v: int) -> String:
	return "%d / 100" % v if _fase == "encerramento" else str(v)


func _montar_rodape() -> void:
	_botao_microfone = _botao_icone("Microfone", "IconeV2", "icone_microfone", "Microfone (simulado)")
	_botao_microfone.toggle_mode = true
	_botao_microfone.button_pressed = false
	_botao_microfone.pressed.connect(_alternar_microfone)
	_botao_camera = _botao_icone("Camera", "IconeV2", "icone_camera", "Câmera (simulada)")
	_botao_camera.pressed.connect(_alternar_camera)
	_botao_encerrar = _botao_icone("Encerrar", "EncerrarV2", "icone_encerrar", "Desligar a chamada")
	_botao_encerrar.pressed.connect(_ao_encerrar)
	for par in [[_botao_microfone, "microfone"], [_botao_camera, "camera"], [_botao_encerrar, "encerrar"]]:
		var r := TemaEntrevistaV2.rect("comum", par[1])
		(par[0] as Control).position = r.position
		(par[0] as Control).size = r.size

	var acao_r := TemaEntrevistaV2.rect("comum", "acao")
	var enc_r := TemaEntrevistaV2.rect("comum", "encerrar")
	_progresso = _rotulo("RotuloV2")
	_progresso.name = "Progresso"
	_progresso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_progresso.position = Vector2(enc_r.end.x + 10, acao_r.position.y)
	_progresso.size = Vector2(acao_r.position.x - enc_r.end.x - 20, acao_r.size.y)
	_palco.add_child(_progresso)

	_acao = Button.new()
	_acao.name = "Acao"
	_acao.theme_type_variation = "AcaoV2"
	_acao.position = acao_r.position
	_acao.size = acao_r.size
	_acao.pressed.connect(_ao_acao)
	_palco.add_child(_acao)

	# Texto de orientação no lugar do botão: sem moldura, para não parecer botão.
	_dica = _rotulo("TextoV2")
	_dica.name = "Dica"
	_dica.text = "Escolha sua resposta"
	_dica.add_theme_color_override("font_color", Paleta.CINZA_CLARO)
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dica.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_dica.position = acao_r.position
	_dica.size = acao_r.size
	_palco.add_child(_dica)


func _montar_confirmacao() -> void:
	_confirmacao = ColorRect.new()
	_confirmacao.name = "Confirmacao"
	(_confirmacao as ColorRect).color = Color(Paleta.FUNDO_TERMINAL, 0.78)
	_confirmacao.position = TemaEntrevistaV2.TELA.position
	_confirmacao.size = TemaEntrevistaV2.TELA.size
	_confirmacao.mouse_filter = Control.MOUSE_FILTER_STOP
	_palco.add_child(_confirmacao)
	var painel := PanelContainer.new()
	painel.name = "Painel"
	painel.theme_type_variation = "PainelV2"
	_confirmacao.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	painel.add_child(v)
	var titulo := _rotulo("DestaqueV2")
	titulo.text = "Desligar a chamada?"
	v.add_child(titulo)
	_confirmacao_texto = _rotulo("TextoV2", true)
	_confirmacao_texto.name = "Texto"
	_confirmacao_texto.custom_minimum_size = Vector2(380, 0)
	v.add_child(_confirmacao_texto)
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_END
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	_ficar = Button.new()
	_ficar.name = "Ficar"
	_ficar.theme_type_variation = "SecundarioV2"
	_ficar.text = "Continuar na chamada"
	_ficar.custom_minimum_size = Vector2(0, 32)
	_ficar.pressed.connect(_fechar_confirmacao)
	h.add_child(_ficar)
	_desligar = Button.new()
	_desligar.name = "Desligar"
	_desligar.theme_type_variation = "PerigoV2"
	_desligar.text = "Desligar"
	_desligar.custom_minimum_size = Vector2(0, 32)
	_desligar.pressed.connect(_confirmar_desligar)
	h.add_child(_desligar)
	_confirmacao.hide()


## Quadro de webcam: cenário em cover, busto do Paper Doll, placa, etiqueta e moldura.
func _criar_quadro(nome: String, cenario: String, aparencia: Dictionary, rotulo: String, com_placa: bool) -> Dictionary:
	var raiz := Control.new()
	raiz.name = nome
	raiz.clip_contents = true
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(raiz)
	var fundo := TextureRect.new()
	fundo.name = "Cenario"
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(fundo)
	var placa: Label = null
	if com_placa:
		placa = Label.new()
		placa.name = "Placa"
		placa.text = str(_candidatura.get("empresa", "")).to_upper()
		placa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		placa.add_theme_color_override("font_color", Paleta.PAPEL)
		raiz.add_child(placa)
	var busto := Control.new()
	busto.name = "Busto"
	busto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(busto)
	var figura := FiguraPersonagem.new()
	figura.name = "Figura"
	figura.definir(aparencia)
	busto.add_child(figura)
	var desligada: ColorRect = null
	var mudo: TextureRect = null
	if not com_placa:
		desligada = ColorRect.new()
		desligada.name = "CameraDesligada"
		desligada.color = Paleta.FUNDO_TERMINAL
		desligada.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desligada.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var icone := _icone("icone_camera_off")
		icone.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		desligada.add_child(icone)
		desligada.hide()
		raiz.add_child(desligada)
		mudo = _icone("icone_microfone_off")
		mudo.name = "Mudo"
		mudo.hide()
		raiz.add_child(mudo)
	var etiqueta := PanelContainer.new()
	etiqueta.name = "Etiqueta"
	etiqueta.theme_type_variation = "EtiquetaV2"
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(etiqueta)
	var texto := _rotulo("RotuloV2")
	texto.name = "Texto"
	texto.text = rotulo
	texto.add_theme_color_override("font_color", Paleta.PAPEL)
	etiqueta.add_child(texto)
	var moldura := Panel.new()
	moldura.name = "Moldura"
	moldura.add_theme_stylebox_override("panel", TemaEntrevistaV2.nine("videomoldura", [0, 0, 0, 0]))
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(moldura)
	return {"raiz": raiz, "cenario": cenario, "fundo": fundo, "placa": placa, "busto": busto,
		"figura": figura, "etiqueta": etiqueta, "moldura": moldura, "desligada": desligada, "mudo": mudo}


## Escala inteira do busto: o rosto ocupa uma fatia parecida em qualquer quadro.
static func escala_busto(altura: float) -> int:
	return maxi(1, int(altura / 80.0))


func _enquadrar(q: Dictionary, r: Rect2) -> void:
	var raiz: Control = q["raiz"]
	raiz.position = r.position
	raiz.size = r.size
	var fundo: TextureRect = q["fundo"]
	fundo.texture = TemaEntrevistaV2.cenario(str(q["cenario"]), r.size)
	fundo.position = Vector2.ZERO
	fundo.size = r.size
	var k := escala_busto(r.size.y)
	var busto: Control = q["busto"]
	var figura: FiguraPersonagem = q["figura"]
	busto.scale = Vector2(k, k)
	busto.position = Vector2.ZERO
	figura.position = figura.posicao_do_rosto(r.size / float(k)).floor()
	q["base_busto"] = Vector2.ZERO
	q["escala"] = k
	var etiqueta: PanelContainer = q["etiqueta"]
	etiqueta.reset_size()
	etiqueta.position = Vector2(6, r.size.y - etiqueta.size.y - 6).floor()
	var mudo: TextureRect = q["mudo"]
	if mudo:
		mudo.position = Vector2(r.size.x - 30, r.size.y - 30)
	var placa: Label = q["placa"]
	if placa:
		_encaixar_placa(placa, TemaEntrevistaV2.placa(r.size))


## Nome da empresa na placa vazia: maior fonte que cabe; se não cabe ou o cover cortou
## a placa, some (o nome sempre aparece no cabeçalho).
func _encaixar_placa(placa: Label, r: Rect2) -> void:
	placa.visible = false
	if r.size.x <= 0:
		return
	var fonte := placa.get_theme_font("font")
	for tamanho in [TemaEntrevistaV2.FONTE_TITULO, TemaEntrevistaV2.FONTE_TEXTO, TemaEntrevistaV2.FONTE_ROTULO, TemaEntrevistaV2.FONTE_MINIMA]:
		var medida := fonte.get_string_size(placa.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho)
		if medida.x <= r.size.x - 10 and medida.y <= r.size.y - 4:
			placa.add_theme_font_size_override("font_size", tamanho)
			placa.position = r.position
			placa.size = r.size
			placa.visible = true
			return


func _caixa(nome: String, variacao: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = nome
	p.theme_type_variation = variacao
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(p)
	return p


func _rotulo(variacao: String, quebra := false) -> Label:
	var l := Label.new()
	l.theme_type_variation = variacao
	if quebra:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Legenda digitada: as quebras de linha já ficam no lugar final.
		l.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _icone(nome: String) -> TextureRect:
	var t := TextureRect.new()
	t.name = nome.trim_prefix("icone_").capitalize().replace(" ", "")
	t.texture = TemaEntrevistaV2.textura(nome)
	t.custom_minimum_size = Vector2(24, 24)
	t.size = Vector2(24, 24)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _botao_icone(nome: String, variacao: String, icone: String, dica: String) -> Button:
	var b := Button.new()
	b.name = nome
	b.theme_type_variation = variacao
	b.icon = TemaEntrevistaV2.textura(icone)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = dica
	b.set("accessibility_name", dica)
	_palco.add_child(b)
	return b


func _linha(y: float) -> void:
	var r := TemaEntrevistaV2.rect("comum", "cabecalho")
	var l := ColorRect.new()
	l.name = "Divisoria"
	l.color = Color(Paleta.LILAS, 0.35)
	l.position = Vector2(r.position.x, y)
	l.size = Vector2(r.size.x, 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco.add_child(l)


# ---------- Fases ----------

func _aplicar_fase(f: String) -> void:
	_fase = f
	var conversa := f == "conversa"
	var fim := f == "encerramento"
	_enquadrar(_quadro_entrevistador, TemaEntrevistaV2.rect(f, "entrevistador"))
	_enquadrar(_quadro_jogador, TemaEntrevistaV2.rect(f, "jogador"))
	_dialogo.visible = not conversa
	_fala.visible = conversa
	_rolagem.visible = conversa
	_resposta_dada.visible = false
	_status.visible = fim
	_traducao.visible = fim
	_nome_impressao.text = "Impressão final" if fim else "Impressão"
	_meta.visible = fim
	_meta.text = "Meta: %d" % DialogoEntrevista.meta(_sessao)
	_penalidade.visible = false
	_numero_impressao.text = _numero(int(_barra_impressao.value))
	_numero_nervoso.text = _numero(int(_barra_nervoso.value))
	_ao_vivo.text = "ENCERRANDO" if fim else "AO VIVO"
	_posicionar_estado()
	_atualizar_aba()
	_animar_ao_vivo(not fim)
	_atualizar_camera()
	_recolocar()


## Regiões do layout.json com o texto atual. A fonte do texto principal desce de 16 para
## 14 (ou 13) só quando o texto não cabe; a caixa nunca cresce. Repetido depois da
## arrumação dos contêineres, porque Control não encolhe sozinho.
func _recolocar() -> void:
	var f := _fase if _fase in FASES else "introducao"
	_colocar(_indicadores, TemaEntrevistaV2.rect(f, "indicadores"))
	if f != "conversa":
		_caber(_dialogo, TemaEntrevistaV2.rect(f, "dialogo"), _legenda, [_traducao], 0)
	else:
		_caber(_fala, TemaEntrevistaV2.rect(f, "fala"), _fala_texto, [], 0)
		_colocar(_rolagem, TemaEntrevistaV2.rect(f, "respostas"))
		_caber(_resposta_dada, TemaEntrevistaV2.rect(f, "respostas"), _resposta_texto, [_resposta_efeito], 4)
	if f == "encerramento":
		_caber(_status, TemaEntrevistaV2.rect(f, "status"), _status_texto, [_status_titulo], 2)
	if not _recolocar_pendente:
		_recolocar_pendente = true
		_recolocar_depois.call_deferred()


func _recolocar_depois() -> void:
	_recolocar_pendente = false
	var f := _fase if _fase in FASES else "introducao"
	var pares := {_indicadores: "indicadores"}
	if f != "conversa":
		pares[_dialogo] = "dialogo"
	else:
		pares[_fala] = "fala"
		pares[_resposta_dada] = "respostas"
	if f == "encerramento":
		pares[_status] = "status"
	for c in pares:
		_colocar(c, TemaEntrevistaV2.rect(f, pares[c]))


func _colocar(c: Control, r: Rect2) -> void:
	c.custom_minimum_size = Vector2.ZERO
	c.position = r.position
	c.size = r.size


func _caber(caixa: PanelContainer, r: Rect2, principal: Label, extras: Array, separacao: int) -> void:
	var estilo := caixa.get_theme_stylebox("panel")
	var largura := r.size.x - estilo.get_margin(SIDE_LEFT) - estilo.get_margin(SIDE_RIGHT)
	var livre := r.size.y - estilo.get_margin(SIDE_TOP) - estilo.get_margin(SIDE_BOTTOM)
	for e in extras:
		var l := e as Label
		if l.visible and l.text != "":
			livre -= _altura_texto(l, largura, l.get_theme_font_size("font_size")) + separacao
	var tamanho := TemaEntrevistaV2.FONTE_TEXTO
	for t in [TemaEntrevistaV2.FONTE_TEXTO, TemaEntrevistaV2.FONTE_ROTULO, TemaEntrevistaV2.FONTE_MINIMA]:
		tamanho = t
		if _altura_texto(principal, largura, t) <= livre:
			break
	principal.add_theme_font_size_override("font_size", tamanho)
	_colocar(caixa, r)


func _altura_texto(modelo: Label, largura: float, tamanho: int) -> float:
	if modelo.text == "":
		return 0.0
	_medidor.theme_type_variation = modelo.theme_type_variation
	_medidor.autowrap_mode = modelo.autowrap_mode
	_medidor.add_theme_font_size_override("font_size", tamanho)
	_medidor.text = modelo.text
	_medidor.size = Vector2(largura, 0)
	return _medidor.get_minimum_size().y


func _atualizar_aba() -> void:
	var etapa := "APRESENTAÇÃO"
	if _fase == "conversa":
		etapa = str(ETAPAS.get(str(_pergunta.get("categoria", "")), "CONVERSA"))
	elif _fase == "encerramento":
		etapa = "RESULTADO"
	var empresa := str(_candidatura.get("empresa", "")).to_upper()
	var esquerda: Control = _cabecalho.get_node("Titulo")
	var direita: Control = _cabecalho.get_node("Estado")
	# A aba fica centralizada: a largura livre é o meio, descontando o lado mais largo.
	var lado := maxf(esquerda.position.x + esquerda.size.x, direita.get_combined_minimum_size().x + 4.0)
	var livre := _cabecalho.size.x - 2.0 * lado - 16.0
	var fonte := _aba_texto.get_theme_font("font")
	var estilo := _aba.get_theme_stylebox("panel")
	var margem := estilo.get_margin(SIDE_LEFT) + estilo.get_margin(SIDE_RIGHT)
	var escolhido := ""
	var tamanho := TemaEntrevistaV2.FONTE_TITULO
	for texto in ["%s • %s" % [empresa, etapa], empresa]:
		for t in [TemaEntrevistaV2.FONTE_TITULO, TemaEntrevistaV2.FONTE_TEXTO, TemaEntrevistaV2.FONTE_ROTULO]:
			if fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, t).x + margem <= livre:
				escolhido = texto
				tamanho = t
				break
		if escolhido != "":
			break
	if escolhido == "":
		escolhido = empresa
		tamanho = TemaEntrevistaV2.FONTE_ROTULO
		_aba_texto.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_aba_texto.clip_text = true
	_aba_texto.text = escolhido
	_aba_texto.add_theme_font_size_override("font_size", tamanho)
	_aba.reset_size()
	var largura := minf(_aba.get_combined_minimum_size().x, livre)
	_aba.size = Vector2(largura, _cabecalho.size.y)
	_aba.position = Vector2(floorf((_cabecalho.size.x - largura) / 2.0), 0)


func _posicionar_estado() -> void:
	var direita: HBoxContainer = _cabecalho.get_node("Estado")
	direita.reset_size()
	var largura := direita.get_combined_minimum_size().x
	direita.size = Vector2(largura, _cabecalho.size.y)
	direita.position = Vector2(_cabecalho.size.x - largura - 4, 0)


func _animar_ao_vivo(ligado: bool) -> void:
	if _tween_ao_vivo:
		_tween_ao_vivo.kill()
	_ao_vivo_icone.modulate.a = 1.0
	if not ligado or Settings.reduzir_movimento:
		return
	_tween_ao_vivo = create_tween().set_loops()
	_tween_ao_vivo.tween_interval(0.6)
	_tween_ao_vivo.tween_callback(func(): _ao_vivo_icone.modulate.a = 0.3)
	_tween_ao_vivo.tween_interval(0.6)
	_tween_ao_vivo.tween_callback(func(): _ao_vivo_icone.modulate.a = 1.0)


# ---------- Fluxo ----------

func _conectar() -> void:
	_acao.hide()
	_dica.hide()
	_progresso.text = ""
	_legenda.text = ""
	if Settings.reduzir_movimento:
		_apresentar()
		return
	_fase = "conectando"
	_conexao.show()
	var aviso: Label = _conexao.get_node("Aviso")
	var t := create_tween()
	for i in 4:
		t.tween_callback(func(): aviso.text = "Conectando com %s%s" % [_recrutador["nome"], ".".repeat(i % 3 + 1)])
		t.tween_interval(TEMPO_CONEXAO / 4.0)
	t.tween_callback(func():
		_conexao.hide()
		_fase = "introducao"
		_apresentar())


func _apresentar() -> void:
	_fase = "introducao"
	var linhas := ["%s: %s" % [_recrutador["nome"], str(_recrutador["saudacao"]) % Game.state.nome]]
	if _candidatura.get("remarcada", false):
		linhas.append("(Anotaram que você remarcou. A impressão já começa menor.)")
	elif Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO:
		linhas.append("(Você está cansado e começa mais nervoso.)")
	elif int(_recrutador["nervoso"]) > 0:
		linhas.append("(Esse jeito já te deixa mais nervoso.)")
	elif int(_recrutador["nervoso"]) < 0:
		linhas.append("(O clima leve te deixa mais tranquilo.)")
	_falar(_legenda, " ".join(linhas), _quadro_entrevistador)
	_progresso.text = "%d respostas · meta %d" % [int(_sessao["total"]), DialogoEntrevista.meta(_sessao)]
	_mostrar_acao("Começar entrevista ›")


func _comecar_conversa() -> void:
	_aplicar_fase("conversa")
	_mostrar_pergunta()


func _mostrar_pergunta() -> void:
	_pergunta = DialogoEntrevista.pergunta_atual(_sessao)
	if _pergunta.is_empty():
		_finalizar()
		return
	_aguardando = "pergunta"
	_atualizar_aba()
	_rostos("pergunta")
	_falar(_fala_texto, str(_pergunta["fala"]), _quadro_entrevistador)
	for b in _botoes:
		_lista.remove_child(b)
		b.queue_free()
	_botoes.clear()
	var opcoes: Array = _pergunta["opcoes"]
	var altura := TemaEntrevistaV2.valor("conversa", "altura_min_resposta", 42)
	for i in opcoes.size():
		var o: Dictionary = opcoes[i]
		var b := Button.new()
		b.name = "Opcao%d" % (i + 1)
		b.theme_type_variation = "RespostaV2"
		b.text = "%d  %s" % [i + 1, o["texto"]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(0, altura)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("opcao", str(o["id"]))
		b.pressed.connect(_responder.bind(str(o["id"])))
		_lista.add_child(b)
		_botoes.append(b)
	_rolagem.show()
	_resposta_dada.hide()
	_rolagem.scroll_vertical = 0
	_progresso.text = "Pergunta %d de %d · meta %d" % [DialogoEntrevista.respondidas(_sessao) + 1, int(_sessao["total"]), DialogoEntrevista.meta(_sessao)]
	_acao.hide()
	_dica.show()
	if _teclado:
		_botoes[0].grab_focus()
	else:
		var foco := get_viewport().gui_get_focus_owner()
		if foco:
			foco.release_focus()


## A escolha passa pelo id. Toque duplo, tecla repetida ou id fora do nó não contam.
func _responder(opcao: String) -> void:
	if _fase != "conversa" or _aguardando != "pergunta" or _confirmacao.visible or _saindo:
		return
	if is_inside_tree() and get_tree().paused:
		return
	var r := DialogoEntrevista.escolher(_sessao, opcao)
	if r.is_empty():
		return
	_aguardando = "reacao"
	for b in _botoes:
		b.disabled = true
	_rolagem.hide()
	_resposta_dada.show()
	_resposta_texto.text = "Você: %s" % r["texto"]
	var delta := int(r["delta"])
	var nervoso_delta := DialogoEntrevista.nervoso_do_delta(delta)
	_resposta_efeito.text = "Impressão %s · Nervoso %s" % [_sinal(delta), _sinal(nervoso_delta)]
	_resposta_efeito.add_theme_color_override("font_color", Paleta.VERDE if delta > 0 else (Paleta.ROSA if delta < 0 else Paleta.CINZA_CLARO))
	_falar(_fala_texto, "%s: %s" % [_recrutador["nome"], r["reacao"]], _quadro_entrevistador)
	_animar_barras()
	_reagir(delta)
	_progresso.text = "Respondidas %d de %d · meta %d" % [DialogoEntrevista.respondidas(_sessao), int(_sessao["total"]), DialogoEntrevista.meta(_sessao)]
	_dica.hide()
	_mostrar_acao("Ver resultado ›" if bool(_sessao["finalizada"]) else "Continuar ›")


func _sinal(v: int) -> String:
	return "+%d" % v if v > 0 else ("−%d" % -v if v < 0 else "0")


func _ao_acao() -> void:
	if _saindo:
		return
	_completar_fala()
	match _fase:
		"introducao":
			_comecar_conversa()
		"conversa":
			if _aguardando != "reacao":
				return
			if bool(_sessao["finalizada"]):
				_finalizar()
			else:
				_mostrar_pergunta()
		"encerramento":
			_sair(true)


func _mostrar_acao(texto: String) -> void:
	_acao.text = texto
	_acao.disabled = false
	_acao.show()
	_dica.hide()
	if _teclado or get_viewport().gui_get_focus_owner() == null or not get_viewport().gui_get_focus_owner().is_visible_in_tree():
		_acao.grab_focus()


func _ao_encerrar() -> void:
	if _fase == "encerramento":
		_sair(false)
	elif _fase in ["introducao", "conversa", "conectando"]:
		_pedir_desligar()


func _pedir_desligar() -> void:
	if _saindo or _fase == "encerramento":
		return
	var detalhe := "A conversa termina agora e vale a impressão atual (%d; meta %d)." % [int(_sessao["impressao"]), DialogoEntrevista.meta(_sessao)]
	if bool(_candidatura.get("exemplo", false)):
		detalhe += " É uma chamada de treino: nada é registrado."
	else:
		detalhe += " O resultado vai para o processo seletivo e não dá para voltar à chamada."
	_confirmacao_texto.text = detalhe
	_confirmacao.show()
	var painel: PanelContainer = _confirmacao.get_node("Painel")
	painel.reset_size()
	painel.position = ((_confirmacao.size - painel.size) / 2.0).floor()
	_ficar.grab_focus()


func _fechar_confirmacao() -> void:
	_confirmacao.hide()
	if _acao.visible:
		_acao.grab_focus()
	elif _teclado and not _botoes.is_empty() and _rolagem.visible:
		_botoes[0].grab_focus()


func _confirmar_desligar() -> void:
	if not _confirmacao.visible:
		return
	_confirmacao.hide()
	if _fase == "conectando":
		_conexao.hide()
	DialogoEntrevista.encerrar(_sessao)
	_finalizar()


func _finalizar() -> void:
	if _fase == "encerramento":
		return
	_aguardando = ""
	if bool(_candidatura.get("exemplo", false)):
		DialogoEntrevista.encerrar(_sessao)
	else:
		DialogoEntrevista.registrar(Game.state, _sessao)
		Simulation.avancar_tempo(Game.state, MINUTOS_GASTOS)
		Game.salvar()
	_estado_final = DialogoEntrevista.estado_final(Game.state, _sessao)
	var aprovado := DialogoEntrevista.aprovado(_sessao)
	for b in _botoes:
		b.disabled = true
	_aplicar_fase("encerramento")
	_completar_tweens_barras()
	_barra_impressao.value = DialogoEntrevista.nota(_sessao)
	_barra_nervoso.value = int(_sessao["nervoso"])
	_numero_impressao.text = _numero(int(_barra_impressao.value))
	_numero_nervoso.text = _numero(int(_barra_nervoso.value))
	var desconto := int(_sessao["impressao"]) - DialogoEntrevista.nota(_sessao)
	_penalidade.visible = desconto > 0
	_penalidade.text = "Nervoso alto: −%d" % desconto if desconto > 0 else ""
	var status := _textos_do_status(_estado_final)
	_status_titulo.text = status[0]
	_status_texto.text = status[1]
	_status_titulo.add_theme_color_override("font_color", Paleta.VERDE if _estado_final == "proposta" else (Paleta.ROSA if _estado_final == "reprovada" else Paleta.AMARELO))
	_rostos("aprovado" if aprovado else "reprovado")
	_reagir(5 if aprovado else -3)
	_falar(_legenda, "%s: %s" % [_recrutador["nome"], _recrutador["aprovado"] if aprovado else _recrutador["reprovado"]], _quadro_entrevistador)
	_traducao.text = DialogoEntrevista.traducao(_sessao)
	_recolocar()
	_progresso.text = ("Você desligou depois de %d de %d" if bool(_sessao["encerrada_antes"]) else "Respondidas %d de %d") % [DialogoEntrevista.respondidas(_sessao), int(_sessao["total"])]
	_mostrar_acao("Voltar ao Linkadão ›")
	_acao.grab_focus()


## Status vem do domínio (etapa da candidatura). Nunca "Contratado": isso só acontece
## ao aceitar a proposta no celular.
func _textos_do_status(estado: String) -> Array:
	match estado:
		"proposta":
			return ["Aprovado na entrevista", "Proposta nas Mensagens. Contrato só se você aceitar."]
		"reprovada":
			return ["Não seguiu no processo", "O retorno do RH está nas Mensagens."]
		"exemplo":
			return ["Chamada de treino", "Nada foi registrado no Linkadão."]
	return ["Resultado não registrado", "A candidatura já não estava na etapa de entrevista."]


func _exit_tree() -> void:
	Game.retomar(Game.MOTIVO_ENTREVISTA)


func _sair(para_o_linkadao: bool) -> void:
	if _saindo:
		return
	_saindo = true
	if para_o_linkadao:
		Game.retorno_celular = {"app": "vagas", "aba": "candidaturas", "candidatura": str(_candidatura.get("id", ""))}
	Transicao.ir_para(CENA_CASA)


# ---------- Microfone e câmera (só na tela) ----------

func _alternar_microfone() -> void:
	_microfone = not _microfone
	_botao_microfone.icon = TemaEntrevistaV2.textura("icone_microfone" if _microfone else "icone_microfone_off")
	_botao_microfone.tooltip_text = "Microfone ligado (simulado)" if _microfone else "Microfone mudo (simulado)"
	_atualizar_camera()


func _alternar_camera() -> void:
	_camera = not _camera
	_botao_camera.icon = TemaEntrevistaV2.textura("icone_camera" if _camera else "icone_camera_off")
	_botao_camera.tooltip_text = "Câmera ligada (simulada)" if _camera else "Câmera desligada (simulada)"
	_atualizar_camera()


func _atualizar_camera() -> void:
	var desligada: ColorRect = _quadro_jogador["desligada"]
	desligada.visible = not _camera
	(_quadro_jogador["busto"] as Control).visible = _camera
	(_quadro_jogador["fundo"] as Control).visible = _camera
	(_quadro_jogador["mudo"] as Control).visible = not _microfone


# ---------- Fala, barras e rostos ----------

func _falar(rotulo: Label, texto: String, quem: Dictionary) -> void:
	_completar_fala()
	rotulo.text = texto
	rotulo.visible_ratio = 1.0
	_recolocar()
	_vez += 1
	var vez := _vez
	var figura: FiguraPersonagem = quem["figura"]
	(_quadro_jogador["figura"] as FiguraPersonagem).parar_fala()
	(_quadro_entrevistador["figura"] as FiguraPersonagem).parar_fala()
	if Settings.reduzir_movimento:
		return
	var total := texto.length()
	var duracao := total / LETRAS_POR_SEGUNDO
	rotulo.visible_characters = 0
	figura.comecar_fala(duracao)
	_tween_fala = create_tween()
	_tween_fala.tween_property(rotulo, "visible_characters", total, duracao)
	_tween_fala.finished.connect(func() -> void:
		if vez == _vez:
			rotulo.visible_ratio = 1.0
			figura.parar_fala()
	, CONNECT_ONE_SHOT)


func _completar_fala() -> void:
	if _tween_fala and _tween_fala.is_valid():
		_tween_fala.kill()
	for l in [_legenda, _fala_texto]:
		if l:
			l.visible_ratio = 1.0
	if not _quadro_entrevistador.is_empty():
		(_quadro_entrevistador["figura"] as FiguraPersonagem).parar_fala()


func _animar_barras() -> void:
	_completar_tweens_barras()
	if Settings.reduzir_movimento:
		_barra_impressao.value = int(_sessao["impressao"])
		_barra_nervoso.value = int(_sessao["nervoso"])
		return
	_tween_barras = create_tween().set_parallel()
	_tween_barras.tween_property(_barra_impressao, "value", float(_sessao["impressao"]), TEMPO_BARRA)
	_tween_barras.tween_property(_barra_nervoso, "value", float(_sessao["nervoso"]), TEMPO_BARRA)


func _completar_tweens_barras() -> void:
	if _tween_barras and _tween_barras.is_valid():
		_tween_barras.kill()
		_barra_impressao.value = int(_sessao["impressao"])
		_barra_nervoso.value = int(_sessao["nervoso"])


func _rostos(momento: String) -> void:
	var pessoa: FiguraPersonagem = _quadro_entrevistador["figura"]
	var voce: FiguraPersonagem = _quadro_jogador["figura"]
	pessoa.resetar_expressao()
	voce.resetar_expressao()
	if momento == "aprovado":
		pessoa.definir_expressao("feliz")
		voce.definir_expressao("feliz")
		return
	if momento == "reprovado":
		pessoa.definir_expressao("entediado")
		voce.definir_expressao("desesperado")
		return
	pessoa.definir_expressao(Expressoes.do_cargo(str(_recrutador.get("cargo", ""))))
	var cansado := Game.state.energia < ProcessoSeletivo.ENERGIA_CANSADO or int(_sessao["nervoso"]) >= ProcessoSeletivo.NERVOSO_LIMITE
	voce.definir_expressao("cansado" if cansado else "concentrado")


## Resposta forte: acena. Fraca: balança a cabeça. Média: nada. Sem animação com
## "Reduzir movimento"; a expressão muda igual.
func _reagir(delta: int) -> void:
	var pessoa: FiguraPersonagem = _quadro_entrevistador["figura"]
	var voce: FiguraPersonagem = _quadro_jogador["figura"]
	if delta >= 3:
		pessoa.definir_expressao("feliz")
		voce.definir_expressao("feliz")
	elif delta <= 0:
		pessoa.definir_expressao("irritado")
		voce.definir_expressao("confuso")
	if Settings.reduzir_movimento or (delta > 0 and delta < 3):
		return
	var busto: Control = _quadro_entrevistador["busto"]
	var k := float(_quadro_entrevistador.get("escala", 1))
	if _tween_corpo and _tween_corpo.is_valid():
		_tween_corpo.kill()
	busto.position = Vector2.ZERO
	_tween_corpo = create_tween()
	for i in 4:
		var passo := Vector2(0, k) if delta >= 3 else Vector2(k if i % 2 == 0 else -k, 0)
		_tween_corpo.tween_callback(func(): busto.position = passo if i % 2 == 0 or delta < 3 else Vector2.ZERO)
		_tween_corpo.tween_interval(0.14)
	_tween_corpo.tween_callback(func(): busto.position = Vector2.ZERO)
