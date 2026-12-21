class_name CinematicaChegada
extends Control
## Camada temporária da introdução de uma nova partida, por cima da quitinete jogável.
## Não desenha cenário nem moradores: acompanha a chegada de Moradores (porta, entrada,
## pet, porta fechando) e só põe faixas, legendas, o aviso do Linkadão e os botões.
## O relógio fica parado enquanto ela existe; a casa libera o jogo no sinal `concluida`.
## Pular encerra na hora. Continuar aparece quando a chegada termina.

signal concluida(pulou: bool)

const FAIXA_TOPO := 26.0
const FAIXA_BASE := 34.0
const ENTRADA := 0.35
const SAIDA := 0.35
const TEMPO_LEGENDA := 2.4 # modo sem circulação: cada legenda fica esse tempo
const TEXTO_ABERTURA := "Enfim, seu primeiro lar. Pequeno, mas o boleto é grande."

var _moradores: Moradores
var _state: GameState
var _fase := "chegando" # chegando, final, saindo
var _modo := "moradores" # moradores: segue a chegada; estatico: caminhada desligada
var _relogio := 0.0
var _falou_pet := false
var _cortou := false
var _tween_legenda: Tween

var _topo: ColorRect
var _base: ColorRect
var _corte: ColorRect
var _legenda: Label
var _aviso: PanelContainer
var _texto_aviso: Label
var _pular: Button
var _continuar: Button


func iniciar(moradores: Moradores, s: GameState) -> void:
	_moradores = moradores
	_state = s
	# Com circulação na casa, a camada segue a chegada de Moradores (mesmo quando
	# "Reduzir movimento" já a encerrou no mesmo quadro). Sem circulação, só legendas.
	_modo = "moradores" if moradores != null and moradores.circulacao_casa else "estatico"
	_montar()
	_legenda.text = TEXTO_ABERTURA
	if _sem_movimento():
		_topo.position.y = 0.0
		_base.position.y = size.y - FAIXA_BASE
	else:
		var t := create_tween().set_parallel()
		t.tween_property(_topo, "position:y", 0.0, ENTRADA).from(-FAIXA_TOPO)
		t.tween_property(_base, "position:y", size.y - FAIXA_BASE, ENTRADA).from(size.y)
		_legenda.modulate.a = 0.0
		t.tween_property(_legenda, "modulate:a", 1.0, ENTRADA)
	_pular.grab_focus()
	# Com "Reduzir movimento" a chegada já terminou no mesmo quadro.
	if _modo == "moradores" and not _moradores.em_chegada():
		_ir_para_final()


func fase() -> String:
	return _fase


func legenda() -> String:
	return _legenda.text


func texto_aviso() -> String:
	return _texto_aviso.text


func aviso_visivel() -> bool:
	return _aviso.visible


func continuar_visivel() -> bool:
	return _continuar.visible


func pular() -> void:
	if _fase == "saindo":
		return
	if _moradores != null and _moradores.em_chegada():
		_moradores.pular_chegada()
	_liberar(true)


func continuar() -> void:
	if _fase != "final":
		return
	_liberar(false)


## Avanço manual para os verificadores (o _process faz o mesmo a cada quadro).
func passo(delta: float) -> void:
	_process(delta)


func _process(delta: float) -> void:
	if _fase != "chegando":
		return
	_relogio += delta
	if _modo == "estatico":
		if not _falou_pet and _relogio >= TEMPO_LEGENDA:
			_falou_pet = true
			var fala := fala_do_pet(_state.pet)
			if fala != "":
				_trocar_legenda(fala)
				return
			_relogio = TEMPO_LEGENDA * 2.0
		if _relogio >= TEMPO_LEGENDA * 2.0:
			_ir_para_final()
		return
	var etapa := _moradores.estado_chegada()
	if etapa == "revelando" and not _cortou:
		_cortou = true
		_fazer_corte()
	if not _falou_pet and (etapa == "entrando_pet" or (etapa == "fechando" and str(_state.pet.get("tipo", "")) == "peixe")):
		_falou_pet = true
		var fala := fala_do_pet(_state.pet)
		if fala != "":
			_trocar_legenda(fala)
	if not _moradores.em_chegada():
		_ir_para_final()


