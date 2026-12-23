extends Control
## Quitinete: primeira cena jogável. Mostra o relógio andando (1 dia = 5 min),
## saldo e energia, deixa dormir para passar o dia e pausar.

const CENA_MENU := "res://scenes/menu/tela_inicial.tscn"
const CENA_FIM := "res://scenes/fim_de_jogo/fim_de_jogo.tscn"
const TEMPO_AVISO := 2.5
const CENA_OPCOES := preload("res://scenes/opcoes/opcoes.tscn")
const CENA_CELULAR := preload("res://scenes/celular/celular.tscn")

@onready var _noite: ColorRect = %Noite
@onready var _quarto: CompositorMoradia = %Quarto
@onready var _moradores: Moradores = %Moradores
@onready var _data: Label = %Data
@onready var _hora: Label = %Hora
@onready var _saldo: Label = %Saldo
@onready var _energia: ProgressBar = %Energia
@onready var _aviso_chip: PanelContainer = %AvisoChip
@onready var _aviso: Label = %Aviso
@onready var _pausa: Control = %Pausa
@onready var _fim_do_dia: Control = %FimDoDia
@onready var _retomar: Button = %Retomar
@onready var _dormir_agora: Button = %DormirAgora

var _tween_aviso: Tween
var _tween_vibrar: Tween
var _saude_hud: Label
var _intro: CinematicaChegada
var _gate: GateHabilidades # distribuição inicial de pontos (ADR 0015); bloqueia o jogo enquanto aberta
var _aviso_depois_do_gate := false


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # deixa rodar esta cena direto no editor (F6)
	if Consequencias.encerrado(Game.state):
		Transicao.ir_para.call_deferred(CENA_FIM)
		return
	if not Trabalho.pode_dormir(Game.state):
		Transicao.ir_para.call_deferred("res://scenes/trabalho/trabalho.tscn")
		return
	_quarto.configurar(
		"quitinete",
		CatalogoMoradiasV1.layout_inicial(),
		Game.state.regiao_grupo,
		Game.state.regiao_lugar,
		Game.state.minuto,
	)
	_moradores.pe_personagem = CatalogoMoradiasV1.pe_personagem("quitinete")
	_moradores.area_passeio = CatalogoMoradiasV1.area_passeio("quitinete")
	if str(Game.state.pet.get("tipo", "")) == "peixe":
		_moradores.canto_pet = CatalogoMoradiasV1.pe_peixe("quitinete")
	else:
		_moradores.canto_pet = CatalogoMoradiasV1.pe_pet("quitinete")
	_moradores.mostrar(Game.state.personagem, Game.state.pet)
	# A introdução de uma partida nova acontece aqui, na quitinete que segue no jogo.
	# A flag é consumida já: nem recarregar a cena nem voltar do trabalho repete a chegada.
	var introducao := Game.chegada_pendente
	Game.chegada_pendente = false
	if Settings.caminhada_casa:
		_moradores.ativar_circulacao(CatalogoMoradiasV1.layout_inicial())
		if introducao:
			_moradores.iniciar_chegada()
	var piso: Control = %PisoClique
	piso.gui_input.connect(_ao_piso)
	$Palco/ChipStatus.offset_bottom = 82.0
	_saude_hud = Label.new()
	_saude_hud.name = "SaudeHud"
	_saude_hud.theme_type_variation = "Sub"
	_saude_hud.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_saude_hud.add_theme_font_size_override("font_size", 15)
	$Palco/ChipStatus/Itens.add_child(_saude_hud)
	var trabalho := Button.new()
	trabalho.text = "Trabalhar"
	trabalho.visible = not Game.state.emprego.is_empty()
	trabalho.pressed.connect(func(): Transicao.ir_para("res://scenes/trabalho/trabalho.tscn"))
	$Palco/Botoes.add_child(trabalho)
	trabalho.name = "Trabalhar"
	_noite.visible = false
	_noite.color = Color.WHITE
	Game.tempo_mudou.connect(_atualizar)
	Game.evento.connect(_on_evento)
	%Pausar.pressed.connect(_pausar)
	%Dormir.pressed.connect(_dormir)
	%Celular.pressed.connect(_abrir_celular)
	_retomar.pressed.connect(_retomar_jogo)
	%SalvarESair.pressed.connect(_salvar_e_sair)
	%AbrirOpcoes.pressed.connect(_abrir_opcoes)
	_dormir_agora.pressed.connect(_dormir)

	_pausa.hide()
	_fim_do_dia.hide()
	_aviso_chip.hide()
	_atualizar(Game.state)
	var botao_celular: Button = %Celular
	botao_celular.resized.connect(func(): botao_celular.pivot_offset = botao_celular.size / 2.0)
	Settings.mudou.connect(_atualizar_notificacoes)
	_atualizar_notificacoes()
	if introducao:
		Game.retorno_celular = {}
		_comecar_introducao()
		return
	# Partida salva no meio da distribuição volta direto para ela, sem repetir a chegada.
	if Progressao.gate_pendente(Game.state):
		_abrir_gate(false)
		return
	_liberar_relogio()
	_retornar_ao_celular()


