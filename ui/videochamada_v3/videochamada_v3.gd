extends Control
class_name VideochamadaV3
## Videochamada V3: apresentação reutilizável das reuniões do expediente (daily, onboarding,
## conversa sobre ausência/atraso, call rápida do colega). Adaptado da prova do pacote
## `vida-de-dev-videochamada-v3` ao jogo: tema da Entrevista V2 (VT323, 9-slices aprovados),
## cores da Paleta e cenários recortados por TemaEntrevistaV2.cenario.
##
## Só apresenta. Quem decide resposta, penalidade, relógio e transição é o controlador
## (ui/videochamada_trabalho.gd → Game.acao_trabalho → Trabalho). Esta cena não escreve no
## estado, não pausa a árvore e não muda process_mode.
##
## Medidas em referencia/videochamada_v3/layout.json (viewport lógico 844×390).

signal resposta_escolhida(id: String)
signal microfone_alterado(ligado: bool)
signal camera_alterada(ligada: bool)
signal encerrar_solicitado
signal encerramento_confirmado

## Fonte da interface. Injete antes de add_child; sem ela, herda VT323 do tema.
@export var fonte_ui: Font

const BASE := Vector2(844, 390)
const R_CABECALHO := Rect2(8, 8, 828, 39)
const R_TITULO := Rect2(19, 13, 300, 27)
const R_HORARIO := Rect2(327, 13, 260, 27)
const R_AO_VIVO := Rect2(591, 13, 234, 27)
const DIVISOR_CABECALHO_Y := 47
const R_PRINCIPAL := Rect2(19, 58, 330, 156)
const R_JOGADOR := Rect2(19, 222, 161, 108)
const R_COLEGA := Rect2(188, 222, 161, 108)
const R_SECUNDARIA_DUAS := Rect2(19, 222, 330, 108)
const R_FALANTE := Rect2(373, 56, 452, 24)
const R_FALA := Rect2(373, 84, 452, 83)
const R_FALA_SCROLL := Rect2(9, 6, 434, 71) # local ao painel da fala
const R_RESPOSTAS := Rect2(368, 174, 457, 156)
const DIVISOR_RODAPE_Y := 341
const R_MICROFONE := Rect2(19, 350, 48, 31)
const R_CAMERA := Rect2(75, 350, 48, 31)
const R_ENCERRAR := Rect2(131, 350, 48, 31)
const R_INSTRUCAO := Rect2(199, 350, 626, 31)

const LEGENDA_ALTURA := 22
const LEGENDA_MARGEM := 8
const FONTE_TITULO := 19
const FONTE_FALA := 17
const FONTE_APARTE := 15
const FONTE_RESPOSTA := 17
const FONTE_LEGENDA := 15
const RESPOSTA_MIN := 42
const RESPOSTA_GAP := 7
## Margens internas do 9-slice RespostaV2 (10 + 10) e reserva da barra de rolagem.
const RESPOSTA_MARGEM_H := 20
const RESPOSTA_MARGEM_V := 12
const RESERVA_ROLAGEM := 12

var _sala: Control
var _titulo: Label
var _horario: Label
var _falante: Label
var _fala_painel: PanelContainer
var _scroll_fala: ScrollContainer
var _fala_lista: VBoxContainer
var _fala: Label
var _aparte: Label
var _scroll_respostas: ScrollContainer
var _respostas: VBoxContainer
var _cameras: Control
var _instrucao: Label
var _microfone: Button
var _camera: Button
var _encerrar: Button
var _confirmacao: Control
var _confirmacao_texto: Label
var _confirmacao_sair: Button
var _confirmacao_voltar: Button
var _tiles: Dictionary = {}
var _botoes: Array[Button] = []
var _bloqueado := false
var _mic := true
var _cam := true
var _encerrar_livre := true
var _motivo_encerrar := ""


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP # a reunião é exclusiva: nada por trás recebe toque
	TemaEntrevistaV2.aplicar(self)
	if fonte_ui != null:
		theme.default_font = fonte_ui
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sala = Control.new()
	_sala.name = "Sala"
	_sala.clip_contents = true
	_sala.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sala)
	_colocar(_sala, Rect2(Vector2.ZERO, BASE))
	var fundo := ColorRect.new()
	fundo.name = "Fundo"
	fundo.color = Paleta.FUNDO_TERMINAL
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sala.add_child(fundo)
	_colocar(fundo, Rect2(Vector2.ZERO, BASE))
	_montar_cabecalho()
	_cameras = Control.new()
	_cameras.name = "Cameras"
	_cameras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sala.add_child(_cameras)
	_colocar(_cameras, Rect2(Vector2.ZERO, BASE))
	_montar_fala()
	_montar_respostas()
	_divisor(DIVISOR_RODAPE_Y, "DivisorRodape")
	_montar_rodape()
	_montar_confirmacao()