func _unhandled_input(event: InputEvent) -> void:
	if _fase == "saindo":
		return
	if event.is_action_pressed("ui_cancel"):
		if _fase == "final":
			continuar()
		else:
			pular()
		get_viewport().set_input_as_handled()


## Textos com os valores reais da partida. Nada de número fixo.
static func fala_do_pet(pet: Dictionary) -> String:
	if pet.is_empty():
		return ""
	var nome := str(pet.get("nome", "")).strip_edges()
	if nome == "":
		nome = str(Catalogo.raca(pet["tipo"], pet["raca"]).get("nome", "pet"))
	if pet["tipo"] == "peixe":
		return "O aquário do %s já está no lugar." % nome
	return "%s entrou logo atrás e já escolheu o canto dele." % nome


static func texto_contas(s: GameState) -> String:
	var dias := maxi(0, s.proximo_aluguel - s.dia)
	var prazo := "vence hoje" if dias == 0 else ("vence amanhã" if dias == 1 else "vence em %d dias" % dias)
	return "%s na conta. Aluguel de %s %s." % [
		Finance.formatar_curto(s.saldo, s.moeda), Finance.formatar_curto(s.aluguel, s.moeda), prazo]


static func texto_linkadao(s: GameState) -> String:
	var n := s.vagas.size()
	if n == 0:
		return "Nenhuma vaga aberta agora. Até o mercado tirou folga."
	return "%d vaga%s aberta%s pra você. O mercado não espera o aluguel vencer." % [n, "" if n == 1 else "s", "" if n == 1 else "s"]


