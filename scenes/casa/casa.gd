extends Control
## Quitinete: primeira cena jogável. HUD com relógio, velocidades e indicadores.
## Pausa manual abre o modal; o rodapé fica com Celular e Dormir.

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
@onready var _humor: ProgressBar = %Humor
@onready var _estresse: ProgressBar = %Estresse
@onready var _energia_valor: Label = %EnergiaValor
@onready var _humor_valor: Label = %HumorValor
@onready var _estresse_valor: Label = %EstresseValor
@onready var _periodo: TextureRect = %Periodo
@onready var _aviso_chip: PanelContainer = %AvisoChip
@onready var _aviso: Label = %Aviso
@onready var _pausa: Control = %Pausa
@onready var _fim_do_dia: Control = %FimDoDia
@onready var _retomar: Button = %Retomar
@onready var _dormir_agora: Button = %DormirAgora
@onready var _erro_salvar: Label = %ErroSalvar

var _tween_aviso: Tween
var _tween_vibrar: Tween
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
	_montar_hud()
	var trabalho := Button.new()
	trabalho.text = "Trabalhar"
	trabalho.visible = not Game.state.emprego.is_empty()
	trabalho.pressed.connect(func(): Transicao.ir_para("res://scenes/trabalho/trabalho.tscn"))
	$Palco/Botoes.add_child(trabalho)
	trabalho.name = "Trabalhar"
	trabalho.custom_minimum_size = Vector2(0, 30)
	trabalho.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	TemaHudV1.aplicar_botao_rodape(trabalho, TemaHudV1.ICONE_TRABALHAR)
	_montar_acesso_devlab.call_deferred()
	_noite.visible = false
	_noite.color = Color.WHITE
	Game.tempo_mudou.connect(_atualizar)
	Game.evento.connect(_on_evento)
	%Pausar.pressed.connect(_pausar)
	%Normal.pressed.connect(func(): _escolher_velocidade(GameClock.VELOCIDADE_NORMAL))
	%Rapido.pressed.connect(func(): _escolher_velocidade(GameClock.VELOCIDADE_RAPIDO))
	%MuitoRapido.pressed.connect(func(): _escolher_velocidade(GameClock.VELOCIDADE_MUITO_RAPIDO))
	%Dormir.pressed.connect(_dormir)
	%Celular.pressed.connect(_abrir_celular)
	_retomar.pressed.connect(_retomar_jogo)
	%SalvarESair.pressed.connect(_salvar_e_sair)
	%AbrirOpcoes.pressed.connect(_abrir_opcoes)
	_dormir_agora.pressed.connect(_dormir)
	Game.controle_temporal_mudou.connect(_atualizar_controles)

	_pausa.hide()
	_fim_do_dia.hide()
	_aviso_chip.hide()
	_erro_salvar.hide()
	Game.retomar(Game.MOTIVO_ENTREVISTA)
	Game.retomar(Game.MOTIVO_TESTE)
	_atualizar(Game.state)
	_atualizar_controles()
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
	Game.pausar(Game.MOTIVO_INTRODUCAO, Game.TIPO_AUTOMATICA)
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
	Game.retomar(Game.MOTIVO_INTRODUCAO)
	Game.retomar(Game.MOTIVO_GATE)
	_liberar_relogio()
	if pulou:
		_avisar("Linkadão: " + CinematicaChegada.texto_linkadao(Game.state))


## "Defina suas habilidades" sobre a quitinete escurecida. Relógio parado, HUD fora,
## celular, sono, piso e pausa por Esc bloqueados até "Começar carreira".
func _abrir_gate(pulou: bool) -> void:
	Game.rodando = false
	Game.pausar(Game.MOTIVO_GATE, Game.TIPO_AUTOMATICA)
	Game.retomar(Game.MOTIVO_INTRODUCAO)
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
	if Game.controle_temporal_mudou.is_connected(_atualizar_controles):
		Game.controle_temporal_mudou.disconnect(_atualizar_controles)
	if Game.tempo_mudou.is_connected(_atualizar):
		Game.tempo_mudou.disconnect(_atualizar)
	Game.rodando = false
	Game.retomar(Game.MOTIVO_MANUAL)
	Game.retomar(Game.MOTIVO_INTRODUCAO)
	Game.retomar(Game.MOTIVO_GATE)
	Game.retomar(Game.MOTIVO_EXPEDIENTE)
	if get_tree() != null:
		get_tree().paused = false


func _notification(what: int) -> void:
	# No celular, ao sair do app o jogo pausa sozinho.
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and not _fim_do_dia.visible:
		_pausar()