func _colocar(c: Control, r: Rect2) -> void:
	c.position = r.position
	c.size = r.size


func _rotulo(pai: Control, nome: String, r: Rect2, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.name = nome
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	_colocar(l, r)
	return l


func _linha(pai: Control, nome: String, r: Rect2) -> ColorRect:
	var linha := ColorRect.new()
	linha.name = nome
	linha.color = Color(Paleta.LILAS, 0.6)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(linha)
	_colocar(linha, r)
	return linha


func _divisor(y: int, nome: String) -> void:
	_linha(_sala, nome, Rect2(8, y, 828, 1))


func _montar_cabecalho() -> void:
	_titulo = _rotulo(_sala, "Titulo", R_TITULO, FONTE_TITULO, Paleta.PAPEL)
	_linha(_sala, "SeparadorTitulo", Rect2(R_TITULO.end.x + 3, R_TITULO.position.y + 3, 1, R_TITULO.size.y - 6))
	_horario = _rotulo(_sala, "Horario", R_HORARIO, FONTE_TITULO, Paleta.AMARELO)
	_horario.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_linha(_sala, "SeparadorHorario", Rect2(R_HORARIO.end.x + 1, R_HORARIO.position.y + 3, 1, R_HORARIO.size.y - 6))
	var ao_vivo := _rotulo(_sala, "AoVivo", R_AO_VIVO, FONTE_TITULO, Paleta.PAPEL)
	ao_vivo.text = "AO VIVO"
	ao_vivo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var icone := TextureRect.new()
	icone.name = "IconeAoVivo"
	icone.texture = TemaEntrevistaV2.textura("icone_ao_vivo")
	icone.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sala.add_child(icone)
	var largura := _medir("AO VIVO", FONTE_TITULO)
	_colocar(icone, Rect2(R_AO_VIVO.end.x - largura - 26, R_AO_VIVO.position.y, 20, R_AO_VIVO.size.y))
	_divisor(DIVISOR_CABECALHO_Y, "DivisorCabecalho")


func _montar_fala() -> void:
	_falante = _rotulo(_sala, "Falante", R_FALANTE, FONTE_FALA, Paleta.VERDE)
	_fala_painel = PanelContainer.new()
	_fala_painel.name = "Fala"
	_fala_painel.theme_type_variation = "CaixaV2"
	_fala_painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sala.add_child(_fala_painel)
	_colocar(_fala_painel, R_FALA)
	# O PanelContainer reposicionaria o filho; a rolagem fica num Control solto, no retângulo do layout.
	var interno := Control.new()
	interno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fala_painel.add_child(interno)
	_scroll_fala = ScrollContainer.new()
	_scroll_fala.name = "FalaScroll"
	_scroll_fala.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_fala.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_sala.add_child(_scroll_fala)
	_colocar(_scroll_fala, Rect2(R_FALA.position + R_FALA_SCROLL.position, R_FALA_SCROLL.size))
	_fala_lista = VBoxContainer.new()
	_fala_lista.name = "FalaLista"
	_fala_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_fala_lista.add_theme_constant_override("separation", 2)
	_scroll_fala.add_child(_fala_lista)
	_fala = _texto_longo("Texto", FONTE_FALA, Paleta.PAPEL)
	_fala_lista.add_child(_fala)
	_aparte = _texto_longo("Aparte", FONTE_APARTE, Paleta.CINZA_CLARO)
	_fala_lista.add_child(_aparte)


func _texto_longo(nome: String, tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.name = nome
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	l.clip_text = false
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _montar_respostas() -> void:
	_scroll_respostas = ScrollContainer.new()
	_scroll_respostas.name = "Respostas"
	_scroll_respostas.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll_respostas.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll_respostas.follow_focus = true
	_sala.add_child(_scroll_respostas)
	_colocar(_scroll_respostas, R_RESPOSTAS)
	_respostas = VBoxContainer.new()
	_respostas.name = "Alternativas"
	_respostas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_respostas.add_theme_constant_override("separation", RESPOSTA_GAP)
	_scroll_respostas.add_child(_respostas)


func _montar_rodape() -> void:
	_microfone = _botao_chamada("Microfone", R_MICROFONE, "icone_microfone", "Microfone ligado (simulado)", "IconeV2")
	_camera = _botao_chamada("Camera", R_CAMERA, "icone_camera", "Câmera ligada (simulada)", "IconeV2")
	_encerrar = _botao_chamada("Encerrar", R_ENCERRAR, "icone_encerrar", "Encerrar chamada", "EncerrarV2")
	_microfone.pressed.connect(_alternar_microfone)
	_camera.pressed.connect(_alternar_camera)
	_encerrar.pressed.connect(_pedir_encerrar)
	_instrucao = _rotulo(_sala, "Instrucao", R_INSTRUCAO, 16, Paleta.PAPEL)
	_instrucao.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_instrucao.text = "Escolha sua resposta"


func _botao_chamada(nome: String, r: Rect2, icone: String, dica: String, variacao: String) -> Button:
	var b := Button.new()
	b.name = nome
	b.theme_type_variation = variacao
	b.icon = TemaEntrevistaV2.textura(icone)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.tooltip_text = dica
	_sala.add_child(b)
	_colocar(b, r)
	return b


func _montar_confirmacao() -> void:
	_confirmacao = Control.new()
	_confirmacao.name = "Confirmacao"
	_confirmacao.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_confirmacao)
	_colocar(_confirmacao, Rect2(Vector2.ZERO, BASE))
	var sombra := ColorRect.new()
	sombra.color = Color(Paleta.TINTA, 0.6)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirmacao.add_child(sombra)
	_colocar(sombra, Rect2(Vector2.ZERO, BASE))
	var caixa := PanelContainer.new()
	caixa.name = "Caixa"
	caixa.theme_type_variation = "PainelV2"
	_confirmacao.add_child(caixa)
	_colocar(caixa, Rect2(222, 115, 400, 160))
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 10)
	caixa.add_child(lista)
	_confirmacao_texto = _texto_longo("Texto", FONTE_FALA, Paleta.PAPEL)
	_confirmacao_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_confirmacao_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lista.add_child(_confirmacao_texto)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 10)
	lista.add_child(botoes)
	_confirmacao_voltar = Button.new()
	_confirmacao_voltar.name = "Voltar"
	_confirmacao_voltar.theme_type_variation = "SecundarioV2"
	_confirmacao_voltar.custom_minimum_size = Vector2(0, 34)
	_confirmacao_voltar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirmacao_voltar.pressed.connect(fechar_confirmacao)
	botoes.add_child(_confirmacao_voltar)
	_confirmacao_sair = Button.new()
	_confirmacao_sair.name = "Sair"
	_confirmacao_sair.theme_type_variation = "PerigoV2"
	_confirmacao_sair.custom_minimum_size = Vector2(0, 34)
	_confirmacao_sair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_confirmacao_sair.pressed.connect(_confirmar_saida)
	botoes.add_child(_confirmacao_sair)
	_confirmacao.hide()