func _ir_para_final() -> void:
	if _fase != "chegando":
		return
	_fase = "final"
	# Personagem parado olhando a cena até o Continuar: a rotina autônoma só volta na liberação.
	if _moradores != null:
		_moradores.controle_liberado = false
	_trocar_legenda(texto_contas(_state))
	_texto_aviso.text = texto_linkadao(_state)
	_aviso.show()
	_pular.hide()
	_continuar.show()
	_continuar.grab_focus()
	var som := get_node_or_null("/root/Som")
	if som != null and som.has_method("vibrar"):
		som.vibrar()
	if _sem_movimento():
		return
	var y := _aviso.position.y
	var t := create_tween()
	t.tween_property(_aviso, "position:y", y, 0.28).from(y - 18.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_aviso.modulate.a = 0.0
	create_tween().tween_property(_aviso, "modulate:a", 1.0, 0.2)
	# O celular vibra: duas tremidinhas e para, para não brigar com a leitura.
	var x := _aviso.position.x
	var v := create_tween()
	v.tween_interval(0.3)
	for i in 2:
		v.tween_property(_aviso, "position:x", x - 2.0, 0.05)
		v.tween_property(_aviso, "position:x", x + 2.0, 0.05)
	v.tween_property(_aviso, "position:x", x, 0.05)


func _liberar(pulou: bool) -> void:
	if _fase == "saindo":
		return
	_fase = "saindo"
	_pular.hide()
	_continuar.hide()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _moradores != null and not _moradores.em_chegada():
		_moradores.controle_liberado = true
	concluida.emit(pulou)
	if _sem_movimento():
		queue_free()
		return
	var t := create_tween().set_parallel()
	t.tween_property(_topo, "position:y", -FAIXA_TOPO, SAIDA)
	t.tween_property(_base, "position:y", size.y, SAIDA)
	t.tween_property(_legenda, "modulate:a", 0.0, SAIDA * 0.6)
	t.tween_property(_aviso, "modulate:a", 0.0, SAIDA * 0.6)
	t.tween_property(_corte, "color:a", 0.0, SAIDA * 0.6)
	t.chain().tween_callback(queue_free)


## O texto troca na hora (sem corrida entre duas legendas); só o brilho anima.
func _trocar_legenda(texto: String) -> void:
	if _tween_legenda != null:
		_tween_legenda.kill()
		_tween_legenda = null
	_legenda.text = texto
	if _sem_movimento():
		_legenda.modulate.a = 1.0
		return
	_legenda.modulate.a = 0.0
	_tween_legenda = create_tween()
	_tween_legenda.tween_property(_legenda, "modulate:a", 1.0, 0.24)


## Escurece e clareia no tempo de Moradores.DURACAO_CORTE. No meio do escuro
## Moradores coloca o personagem dentro; a passagem não é encenada.
func _fazer_corte() -> void:
	var meio := Moradores.DURACAO_CORTE * 0.5
	var t := create_tween()
	t.tween_property(_corte, "color:a", 1.0, meio * 0.8)
	t.tween_interval(meio * 0.4)
	t.tween_property(_corte, "color:a", 0.0, meio)


func _sem_movimento() -> bool:
	var configs := get_node_or_null("/root/Settings")
	return configs != null and bool(configs.get("reduzir_movimento"))


func _montar() -> void:
	name = "CinematicaChegada"
	# Âncoras no canto e tamanho explícito: as faixas e o aviso usam o tamanho já aqui.
	if get_parent() is Control:
		size = (get_parent() as Control).size
	if size.x <= 0.0:
		size = Vector2(844, 390)
	mouse_filter = Control.MOUSE_FILTER_STOP # nada do mundo nem o celular responde durante a introdução

	_corte = ColorRect.new()
	_corte.name = "Corte"
	_corte.color = Color(Paleta.TINTA, 0.0)
	_corte.set_anchors_preset(Control.PRESET_FULL_RECT)
	_corte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_corte)

	_topo = ColorRect.new()
	_topo.name = "FaixaTopo"
	_topo.color = Paleta.TINTA
	_topo.size = Vector2(size.x, FAIXA_TOPO)
	_topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_topo)

	_base = ColorRect.new()
	_base.name = "FaixaBase"
	_base.color = Paleta.TINTA
	_base.size = Vector2(size.x, FAIXA_BASE)
	_base.position = Vector2(0, size.y - FAIXA_BASE)
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_base)

	_legenda = Label.new()
	_legenda.name = "Legenda"
	_legenda.add_theme_font_size_override("font_size", 17)
	_legenda.add_theme_color_override("font_color", Paleta.PAPEL)
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.clip_text = true
	_legenda.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_legenda.position = Vector2(16, 0)
	_legenda.size = Vector2(size.x - 16 - 132, FAIXA_BASE)
	_legenda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.add_child(_legenda)

	_pular = EstiloLinkadao.botao("Pular ▶", false, 14)
	_pular.name = "Pular"
	_pular.position = Vector2(size.x - 112, 3)
	_pular.size = Vector2(100, FAIXA_BASE - 6)
	_pular.pressed.connect(pular)
	_base.add_child(_pular)

	_continuar = EstiloLinkadao.botao("Continuar ▶", true, 14)
	_continuar.name = "Continuar"
	_continuar.position = Vector2(size.x - 128, 3)
	_continuar.size = Vector2(116, FAIXA_BASE - 6)
	_continuar.pressed.connect(continuar)
	_continuar.hide()
	_base.add_child(_continuar)

	# Aviso do Linkadão no canto superior esquerdo: longe do rosto, que fica no centro do piso.
	_aviso = PanelContainer.new()
	_aviso.name = "AvisoLinkadao"
	_aviso.add_theme_stylebox_override("panel", EstiloLinkadao.caixa(Paleta.PAPEL, Paleta.TINTA, 3, 8))
	_aviso.position = Vector2(12, FAIXA_TOPO + 8)
	_aviso.custom_minimum_size = Vector2(300, 0)
	_aviso.size = Vector2(300, 0)
	_aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.hide()
	add_child(_aviso)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 2)
	linhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aviso.add_child(linhas)
	var cabeca := HBoxContainer.new()
	cabeca.add_theme_constant_override("separation", 6)
	cabeca.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linhas.add_child(cabeca)
	var marca := EstiloLinkadao.textura("marca")
	if marca != null:
		var logo := TextureRect.new()
		logo.texture = marca
		logo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.custom_minimum_size = Vector2(marca.get_width(), marca.get_height()).min(Vector2(110, 22))
		logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cabeca.add_child(logo)
	else:
		cabeca.add_child(EstiloLinkadao.rotulo("Linkadão", 16, Paleta.AZUL))
	cabeca.add_child(EstiloLinkadao.rotulo("agora", 13, Paleta.TINTA))
	_texto_aviso = EstiloLinkadao.rotulo("", 15, Paleta.TINTA, true)
	_texto_aviso.custom_minimum_size = Vector2(284, 0)
	linhas.add_child(_texto_aviso)
