extends Control
## Quitinete: primeira cena jogável. Mostra o relógio andando (1 dia = 5 min),
## saldo e energia, deixa dormir para passar o dia e pausar.

const CENA_MENU := "res://scenes/menu/tela_inicial.tscn"
const HORA_ANOITECER := 17 * 60
const HORA_NOITE := 19 * 60
const TEMPO_AVISO := 2.5
## Cor que multiplica o quarto à noite (azulado e escuro).
const TOM_NOITE := Color(0.42, 0.45, 0.75)
const CENA_OPCOES := preload("res://scenes/opcoes/opcoes.tscn")
const CENA_CELULAR := preload("res://scenes/celular/celular.tscn")

@onready var _noite: ColorRect = %Noite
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


func _ready() -> void:
	if Game.state == null:
		Game.novo_jogo() # deixa rodar esta cena direto no editor (F6)
	if not Trabalho.pode_dormir(Game.state):
		Transicao.ir_para.call_deferred("res://scenes/trabalho/trabalho.tscn")
		return
	_moradores.mostrar(Game.state.personagem, Game.state.pet)
	var trabalho := Button.new()
	trabalho.text = "Trabalhar"
	trabalho.visible = not Game.state.emprego.is_empty()
	trabalho.pressed.connect(func(): Transicao.ir_para("res://scenes/trabalho/trabalho.tscn"))
	$Palco/Botoes.add_child(trabalho)
	trabalho.name = "Trabalhar"
	var multiplicar := CanvasItemMaterial.new()
	multiplicar.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	_noite.material = multiplicar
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
	Game.rodando = Game.state.minuto < GameClock.FIM_DIA
	if not Game.rodando:
		_mostrar_fim_do_dia()


func _exit_tree() -> void:
	Game.rodando = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if _pausa.visible:
			_retomar_jogo()
		elif has_node("Opcoes") or has_node("Palco/Celular"):
			return # opções e celular cuidam do próprio Esc
		elif not _fim_do_dia.visible:
			_pausar()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# No celular, ao sair do app o jogo pausa sozinho.
	if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and not _fim_do_dia.visible:
		_pausar()


func _atualizar(s: GameState) -> void:
	_data.text = "%s · Dia %d" % [GameClock.nome_dia(s.dia), s.dia]
	_hora.text = GameClock.formatar_hora(s.minuto)
	_saldo.text = Finance.formatar_moeda(s.saldo, s.moeda)
	_energia.value = s.energia
	if has_node("Palco/Botoes/Trabalhar"):
		$Palco/Botoes/Trabalhar.visible = not s.emprego.is_empty()
	var t := float(s.minuto - HORA_ANOITECER) / float(HORA_NOITE - HORA_ANOITECER)
	_noite.color = Color.WHITE.lerp(TOM_NOITE, clampf(t, 0.0, 1.0))


func _on_evento(nome: String) -> void:
	match nome:
		"hora_trabalho":
			_avisar("Hora de se preparar para o trabalho. Abra o Expediente no celular.")
		"fim_do_dia":
			Game.rodando = false
			_fechar_celular()
			_mostrar_fim_do_dia()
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


func _mostrar_fim_do_dia() -> void:
	_fim_do_dia.show()
	_dormir_agora.grab_focus()


func _dormir() -> void:
	_fim_do_dia.hide()
	Game.dormir()
	Game.rodando = true


func _pausar() -> void:
	get_tree().paused = true
	_pausa.show()
	_retomar.grab_focus()


func _retomar_jogo() -> void:
	get_tree().paused = false
	_pausa.hide()


func _abrir_celular() -> void:
	if has_node("Palco/Celular"):
		return
	var celular = CENA_CELULAR.instantiate()
	var palco := $Palco
	palco.add_child(celular)
	# Fica abaixo da pausa e do fim do dia, para eles aparecerem por cima.
	palco.move_child(celular, _pausa.get_index())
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


func _avisar(texto: String) -> void:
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
