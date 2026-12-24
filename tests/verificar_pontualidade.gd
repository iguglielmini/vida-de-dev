extends SceneTree
## Expediente V2, lote 1: pontualidade com o relógio real do Game nas três velocidades.
##   godot --headless -s tests/verificar_pontualidade.gd
## Save isolado em memória; a velocidade escolhida pelo jogador é devolvida no fim.

var falhas := 0


func _init() -> void:
	rodar.call_deferred()


func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)


func _partida(game: Node) -> void:
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.state.dia = 8
	game.state.minuto = 500 # 08:20
	game.state.emprego = {"candidatura": "emprego1", "empresa": "Firma do Café", "contrato": "CLT remoto",
		"escala": "Seg a sex, 9h às 18h", "inicio_dia": 1, "salario": 270000, "pagamento": "clt", "chefe": ""}
	Trabalho.preparar(game.state)
	game.limpar_pausas()
	game._minutos_acumulados = 0.0
	game.rodando = true


func rodar() -> void:
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nvar dados: Dictionary = {}\nfunc escrever(d: Dictionary) -> Error:\n\tdados = d.duplicate(true)\n\treturn OK\nfunc ler() -> Dictionary:\n\treturn dados.duplicate(true)\nfunc tem_save() -> bool:\n\treturn not dados.is_empty()\nfunc apagar() -> void:\n\tdados = {}\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	var game: Node = root.get_node("Game")
	var settings: Node = root.get_node("Settings")
	var velocidade_antes: String = settings.velocidade_tempo
	var reduzir_antes: bool = settings.reduzir_movimento
	for velocidade in [GameClock.VELOCIDADE_NORMAL, GameClock.VELOCIDADE_RAPIDO, GameClock.VELOCIDADE_MUITO_RAPIDO]:
		_partida(game)
		game.velocidade_id = velocidade
		# Quadros grandes de propósito: o avanço é minuto a minuto e para no aviso.
		for i in 30:
			game._process(1.0)
			if game.tem_motivo(game.MOTIVO_EXPEDIENTE):
				break
		var s: GameState = game.state
		verificar(s.minuto == 510, "%s: relógio para exatamente às 08:30 (%s)" % [velocidade, GameClock.formatar_hora(s.minuto)])
		verificar(game.tem_motivo(game.MOTIVO_EXPEDIENTE), velocidade + ": pausa automática da decisão")
		var parado := s.minuto
		for i in 5:
			game._process(2.0)
		verificar(s.minuto == parado, velocidade + ": relógio congelado durante a decisão")
		verificar(game.acao_trabalho("iniciar"), velocidade + ": entra pelo Game")
		var j: Dictionary = s.trabalho["jornada"]
		verificar(int(j["atraso"]) == 0 and int(j["entrada_minuto"]) == 510, velocidade + ": entrada pontual registrada às 08:30")
		verificar(int(s.trabalho["confianca"]) >= 60, velocidade + ": sem penalidade")
		game._process(0.1)
		verificar(not game.tem_motivo(game.MOTIVO_EXPEDIENTE), velocidade + ": pausa sai depois da entrada")

		# Exatamente às 09:00 depois de "Agora não".
		_partida(game)
		game.velocidade_id = velocidade
		for i in 30:
			game._process(1.0)
			if game.tem_motivo(game.MOTIVO_EXPEDIENTE):
				break
		verificar(game.acao_trabalho("adiar_entrada"), velocidade + ": Agora não")
		game._process(0.0)
		verificar(not game.tem_motivo(game.MOTIVO_EXPEDIENTE), velocidade + ": Agora não libera o relógio")
		game.state.minuto = 540
		verificar(game.acao_trabalho("iniciar"), velocidade + ": entra às 09:00")
		verificar(int(game.state.trabalho["jornada"]["atraso"]) == 0, velocidade + ": 09:00 exato é pontual")
		game.rodando = false

	game.velocidade_id = GameClock.velocidade_valida(velocidade_antes)
	settings.velocidade_tempo = velocidade_antes
	settings.reduzir_movimento = reduzir_antes
	game.limpar_pausas()
	print("Pontualidade: %d falhas" % falhas)
	quit(1 if falhas > 0 else 0)