## Entrevista V2: "Voltar ao Linkadão" reabre o celular no app e na aba pedidos.
## A variável é transitória (não entra no save) e é consumida aqui, uma vez.
func _retornar_ao_celular() -> void:
	var retorno: Dictionary = Game.retorno_celular
	Game.retorno_celular = {}
	if retorno.is_empty() or _fim_do_dia.visible:
		return
	_abrir_celular()
	var celular = get_node_or_null("Palco/Celular")
	if celular == null:
		return
	celular.abrir_app(str(retorno.get("app", "vagas")))
	var app = celular.app()
	if app != null and retorno.has("aba") and app.has_method("trocar_aba"):
		app.trocar_aba(str(retorno["aba"]))


func _liberar_relogio() -> void:
	Game.rodando = Game.state.minuto < GameClock.FIM_DIA
	if not Game.rodando:
		_mostrar_fim_do_dia()


## Introdução: relógio parado, HUD escondido, camada de cinema por cima do palco.
## Abaixo da pausa e do fim do dia, para a pausa do celular continuar por cima.
func _comecar_introducao() -> void:
	Game.rodando = false
	for no in _hud():
		no.visible = false
	_intro = CinematicaChegada.new()
	var palco: Control = $Palco
	palco.add_child(_intro)
	palco.move_child(_intro, _pausa.get_index())
	_intro.concluida.connect(_ao_fim_da_introducao)
	_intro.iniciar(_moradores, Game.state)


func em_introducao() -> bool:
	return _intro != null


func introducao() -> CinematicaChegada:
	return _intro


func _ao_fim_da_introducao(pulou: bool) -> void:
	_intro = null
	# Concluída ou pulada, a chegada leva à distribuição inicial quando ela está pendente.
	if Progressao.gate_pendente(Game.state):
		_abrir_gate(pulou)
		return
	_liberar_casa(pulou)


## HUD de volta, relógio liberado e foco no celular: fim da chegada ou da distribuição.
func _liberar_casa(pulou: bool) -> void:
	for no in _hud():
		no.visible = true
		if not Settings.reduzir_movimento:
			no.modulate.a = 0.0
			# Espera o aviso do Linkadão sumir antes do relógio aparecer no mesmo canto.
			create_tween().tween_property(no, "modulate:a", 1.0, CinematicaChegada.SAIDA).set_delay(CinematicaChegada.SAIDA * 0.6)
	_aviso_chip.hide()
	_atualizar(Game.state)
	_atualizar_notificacoes()
	%Celular.grab_focus()
	_liberar_relogio()
	if pulou:
		_avisar("Linkadão: " + CinematicaChegada.texto_linkadao(Game.state))


## "Defina suas habilidades" sobre a quitinete escurecida. Relógio parado, HUD fora,
## celular, sono, piso e pausa por Esc bloqueados até "Começar carreira".
func _abrir_gate(pulou: bool) -> void:
	Game.rodando = false
	_moradores.cancelar_rotas()
	for no in _hud():
		no.visible = false
	_aviso_chip.hide()
	_aviso_depois_do_gate = pulou
	_gate = GateHabilidades.new()
	var palco: Control = $Palco
	palco.add_child(_gate)
	# Abaixo da pausa e do fim do dia: a pausa do sistema continua por cima.
	palco.move_child(_gate, _pausa.get_index())
	_gate.concluido.connect(_ao_fim_do_gate)


func _ao_fim_do_gate() -> void:
	if _gate:
		_gate.queue_free()
	_gate = null
	_liberar_casa(_aviso_depois_do_gate)


func em_gate() -> bool:
	return _gate != null


func gate() -> GateHabilidades:
	return _gate