func _fonte() -> Font:
	if fonte_ui != null:
		return fonte_ui
	if theme != null and theme.default_font != null:
		return theme.default_font
	return ThemeDB.fallback_font


func _medir(texto: String, tamanho: int) -> float:
	return _fonte().get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x


func _altura_texto(texto: String, largura: float, tamanho: int) -> float:
	if texto.is_empty():
		return 0.0
	return ceilf(_fonte().get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, largura, tamanho).y)


# ---------- API ----------

## Participantes em ordem: principal, jogador, colega opcional (2 ou 3).
## Cada um: {id, nome, cargo?, cenario?: String (id de TemaEntrevistaV2.CENARIOS) ou Texture2D,
## camera?: bool}. Com dois, a segunda câmera usa toda a largura da coluna.
func configurar(tipo: String, empresa: String, hora: String, minutos: int, participantes: Array) -> void:
	_titulo.text = "%s • %s" % [tipo.to_upper(), empresa.to_upper()]
	_titulo.tooltip_text = "%s • %s" % [tipo, empresa]
	definir_horario(hora, minutos)
	for filho in _cameras.get_children():
		_cameras.remove_child(filho)
		filho.queue_free()
	_tiles.clear()
	if participantes.size() < 2 or participantes.size() > 3:
		push_error("VideochamadaV3: 2 ou 3 participantes; recebeu %d." % participantes.size())
		return
	var rects: Array[Rect2] = [R_PRINCIPAL, R_JOGADOR, R_COLEGA]
	if participantes.size() == 2:
		rects[1] = R_SECUNDARIA_DUAS
	for i in participantes.size():
		_criar_tile(participantes[i], rects[i])
	fechar_confirmacao()
	definir_encerrar(true)


