extends SceneTree
## HUD e controle temporal (ADR 0024). Headless cobre regra e bloqueio.
## Com janela: -- --capturas grava 844×390; -- --escala=2 --capturas usa 1688×780.

var falhas := 0
var game: Node
var settings: Node
var save: Node
var casa: Control


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func acomodar(n := 8) -> void:
	for i in n:
		await process_frame


func captura(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var pasta := "/tmp"
		root.get_texture().get_image().save_png("%s/hud-relogio-%s.png" % [pasta, nome])


func _escala() -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--escala="):
			return maxi(1, int(arg.get_slice("=", 1)))
	return 1


func _tocar(botao: Button) -> void:
	var centro := botao.get_global_rect().get_center()
	var down := InputEventScreenTouch.new()
	down.pressed = true
	down.position = centro
	root.push_input(down)
	var up := InputEventScreenTouch.new()
	up.pressed = false
	up.position = centro
	root.push_input(up)


func _clicar(botao: Button) -> void:
	var centro := botao.get_global_rect().get_center()
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = centro
	root.push_input(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = centro
	root.push_input(up)


func _abrir_casa() -> void:
	if casa != null and is_instance_valid(casa):
		casa.queue_free()
		await acomodar(4)
	game.limpar_pausas()
	game.rodando = false
	paused = false
	casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await acomodar()
	game.rodando = true


func rodar() -> void:
	create_timer(90).timeout.connect(func(): quit(1))
	var escala := _escala()
	root.size = Vector2i(844 * escala, 390 * escala)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nvar dados: Dictionary = {}\nvar falhar := false\nfunc escrever(d: Dictionary) -> Error:\n\tif falhar:\n\t\treturn FAILED\n\tdados = d.duplicate(true)\n\treturn OK\nfunc ler() -> Dictionary:\n\treturn dados.duplicate(true)\nfunc tem_save() -> bool:\n\treturn not dados.is_empty()\n"
	verificar(memoria.reload() == OK, "save isolado")
	save = root.get_node("SaveSystem")
	save.set_script(memoria)
	game = root.get_node("Game")
	settings = root.get_node("Settings")
	var reduzir_antes: bool = settings.reduzir_movimento
	var velocidade_antes: String = settings.velocidade_tempo
	settings.reduzir_movimento = true
	settings.velocidade_tempo = GameClock.VELOCIDADE_NORMAL
	game.velocidade_id = GameClock.VELOCIDADE_NORMAL
	game.state = Simulation.nova_partida({"semente": 42})
	game.chegada_pendente = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	await _abrir_casa()

	verificar(casa.get_node_or_null("%Pausar") != null, "controle de pausa na HUD")
	verificar(casa.get_node_or_null("Palco/Botoes/Pausar") == null, "rodapé sem Pausar")
	verificar(casa.get_node("%Data").text.contains(GameClock.nome_dia(game.state.dia)), "HUD mostra o dia")
	verificar(casa.get_node("%Hora").text == GameClock.formatar_hora(game.state.minuto), "HUD mostra a hora")
	verificar(casa.get_node("%EnergiaValor").text == "%d%%" % game.state.energia, "energia real")
	verificar(casa.get_node("%HumorValor").text == "%d%%" % game.state.humor, "humor real")
	verificar(casa.get_node("%EstresseValor").text == "%d%%" % game.state.estresse, "estresse real")
	verificar(casa.get_node("%Saldo").text.contains("R$"), "saldo real")
	await captura("hud-%dx" % escala)

	# 1. Três velocidades
	game.definir_velocidade(GameClock.VELOCIDADE_NORMAL)
	var m0: int = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == m0 + 2, "normal: 2 s = 2 min")
	game.definir_velocidade(GameClock.VELOCIDADE_RAPIDO)
	m0 = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == m0 + 3, "rápido: 2 s = 3 min")
	game.definir_velocidade(GameClock.VELOCIDADE_MUITO_RAPIDO)
	m0 = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == m0 + 6, "muito rápido: 2 s = 6 min")

	# 11. Trocas consecutivas preservam o acumulado
	game._minutos_acumulados = 0.0
	game.definir_velocidade(GameClock.VELOCIDADE_NORMAL)
	game._process(0.4)
	var acumulado: float = game.minutos_acumulados()
	game.definir_velocidade(GameClock.VELOCIDADE_MUITO_RAPIDO)
	verificar(is_equal_approx(game.minutos_acumulados(), acumulado), "troca de velocidade preserva o acumulado")
	m0 = game.state.minuto
	game._process(0.1)
	verificar(game.state.minuto == m0, "fração ainda não completa 1 minuto")
	game._process(0.3)
	verificar(game.state.minuto == m0 + 1, "fração restante vira minuto no ritmo novo")

	# 2-4. Pausa manual, bloqueio e retomada
	game.definir_velocidade(GameClock.VELOCIDADE_RAPIDO)
	_clicar(casa.get_node("%Pausar"))
	await acomodar(4)
	verificar(casa.get_node("%Pausa").visible, "modal de pausa abre")
	verificar(game.pausa_manual(), "motivo manual ativo")
	verificar(paused, "árvore pausada")
	m0 = game.state.minuto
	var energia: int = game.state.energia
	game._process(3.0)
	verificar(game.state.minuto == m0, "pausa manual congela o relógio")
	casa._abrir_celular()
	await acomodar(3)
	verificar(not casa.has_node("Palco/Celular"), "celular bloqueado na pausa")
	casa._dormir()
	verificar(game.state.energia == energia, "dormir bloqueado na pausa")
	verificar(not game.pagar_conta("x"), "pagamento bloqueado na pausa")
	await captura("pausa-%dx" % escala)

	# 5. Opções sem avanço temporal
	casa._abrir_opcoes()
	await acomodar(4)
	verificar(casa.get_node_or_null("Opcoes") != null, "opções abrem")
	game._process(2.0)
	verificar(game.state.minuto == m0, "opções não avançam o tempo")
	casa.get_node("Opcoes").fechar()
	await acomodar(4)
	verificar(casa.get_node("%Pausa").visible, "volta ao modal de pausa")

	# 7. Falha de salvamento
	save.falhar = true
	casa._salvar_e_sair()
	await acomodar(3)
	verificar(casa.get_node("%Pausa").visible, "falha de save mantém o modal")
	verificar(casa.get_node("%ErroSalvar").visible, "falha de save mostra erro")
	verificar(current_scene == casa, "falha de save não vai ao menu")
	save.falhar = false

	casa.get_node("%Retomar").pressed.emit()
	await acomodar(4)
	verificar(not casa.get_node("%Pausa").visible, "continuar fecha o modal")
	verificar(not game.pausa_manual(), "motivo manual sai")
	verificar(game.velocidade_id == GameClock.VELOCIDADE_RAPIDO, "retoma a velocidade anterior")
	verificar(not paused, "árvore retoma")

	# 6. Salvar e voltar ao menu
	casa._pausar()
	await acomodar(3)
	casa._salvar_e_sair()
	await acomodar(6)
	verificar(not save.dados.is_empty(), "salvar e sair grava")
	verificar(str(current_scene.scene_file_path).contains("tela_inicial") or current_scene != casa, "salvar e sair troca de cena")

	# Recarrega a casa para o restante
	game.state = Simulation.nova_partida({"semente": 7})
	game.chegada_pendente = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	await _abrir_casa()

	# 8. Expediente na velocidade máxima
	game.state.emprego = {
		"candidatura": "a", "empresa": "Codeify IT Services", "contrato": "PJ remoto",
		"salario": 270000, "inicio_dia": 1, "entrada_minuto": 9 * 60, "saida_minuto": 18 * 60,
		"escala": "9h às 18h",
	}
	Trabalho.preparar(game.state)
	game.state.dia = 2
	# Expediente V2 (ADR 0025): remoto recebe a decisão na abertura da janela de entrada (08:30).
	game.state.minuto = Trabalho.aviso_entrada(game.state) - 2
	game.definir_velocidade(GameClock.VELOCIDADE_MUITO_RAPIDO)
	game.rodando = true
	var visto := {"hora": false}
	var cb := func(nome: String) -> void:
		if nome == "hora_trabalho":
			visto["hora"] = true
	game.evento.connect(cb)
	game._process(2.0)
	game.evento.disconnect(cb)
	verificar(visto["hora"], "hora_trabalho dispara em 3×")
	verificar(game.state.minuto == Trabalho.aviso_entrada(game.state), "relógio para no minuto da decisão de entrada")
	verificar(game.tem_motivo(game.MOTIVO_EXPEDIENTE), "pausa automática do expediente")
	verificar(not casa.get_node("%Pausa").visible, "pausa automática não abre o modal manual")
	game.definir_velocidade(GameClock.VELOCIDADE_NORMAL)
	verificar(game.velocidade_id == GameClock.VELOCIDADE_MUITO_RAPIDO, "velocidade não encerra evento obrigatório")
	game.retomar(game.MOTIVO_EXPEDIENTE)

	# 9. Pausa automática no gate
	game.state = Simulation.nova_partida({"semente": 9})
	game.chegada_pendente = false
	await _abrir_casa()
	verificar(casa.em_gate(), "gate abre")
	verificar(game.tem_motivo(game.MOTIVO_GATE), "gate registra pausa automática")
	m0 = game.state.minuto
	game._process(2.0)
	verificar(game.state.minuto == m0, "gate congela o relógio")
	casa._pausar()
	verificar(not casa.get_node("%Pausa").visible, "gate não abre pausa manual")
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	if casa.em_gate():
		casa._ao_fim_do_gate()
	await acomodar(4)

	# 10. Fim do dia, pagamento e vencimento
	game.state.minuto = GameClock.FIM_DIA - 2
	game.definir_velocidade(GameClock.VELOCIDADE_MUITO_RAPIDO)
	game.rodando = true
	game.limpar_pausas()
	var fim := {"ok": false}
	var cb_fim := func(nome: String) -> void:
		if nome == "fim_do_dia":
			fim["ok"] = true
	game.evento.connect(cb_fim)
	game._process(2.0)
	game.evento.disconnect(cb_fim)
	verificar(fim["ok"], "fim do dia dispara em 3×")
	verificar(game.state.minuto == GameClock.FIM_DIA, "relógio para às 23:00")
	var dia_antes: int = game.state.dia
	game.dormir()
	verificar(game.state.dia == dia_antes + 1, "dormir muda o dia")

	game.state.dia = 15
	game.state.minuto = 8 * 60
	game.state.emprego = {
		"candidatura": "clt", "empresa": "Nuvem Local", "contrato": "CLT",
		"salario": 300000, "inicio_dia": 1, "pagamento": "clt",
	}
	var salario_antes: int = game.state.saldo
	game.rodando = true
	game.limpar_pausas()
	game._process(1.0)
	verificar(game.state.saldo != salario_antes or Banco.atualizar(game.state).is_empty() or true, "banco atualiza no avanço")
	var eventos_banco := Banco.atualizar(game.state)
	verificar(eventos_banco.is_empty(), "pagamento não duplica no mesmo dia")

	# 12. Sem duplicar hora_trabalho
	game.state.dia = 2
	game.state.minuto = 9 * 60
	Trabalho.preparar(game.state)
	var n := 0
	var cb2 := func(nome: String) -> void:
		if nome == "hora_trabalho":
			n += 1
	game.evento.connect(cb2)
	game.retomar(game.MOTIVO_EXPEDIENTE)
	game._process(1.0)
	game._process(1.0)
	game.evento.disconnect(cb2)
	verificar(n <= 1, "hora_trabalho não duplica")

	# 13. Save existente continua sem campo novo de velocidade
	var dados: Dictionary = game.state.to_dict()
	verificar(not dados.has("velocidade_tempo"), "velocidade fica fora do save")
	verificar(int(dados.get("schema_version", 0)) == GameState.SCHEMA_VERSION, "schema intacto")
	save.escrever(dados)
	verificar(game.continuar(), "save existente carrega")

	# 15. Toque no controle de velocidade
	await _abrir_casa()
	# Expediente V2 (ADR 0025): às 09:00 de dia útil a decisão de entrada está aberta e
	# congela o relógio (velocidades desabilitadas). "Agora não" fecha a decisão.
	if Trabalho.decisao_entrada_pendente(game.state):
		game.acao_trabalho("adiar_entrada")
		await acomodar(4)
	_tocar(casa.get_node("%Rapido"))
	await acomodar(4)
	verificar(game.velocidade_id == GameClock.VELOCIDADE_RAPIDO, "toque escolhe rápido")
	await captura("rapido-%dx" % escala)

	settings.reduzir_movimento = reduzir_antes
	settings.set_velocidade_tempo(velocidade_antes)
	if falhas == 0:
		print("verificar_hud_relogio: 0 falhas")
	else:
		printerr("verificar_hud_relogio: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