func _hud() -> Array[Control]:
	var nos: Array[Control] = []
	for caminho in ["Palco/ChipTempo", "Palco/ChipStatus", "Palco/Botoes"]:
		nos.append(get_node(caminho) as Control)
	return nos


func _exit_tree() -> void:
	Game.rodando = false


func _notification(what: int) -> void:
	# No celular, ao sair do app o jogo pausa sozinho.
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and not _fim_do_dia.visible:
		_pausar()


func _atualizar(s: GameState) -> void:
	_data.text = "%s · %s" % [GameClock.nome_dia(s.dia), GameClock.formatar_data_curta(s.dia)]
	_hora.text = GameClock.formatar_hora(s.minuto)
	_saldo.text = Finance.formatar_moeda(s.saldo, s.moeda)
	_energia.value = s.energia
	if _saude_hud != null:
		_saude_hud.text = "Humor %d%% · Estresse %d%%" % [s.humor, s.estresse]
		var cor := Paleta.ROSA if s.estresse >= Consequencias.ESTRESSE_ALERTA or s.humor <= Consequencias.HUMOR_BURNOUT else (Paleta.AMARELO if s.estresse >= 60 or s.humor <= 35 else Paleta.CINZA_CLARO)
		_saude_hud.add_theme_color_override("font_color", cor)
	if has_node("Palco/Botoes/Trabalhar"):
		$Palco/Botoes/Trabalhar.visible = not s.emprego.is_empty()
	_moradores.definir_base(Expressoes.do_jogador(s))
	_quarto.aplicar_estado(s)
	_quarto.definir_quadro_porta(_moradores.porta_atual())
	_moradores.modulate = CatalogoMoradiasV1.cor_periodo(CatalogoMoradiasV1.periodo_de(s.minuto))
	_quarto.modulate = Color.WHITE


func _on_evento(nome: String) -> void:
	var reacao := Expressoes.do_evento(nome)
	if reacao != "":
		_moradores.tocar_expressao(reacao, 6.0)
	else:
		_moradores.definir_base(Expressoes.do_jogador(Game.state))
	if nome == "saude_atualizada":
		var efeito := Consequencias.efeito_pet(Game.state)
		if not efeito.is_empty() and str(Game.state.saude.get("ultimo_relato", "")) == str(efeito.get("relato", "")):
			_moradores.reagir_cuidado()
	match nome:
		"hora_trabalho":
			_avisar("Hora de se preparar para o trabalho. Abra o Expediente no celular.")
		"fim_do_dia":
			Game.rodando = false
			_fechar_celular()
			_mostrar_fim_do_dia()
		"level_up":
			# Um aviso só, mesmo com vários levels de uma vez; o detalhe fica no app Evolução.
			if not has_node("Palco/Celular"):
				_avisar("Level %d! Pontos novos no app Evolução." % Progressao.level(Game.state))
		"conta_vencendo":
			_avisar("Boleto não tira folga. Confira as contas no Banco.")
		"salario_recebido":
			_avisar("Pagamento na conta! O boleto já ficou sabendo.")
		"mensagem_nova":
			if not has_node("Palco/Celular"):
				_avisar("Nova mensagem no celular")
			if OS.has_feature("mobile"):
				Input.vibrate_handheld(250) # vibra o celular de verdade
			_atualizar_notificacoes()
		"vagas_novas":
			var n := GeradorVagas.novas_hoje(Game.state)
			_avisar("Linkadão: %d vaga%s nova%s hoje" % [n, "" if n == 1 else "s", "" if n == 1 else "s"])
		"lembrete":
			_avisar(" ".join(ProcessoSeletivo.lembretes(Game.state)))
		"acordou_cansado":
			_avisar("Você apagou ontem. Acordou com %d de energia." % Game.state.energia)
		"alerta_saude":
			_avisar("Alerta de saúde! Abra o app Saúde no celular antes de colapsar.")
		"aviso_demissao":
			_avisar("Confiança crítica no trabalho. Veja o recado do chefe em Mensagens.")
		"demitido":
			_avisar("Você foi demitido. Confira Mensagens e o Linkadão.")
		"aviso_falencia":
			_avisar("Aviso final do BoletoBank! Regularize contas atrasadas.")
		"fim_de_jogo":
			Game.rodando = false
			_fechar_celular()
			Transicao.ir_para(CENA_FIM)


func _mostrar_fim_do_dia() -> void:
	_fim_do_dia.show()
	_dormir_agora.grab_focus()