func _atualizar(s: GameState) -> void:
	_data.text = GameClock.formatar_data_compacta(s.dia)
	_hora.text = GameClock.formatar_hora(s.minuto)
	_saldo.text = Finance.formatar_moeda(s.saldo, s.moeda)
	_ajustar_saldo()
	_energia.value = s.energia
	_humor.value = s.humor
	_estresse.value = s.estresse
	_energia_valor.text = "%d%%" % s.energia
	_humor_valor.text = "%d%%" % s.humor
	_estresse_valor.text = "%d%%" % s.estresse
	_periodo.texture = TemaHudV1.icone(TemaHudV1.ICONE_LUA if GameClock.eh_noite(s.minuto) else TemaHudV1.ICONE_SOL)
	_atualizar_controles()
	if has_node("Palco/Botoes/Trabalhar"):
		$Palco/Botoes/Trabalhar.visible = not s.emprego.is_empty()
		$Palco/Botoes/Trabalhar.disabled = Game.pausa_manual()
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
			Game.pausar(Game.MOTIVO_FIM_DO_DIA, Game.TIPO_AUTOMATICA)
			_fechar_celular()
			_mostrar_fim_do_dia()
		# "level_up": o aviso agora é do ToastProgresso global (Expediente V2, lote 3).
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
	if _gate != null or Game.pausa_manual():
		return
	_moradores.cancelar_rotas()
	_fim_do_dia.hide()
	Game.dormir()
	Game.rodando = not Consequencias.encerrado(Game.state)


func _escolher_velocidade(id: String) -> void:
	if Game.pausa_manual() or Game.pausa_automatica() or _intro != null or _gate != null:
		return
	Game.definir_velocidade(id)
	_atualizar_controles()


func _pausar() -> void:
	if _intro != null or _gate != null or _fim_do_dia.visible:
		return
	if Game.pausa_automatica():
		return
	_moradores.cancelar_rotas()
	_fechar_celular()
	Game.pausar(Game.MOTIVO_MANUAL, Game.TIPO_MANUAL)
	get_tree().paused = true
	_erro_salvar.hide()
	_pausa.show()
	_retomar.grab_focus()
	_atualizar_controles()


func _retomar_jogo() -> void:
	get_tree().paused = false
	_pausa.hide()
	_erro_salvar.hide()
	Game.retomar(Game.MOTIVO_MANUAL)
	_atualizar_controles()


var _estudos_apos_celular := false


func _abrir_celular() -> void:
	if has_node("Palco/Celular") or _gate != null or _intro != null or Game.pausa_manual():
		return
	# Abrir o celular não decide a entrada: a pausa "expediente" segue até a decisão.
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
	# App Estudos: depois de guardar o celular (HUD já restaurada), abre o DevLab.
	_estudos_apos_celular = false
	celular.estudos_pedido.connect(func() -> void: _estudos_apos_celular = true)
	celular.fechado.connect(_ao_fechar_celular_estudos)


func _ao_fechar_celular_estudos() -> void:
	if not _estudos_apos_celular:
		return
	_estudos_apos_celular = false
	_abrir_devlab.call_deferred()


## Com mensagem não lida, o botão do celular mostra quantas são e fica vibrando
## (tremidinhas curtas com pausa). Com "Reduzir movimento", só o número.
## Mensagens não lidas: selo dourado com o número no canto do botão Celular. O texto e o
## tamanho do botão não mudam (nada de "Celular (3)" empurrando o rodapé) e o botão não treme.
func _atualizar_notificacoes() -> void:
	var botao: Button = %Celular
	var n := ProcessoSeletivo.nao_lidas(Game.state)
	botao.text = "Celular"
	botao.tooltip_text = "Celular" if n == 0 else "Celular: %d mensagem%s nova%s" % [n, "" if n == 1 else "s", "" if n == 1 else "s"]
	var selo: Label = botao.get_node_or_null("Selo")
	if selo:
		selo.text = str(n) if n < 100 else "99+"
		selo.visible = n > 0
		_posicionar_selo.call_deferred()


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
	if not Game.salvar_ok():
		_erro_salvar.show()
		_retomar.grab_focus()
		return
	get_tree().paused = false
	Game.retomar(Game.MOTIVO_MANUAL)
	Transicao.ir_para(CENA_MENU)


func _ao_piso(event: InputEvent) -> void:
	if _intro != null or _gate != null or Game.pausa_manual() or _pausa.visible:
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
		elif Game.pausa_automatica():
			return
		elif not _fim_do_dia.visible:
			_pausar()
		get_viewport().set_input_as_handled()