func definir_horario(hora: String, minutos: int) -> void:
	_horario.text = "%s • %d min" % [hora, minutos]


## Reunião obrigatória: o botão fica desligado e o motivo aparece no rodapé.
func definir_encerrar(livre: bool, motivo: String = "") -> void:
	_encerrar_livre = livre
	_motivo_encerrar = motivo
	if _encerrar != null:
		_encerrar.disabled = not livre
		_encerrar.tooltip_text = "Encerrar chamada" if livre else motivo
	if _instrucao != null:
		_instrucao.text = "Escolha sua resposta" if livre or motivo.is_empty() else motivo
		_instrucao.tooltip_text = _instrucao.text


func encerrar_livre() -> bool:
	return _encerrar_livre


## Contêiner vazio e recortado do quadro (o controlador põe a figura aqui).
func slot_camera(id: String) -> Control:
	return _tiles[id]["visual"] as Control if _tiles.has(id) else null


## Área do quadro livre da legenda, em coordenadas locais do slot.
func area_retrato(id: String) -> Vector2:
	if not _tiles.has(id):
		return Vector2.ZERO
	var tam: Vector2 = (_tiles[id]["tile"] as Control).size
	return Vector2(tam.x, tam.y - LEGENDA_ALTURA)


func tile(id: String) -> Control:
	return _tiles[id]["tile"] as Control if _tiles.has(id) else null


func legenda(id: String) -> Label:
	return _tiles[id]["legenda"] as Label if _tiles.has(id) else null


func ids() -> Array[String]:
	var r: Array[String] = []
	for k in _tiles:
		r.append(str(k))
	return r


## Borda discreta em quem fala; ninguém se move.
func destacar(id: String) -> void:
	for chave in _tiles:
		(_tiles[chave]["destaque"] as Control).visible = chave == id


func destacado() -> String:
	for chave in _tiles:
		if (_tiles[chave]["destaque"] as Control).visible:
			return str(chave)
	return ""


## Câmera de um participante: desligada mostra o ícone, sem escurecer a figura.
func definir_camera(id: String, ligada: bool) -> void:
	if not _tiles.has(id):
		return
	var t: Dictionary = _tiles[id]
	(t["visual"] as Control).visible = ligada
	(t["cenario"] as Control).visible = ligada
	(t["desligada"] as Control).visible = not ligada


func definir_microfone(id: String, ligado: bool) -> void:
	if _tiles.has(id):
		(_tiles[id]["mudo"] as Control).visible = not ligado


## Turno: quem fala, a fala, um aparte opcional e as opções reais {id, texto} do motor.
## A ordem das opções é a do controlador. Nenhum efeito é decidido aqui.
func mostrar_turno(falante: String, fala: String, opcoes: Array, aparte: String = "") -> void:
	_falante.text = "%s • Sua vez" % falante
	_falante.tooltip_text = _falante.text
	_fala.text = fala
	_aparte.text = aparte
	_aparte.visible = not aparte.is_empty()
	var largura := R_FALA_SCROLL.size.x - RESERVA_ROLAGEM
	_fala.custom_minimum_size = Vector2(0, _altura_texto(fala, largura, FONTE_FALA))
	_aparte.custom_minimum_size = Vector2(0, _altura_texto(aparte, largura, FONTE_APARTE))
	_scroll_fala.scroll_vertical = 0
	_scroll_respostas.scroll_vertical = 0
	for filho in _respostas.get_children():
		_respostas.remove_child(filho)
		filho.queue_free()
	_botoes.clear()
	_bloqueado = false
	var largura_resposta := R_RESPOSTAS.size.x - RESERVA_ROLAGEM - RESPOSTA_MARGEM_H
	for i in opcoes.size():
		var d: Dictionary = opcoes[i]
		var b := Button.new()
		b.name = "Resposta%d" % i
		b.theme_type_variation = "RespostaV2"
		b.text = str(d["texto"])
		b.tooltip_text = b.text
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		b.clip_text = false
		b.add_theme_font_size_override("font_size", FONTE_RESPOSTA)
		var h := _altura_texto(b.text, largura_resposta, FONTE_RESPOSTA) + RESPOSTA_MARGEM_V
		b.custom_minimum_size = Vector2(0, maxf(RESPOSTA_MIN, h))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta("opcao", str(d["id"]))
		b.pressed.connect(_selecionar.bind(str(d["id"])))
		_respostas.add_child(b)
		_botoes.append(b)
	_encadear_foco()