func _dormir() -> void:
	if _gate != null:
		return
	_moradores.cancelar_rotas()
	_fim_do_dia.hide()
	Game.dormir()
	Game.rodando = not Consequencias.encerrado(Game.state)


func _pausar() -> void:
	_moradores.cancelar_rotas()
	get_tree().paused = true
	_pausa.show()
	_retomar.grab_focus()


func _retomar_jogo() -> void:
	get_tree().paused = false
	_pausa.hide()


func _abrir_celular() -> void:
	if has_node("Palco/Celular") or _gate != null or _intro != null:
		return
	_moradores.cancelar_rotas()
	var celular = CENA_CELULAR.instantiate()
	var palco := $Palco
	palco.add_child(celular)
	# Fica abaixo da pausa e do fim do dia, para eles aparecerem por cima.
	palco.move_child(celular, _pausa.get_index())
	# Celular V4: HUD e comandos da moradia saem de cena durante a consulta e voltam
	# no mesmo estado ao fechar, com o foco de volta no botão do celular.
	var hud_visivel := {}
	for no in _hud():
		hud_visivel[no] = no.visible
		no.visible = false
	var aviso_visivel := _aviso_chip.visible
	_aviso_chip.visible = false
	celular.fechado.connect(func() -> void:
		for no in hud_visivel:
			if is_instance_valid(no):
				no.visible = hud_visivel[no]
		_aviso_chip.visible = aviso_visivel and _aviso_chip.modulate.a > 0.0)
	celular.fechado.connect(%Celular.grab_focus)
	celular.fechado.connect(_atualizar_notificacoes)


## Com mensagem não lida, o botão do celular mostra quantas são e fica vibrando
## (tremidinhas curtas com pausa). Com "Reduzir movimento", só o número.
func _atualizar_notificacoes() -> void:
	var botao: Button = %Celular
	var n := ProcessoSeletivo.nao_lidas(Game.state)
	botao.text = "Celular" if n == 0 else "Celular (%d)" % n
	botao.theme_type_variation = "" if n == 0 else "Primario"
	if _tween_vibrar:
		_tween_vibrar.kill()
		_tween_vibrar = null
	botao.rotation = 0.0
	if n == 0 or Settings.reduzir_movimento:
		return
	botao.pivot_offset = botao.size / 2.0
	_tween_vibrar = create_tween().set_loops()
	for i in 3:
		_tween_vibrar.tween_property(botao, "rotation", 0.06, 0.05)
		_tween_vibrar.tween_property(botao, "rotation", -0.06, 0.05)
	_tween_vibrar.tween_property(botao, "rotation", 0.0, 0.05)
	_tween_vibrar.tween_interval(1.4)


func _fechar_celular() -> void:
	if has_node("Palco/Celular"):
		$Palco/Celular.fechar()


func _abrir_opcoes() -> void:
	_pausa.hide()
	var opcoes = CENA_OPCOES.instantiate()
	add_child(opcoes)
	opcoes.fechada.connect(func() -> void:
		_pausa.show()
		_retomar.grab_focus())


func _salvar_e_sair() -> void:
	Game.salvar()
	Transicao.ir_para(CENA_MENU)


func _ao_piso(event: InputEvent) -> void:
	if _intro != null or _gate != null:
		return
	if _moradores.em_chegada():
		if event is InputEventMouseButton and event.pressed:
			_moradores.pular_chegada()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_moradores.clique_piso(event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.pressed:
		_moradores.clique_piso(event.position)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if _intro != null:
		return # a introdução cuida de Pular e Continuar
	if _gate != null:
		return # a distribuição cuida do próprio Esc (só fecha a confirmação)
	if _moradores.em_chegada() and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		_moradores.pular_chegada()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		if _pausa.visible:
			_retomar_jogo()
		elif has_node("Opcoes") or has_node("Palco/Celular"):
			return # opções e celular cuidam do próprio Esc
		elif not _fim_do_dia.visible:
			_pausar()
		get_viewport().set_input_as_handled()


func _avisar(texto: String) -> void:
	if _intro != null or _gate != null:
		return
	_aviso.text = texto
	_aviso_chip.show()
	_aviso_chip.modulate.a = 1.0
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(TEMPO_AVISO)
	if Settings.reduzir_movimento:
		_tween_aviso.tween_callback(_aviso_chip.hide)
	else:
		_tween_aviso.tween_property(_aviso_chip, "modulate:a", 0.0, 0.4)
		_tween_aviso.tween_callback(_aviso_chip.hide)
