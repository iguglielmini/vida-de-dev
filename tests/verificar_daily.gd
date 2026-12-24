extends SceneTree
var falhas := 0
var game: Node
var cena: Control

func _init() -> void:
	rodar.call_deferred()

func verificar(ok: bool, mensagem: String) -> void:
	if not ok:
		falhas += 1
		printerr("FALHA: " + mensagem)

func acomodar() -> void:
	for i in 6:
		await process_frame

func captura(nome: String) -> void:
	await acomodar()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/daily-%s.png" % nome)

func rodar() -> void:
	create_timer(35).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	game = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42})
	game.state.dia = 8
	game.state.emprego = {"candidatura": "daily", "empresa": "Codeify IT Services", "contrato": "PJ remoto", "inicio_dia": 1}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.state.minuto = 540
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	game.rodando = false
	game.acao_trabalho("iniciar")
	game.acao_trabalho("onboarding", 0)
	await captura("home-office")
	var imagem: Image = cena._ambiente._dev.texture.get_image()
	verificar(imagem.get_width() == BonecoDev.LARGURA_SENTADO and imagem.get_width() > BonecoDev.LARGURA, "pose sentada tem pernas dobradas e largura própria")
	game.acao_trabalho("esperar_daily")
	game.rodando = true
	var convite := game.get_node("ConviteDaily")
	convite._atualizar(game.state)
	await captura("convite")
	verificar(convite._fundo.visible, "popup visível no horário")
	var caixa: Control = convite._fundo.get_child(1)
	verificar(Rect2(Vector2.ZERO, Vector2(844, 390)).encloses(caixa.get_global_rect()), "popup cabe na tela")
	verificar(caixa.get_global_rect().encloses(convite._adiar.get_global_rect()), "adiar cabe no popup")
	convite._adiar.pressed.emit()
	game.rodando = false
	verificar(not game.state.trabalho["jornada"]["agenda_daily"]["alerta"], "adiar fecha aviso")
	var proxima := int(game.state.trabalho["jornada"]["agenda_daily"]["proxima"])
	game.state = GameState.from_dict(JSON.parse_string(JSON.stringify(game.state.to_dict())))
	game.state.minuto = proxima - 1
	game._emitir(Trabalho.atualizar(game.state))
	verificar(not game.state.trabalho["jornada"]["agenda_daily"]["alerta"], "não chama antes")
	game.state.minuto = proxima
	game.rodando = true
	game._emitir(Trabalho.atualizar(game.state))
	await captura("chefe-chamando")
	verificar(convite._texto.text.contains("cinco minutos"), "segunda convocação do chefe")
	convite._entrar.pressed.emit()
	game.rodando = false
	await captura("reuniao")
	verificar(game.state.trabalho["jornada"]["fase"] == "daily", "popup entra na reunião")
	game.acao_trabalho("daily", 1)
	await acomodar()
	verificar(game.state.trabalho["jornada"]["fase"] == "quadro", "reunião libera minigames")
	# Dia seguinte: falta enquanto estava em casa, conversa ao iniciar expediente.
	game.dormir()
	game.state.minuto = 640
	game._emitir(Trabalho.atualizar(game.state))
	game.acao_trabalho("iniciar")
	await captura("justificativa")
	verificar(game.state.trabalho["jornada"]["fase"] == "justificativa", "falta abre conversa")
	var antes := int(game.state.trabalho["confianca"])
	game.acao_trabalho("justificar", 0)
	await captura("resultado-dialogo")
	verificar(game.state.trabalho["confianca"] == antes + 2, "resposta concede bônus uma vez")
	cena._abrir_celular()
	var celular: Control = cena.get_node("Palco/Celular")
	celular.abrir_app("agenda")
	await captura("agenda")
	verificar(celular._app._texto.text.contains("ausência registrada"), "agenda mostra falta")
	verificar(celular._app._entrar.disabled, "não entra em chamada encerrada")
	cena.queue_free()
	await process_frame
	print("Daily, agenda e diálogo: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