## Liga o fim da lista ao rodapé para o teclado chegar aos controles da chamada.
func _encadear_foco() -> void:
	if _botoes.is_empty():
		return
	var ultimo := _botoes[_botoes.size() - 1]
	ultimo.focus_neighbor_bottom = ultimo.get_path_to(_microfone)
	_microfone.focus_neighbor_top = _microfone.get_path_to(ultimo)
	_camera.focus_neighbor_top = _camera.get_path_to(ultimo)
	_encerrar.focus_neighbor_top = _encerrar.get_path_to(ultimo)
	if not _encerrar_livre:
		ultimo.focus_neighbor_bottom = ultimo.get_path_to(_microfone)


func respostas() -> Array[Button]:
	return _botoes.duplicate()


func focar_primeira() -> void:
	for b in _botoes:
		if not b.disabled:
			b.grab_focus()
			return


## Destrava as opções quando o controlador recusou a escolha (ex.: pausa manual).
func liberar_respostas() -> void:
	_bloqueado = false
	for b in _botoes:
		b.disabled = false


func bloqueado() -> bool:
	return _bloqueado


func _selecionar(id: String) -> void:
	if _bloqueado or _confirmacao.visible:
		return
	_bloqueado = true
	for b in _botoes:
		b.disabled = true
	resposta_escolhida.emit(id)


func _alternar_microfone() -> void:
	_mic = not _mic
	_microfone.icon = TemaEntrevistaV2.textura("icone_microfone" if _mic else "icone_microfone_off")
	_microfone.tooltip_text = "Microfone ligado (simulado)" if _mic else "Microfone desligado (simulado)"
	microfone_alterado.emit(_mic)


func _alternar_camera() -> void:
	_cam = not _cam
	_camera.icon = TemaEntrevistaV2.textura("icone_camera" if _cam else "icone_camera_off")
	_camera.tooltip_text = "Câmera ligada (simulada)" if _cam else "Câmera desligada (simulada)"
	camera_alterada.emit(_cam)


func microfone_ligado() -> bool:
	return _mic


func camera_ligada() -> bool:
	return _cam


# ---------- Confirmação de encerramento ----------

## O controlador decide o texto e se existe saída. rotulo_sair vazio: só "Voltar".
func pedir_confirmacao(texto: String, rotulo_sair: String, rotulo_voltar: String = "Voltar à chamada") -> void:
	_confirmacao_texto.text = texto
	_confirmacao_voltar.text = rotulo_voltar
	_confirmacao_sair.text = rotulo_sair
	_confirmacao_sair.visible = not rotulo_sair.is_empty()
	_confirmacao.show()
	_confirmacao_voltar.grab_focus()


func fechar_confirmacao() -> void:
	if _confirmacao == null or not _confirmacao.visible:
		return
	_confirmacao.hide()
	if _encerrar.is_visible_in_tree():
		_encerrar.grab_focus()


func confirmacao_aberta() -> bool:
	return _confirmacao.visible


func _confirmar_saida() -> void:
	if not _confirmacao.visible:
		return
	_confirmacao.hide()
	encerramento_confirmado.emit()


func _pedir_encerrar() -> void:
	if not _encerrar_livre:
		if _instrucao != null and not _motivo_encerrar.is_empty():
			_instrucao.text = _motivo_encerrar
		return
	encerrar_solicitado.emit()


## Esc/voltar: fecha a confirmação; sem ela, pede o encerramento ao controlador.
func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_action_pressed("ui_cancel"):
		return
	get_viewport().set_input_as_handled()
	if _confirmacao.visible:
		fechar_confirmacao()
	else:
		_pedir_encerrar()