# ---------- DevLab (ADR 0019) ----------

## Área de toque sobre o notebook da quitinete. Mínimo de 42×42; foco e hover visíveis.
func _montar_acesso_devlab() -> void:
	if not is_inside_tree() or has_node("Palco/AcessoDevLab"):
		return
	var r: Rect2 = _quarto.retangulo_slot("computador")
	if r.size == Vector2.ZERO:
		return
	var b := Button.new()
	b.name = "AcessoDevLab"
	b.flat = true
	b.tooltip_text = "DevLab: estudar no notebook"
	b.focus_mode = Control.FOCUS_ALL
	var area := Rect2(_quarto.position + r.position, r.size)
	area = area.grow_individual(maxf(0, (42 - area.size.x) / 2), maxf(0, (42 - area.size.y) / 2), maxf(0, (42 - area.size.x) / 2), maxf(0, (42 - area.size.y) / 2))
	b.position = area.position
	b.size = area.size
	var vazio := StyleBoxEmpty.new()
	var destaque := StyleBoxFlat.new()
	destaque.bg_color = Color(Paleta.AMARELO, 0.12)
	destaque.border_color = Paleta.AMARELO
	destaque.set_border_width_all(2)
	destaque.set_corner_radius_all(4)
	b.add_theme_stylebox_override("normal", vazio)
	b.add_theme_stylebox_override("hover", destaque)
	b.add_theme_stylebox_override("focus", destaque)
	b.add_theme_stylebox_override("pressed", destaque)
	b.pressed.connect(_abrir_devlab)
	$Palco.add_child(b)
	# Acima do piso clicável e da luz noturna, abaixo da HUD.
	$Palco.move_child(b, $Palco/ChipTempo.get_index())


func _abrir_devlab() -> void:
	if has_node("Palco/DevLab") or has_node("Palco/Celular") or _gate != null or _intro != null or _pausa.visible:
		return
	var motivo := Game.estudo_abrir()
	if not motivo.is_empty():
		_avisar(motivo)
		return
	_moradores.cancelar_rotas()
	# Aviso antigo (ex.: "jogo pausado") não fica por cima da janela.
	if _tween_aviso:
		_tween_aviso.kill()
	_aviso_chip.hide()
	var janela := JanelaDevLab.new()
	janela.fechado.connect(_ao_fechar_devlab)
	$Palco.add_child(janela)
	for no in _hud():
		no.visible = false


func _ao_fechar_devlab() -> void:
	for no in _hud():
		no.visible = true
	_atualizar(Game.state)


func devlab() -> JanelaDevLab:
	return get_node_or_null("Palco/DevLab") as JanelaDevLab


func _montar_hud() -> void:
	# HUD V1.1: painéis leves (fundo azul-escuro, borda roxa de 1 px), sem a moldura do celular.
	$Palco/ChipTempo.add_theme_stylebox_override("panel", TemaHudV1.painel_hud())
	$Palco/ChipStatus.add_theme_stylebox_override("panel", TemaHudV1.painel_hud())
	$Palco/Pausa/Janela.add_theme_stylebox_override("panel", TemaHudV1.painel())
	_periodo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var medidores := {
		"Energia": [TemaHudV1.ICONE_ENERGIA, TemaHudV1.VERDE, _energia],
		"Humor": [TemaHudV1.ICONE_HUMOR, TemaHudV1.HUMOR, _humor],
		"Estresse": [TemaHudV1.ICONE_ESTRESSE, TemaHudV1.ESTRESSE, _estresse],
	}
	for nome in medidores:
		var icone: TextureRect = get_node("Palco/ChipStatus/Itens/Medidores/Linha%s/Icone%s" % [nome, nome])
		icone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icone.texture = TemaHudV1.icone(medidores[nome][0])
		TemaHudV1.aplicar_minibarra(medidores[nome][2], medidores[nome][1])
	for valor in [_energia_valor, _humor_valor, _estresse_valor]:
		(valor as Label).add_theme_color_override("font_color", TemaHudV1.CREME)
	_preparar_botao_tempo(%Pausar, TemaHudV1.ICONE_PAUSA)
	_preparar_botao_tempo(%Normal, TemaHudV1.ICONE_NORMAL)
	_preparar_botao_tempo(%Rapido, TemaHudV1.ICONE_RAPIDO)
	_preparar_botao_tempo(%MuitoRapido, TemaHudV1.ICONE_MUITO_RAPIDO)
	TemaHudV1.aplicar_botao_rodape(%Celular, TemaHudV1.ICONE_CELULAR)
	TemaHudV1.aplicar_botao_rodape(%Dormir, TemaHudV1.ICONE_LUA)
	_montar_selo_celular()
	TemaHudV1.aplicar_botao(_retomar, false, true)
	TemaHudV1.aplicar_botao(%AbrirOpcoes)
	TemaHudV1.aplicar_botao(%SalvarESair)
	_retomar.icon = TemaHudV1.icone(TemaHudV1.ICONE_CONTINUAR)
	%AbrirOpcoes.icon = TemaHudV1.icone(TemaHudV1.ICONE_OPCOES)
	%SalvarESair.icon = TemaHudV1.icone(TemaHudV1.ICONE_SALVAR)
	_retomar.expand_icon = true
	%AbrirOpcoes.expand_icon = true
	%SalvarESair.expand_icon = true
	_data.add_theme_color_override("font_color", TemaHudV1.CREME)
	_hora.add_theme_color_override("font_color", TemaHudV1.OURO)
	_saldo.add_theme_color_override("font_color", TemaHudV1.VERDE)
	_saldo.clip_text = true
	$Palco/ChipStatus.resized.connect(_ajustar_saldo)


## Saldo inteiro, sem corte: com valores muito longos a fonte desce de 20 até 14 px.
## O painel tem largura fixa (215 px); o texto nunca empurra a borda.
func _ajustar_saldo() -> void:
	if _saldo == null:
		return
	var fonte: Font = _saldo.get_theme_font("font")
	var painel: Control = $Palco/ChipStatus
	var estilo: StyleBox = painel.get_theme_stylebox("panel")
	var util := painel.size.x - (estilo.get_margin(SIDE_LEFT) + estilo.get_margin(SIDE_RIGHT) if estilo else 12.0)
	var tamanho := 20
	while tamanho > 14 and fonte and fonte.get_string_size(_saldo.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x > util:
		tamanho -= 1
	_saldo.add_theme_font_size_override("font_size", tamanho)


## Indicador discreto de mensagens não lidas: selo dourado no canto do botão Celular.
func _montar_selo_celular() -> void:
	var botao: Button = %Celular
	var selo := Label.new()
	selo.name = "Selo"
	selo.visible = false
	selo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	selo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	selo.add_theme_font_size_override("font_size", 13)
	selo.add_theme_color_override("font_color", TemaHudV1.FUNDO)
	var fundo := TemaHudV1.caixa_leve(TemaHudV1.OURO, TemaHudV1.FUNDO, 1, 3, 0)
	fundo.set_corner_radius_all(4)
	selo.add_theme_stylebox_override("normal", fundo)
	botao.add_child(selo)
	botao.resized.connect(_posicionar_selo)


func _posicionar_selo() -> void:
	var botao: Button = %Celular
	var selo: Label = botao.get_node_or_null("Selo")
	if selo == null:
		return
	selo.reset_size()
	# Canto superior direito, por dentro da área do botão: não invade o vizinho nem a borda da tela.
	selo.position = Vector2(botao.size.x - selo.size.x - 2.0, -5.0).round()


func _preparar_botao_tempo(botao: Button, caminho: String) -> void:
	botao.icon = TemaHudV1.icone(caminho)
	botao.expand_icon = false # ícone de 16 px em escala 1:1, sem borrar o pixel
	botao.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	TemaHudV1.aplicar_botao_tempo(botao, false)


func _atualizar_controles() -> void:
	if not is_node_ready() or not is_inside_tree() or not has_node("%Pausar"):
		return
	var pausado := Game.pausa_manual() or _pausa.visible
	TemaHudV1.aplicar_botao_tempo(%Pausar, pausado)
	TemaHudV1.aplicar_botao_tempo(%Normal, not pausado and Game.velocidade_id == GameClock.VELOCIDADE_NORMAL)
	TemaHudV1.aplicar_botao_tempo(%Rapido, not pausado and Game.velocidade_id == GameClock.VELOCIDADE_RAPIDO)
	TemaHudV1.aplicar_botao_tempo(%MuitoRapido, not pausado and Game.velocidade_id == GameClock.VELOCIDADE_MUITO_RAPIDO)
	var bloquear := pausado or Game.pausa_automatica() or _intro != null or _gate != null
	%Normal.disabled = bloquear
	%Rapido.disabled = bloquear
	%MuitoRapido.disabled = bloquear
	%Pausar.disabled = Game.pausa_automatica() or _intro != null or _gate != null
	%Celular.disabled = Game.pausa_manual()
	%Dormir.disabled = Game.pausa_manual()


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