# ---------- Quadros ----------

func _criar_tile(d: Dictionary, r: Rect2) -> void:
	var id := str(d["id"])
	var raiz := Control.new()
	raiz.name = "Camera_%s" % id
	raiz.clip_contents = true
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cameras.add_child(raiz)
	_colocar(raiz, r)
	var base := ColorRect.new()
	base.name = "Base"
	base.color = Paleta.FUNDO_TERMINAL
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(base)
	_colocar(base, Rect2(Vector2.ZERO, r.size))
	var cenario := TextureRect.new()
	cenario.name = "Cenario"
	var origem = d.get("cenario", null)
	cenario.texture = TemaEntrevistaV2.cenario(str(origem), r.size) if origem is String else origem as Texture2D
	cenario.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cenario.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	cenario.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Ilumina só o cenário. A figura permanece com modulação branca, sem alterar a pele.
	cenario.modulate = Color(1.14, 1.14, 1.12, 1.0)
	raiz.add_child(cenario)
	_colocar(cenario, Rect2(Vector2.ZERO, r.size))
	var visual := Control.new()
	visual.name = "Visual"
	visual.clip_contents = true
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(visual)
	_colocar(visual, Rect2(Vector2.ZERO, r.size))
	var desligada := ColorRect.new()
	desligada.name = "CameraDesligada"
	desligada.color = Paleta.FUNDO_TERMINAL
	desligada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(desligada)
	_colocar(desligada, Rect2(Vector2.ZERO, r.size))
	var icone := TextureRect.new()
	icone.texture = TemaEntrevistaV2.textura("icone_camera_off")
	icone.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desligada.add_child(icone)
	_colocar(icone, Rect2(0, 0, r.size.x, r.size.y - LEGENDA_ALTURA))
	desligada.hide()
	var faixa := ColorRect.new()
	faixa.name = "FaixaLegenda"
	faixa.color = Color(Paleta.FUNDO_TERMINAL, 0.85)
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(faixa)
	_colocar(faixa, Rect2(1, r.size.y - LEGENDA_ALTURA - 1, r.size.x - 2, LEGENDA_ALTURA))
	var nome := str(d.get("nome", ""))
	var cargo := str(d.get("cargo", ""))
	var completo := nome if cargo.is_empty() else "%s • %s" % [nome, cargo]
	var largura := r.size.x - LEGENDA_MARGEM * 2
	var etiqueta := _rotulo(raiz, "Legenda", Rect2(LEGENDA_MARGEM, r.size.y - LEGENDA_ALTURA - 1, largura, LEGENDA_ALTURA), FONTE_LEGENDA, Paleta.PAPEL)
	# Cargo só entra se nome e cargo couberem inteiros; o nome nunca é mutilado pelo cargo.
	etiqueta.text = completo if _medir(completo, FONTE_LEGENDA) <= largura else nome
	etiqueta.tooltip_text = completo
	etiqueta.set_meta("completo", completo)
	var mudo := TextureRect.new()
	mudo.name = "Mudo"
	mudo.texture = TemaEntrevistaV2.textura("icone_microfone_off")
	mudo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(mudo)
	_colocar(mudo, Rect2(r.size.x - 26, r.size.y - LEGENDA_ALTURA - 24, 22, 22))
	mudo.hide()
	var moldura := Panel.new()
	moldura.name = "Moldura"
	moldura.add_theme_stylebox_override("panel", TemaEntrevistaV2.nine("videomoldura", [0, 0, 0, 0]))
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(moldura)
	_colocar(moldura, Rect2(Vector2.ZERO, r.size))
	var destaque := Panel.new()
	destaque.name = "Destaque"
	var borda := StyleBoxFlat.new()
	borda.draw_center = false
	borda.border_color = Paleta.VERDE
	borda.set_border_width_all(2)
	borda.anti_aliasing = false
	destaque.add_theme_stylebox_override("panel", borda)
	destaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(destaque)
	_colocar(destaque, Rect2(Vector2.ZERO, r.size))
	destaque.hide()
	_tiles[id] = {"tile": raiz, "visual": visual, "cenario": cenario, "desligada": desligada,
		"legenda": etiqueta, "mudo": mudo, "destaque": destaque}
	if d.has("camera"):
		definir_camera(id, bool(d["camera"]))
