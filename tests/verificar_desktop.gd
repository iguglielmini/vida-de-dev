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
	for i in 8:
		await process_frame
func captura(nome: String) -> void:
	await acomodar()
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/desktop-%s.png" % nome)
func apertar(texto: String) -> void:
	for b in cena._computador._conteudo.find_children("*", "Button", true, false):
		if b.text == texto and not b.disabled:
			b.pressed.emit()
			await acomodar()
			return
	verificar(false, "ação disponível: " + texto)

func rodar() -> void:
	create_timer(40).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	game = root.get_node("Game")
	for area in ["front", "mobile", "back", "devops", "dados"]:
		game.state = Simulation.nova_partida({"semente": 42})
		game.state.dia = 8
		game.state.emprego = {"candidatura": "desktop", "empresa": "Firma da Daily Eterna", "stack": area, "contrato": "PJ remoto", "inicio_dia": 1}
		game.state.stacks[area] = 5
		load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
		game.state.minuto = 540
		Trabalho.agir(game.state, "iniciar")
		Trabalho.agir(game.state, "onboarding", 0)
		Trabalho.agir(game.state, "esperar_daily")
		Trabalho.agir(game.state, "entrar_daily")
		Trabalho.agir(game.state, "daily", 0)
		cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
		root.add_child(cena)
		current_scene = cena
		await acomodar()
		game.rodando = false
		verificar(cena._computador.visible, "desktop no expediente " + area)
		verificar(not cena._ambiente.visible, "sem boneco ocupando quadro")
		await captura(area + "-quadro")
		for id in (3 if area in ["front", "mobile"] else 1):
			game.state.minuto = 600
			game.state.trabalho["jornada"]["fase"] = "quadro"
			game.acao_trabalho("tarefa", id)
			await acomodar()
			var d: Dictionary = game.state.trabalho["jornada"]["desafio"]
			await apertar(str(d["opcoes"][int(d["correta"])]))
			await captura("%s-%d" % [area, id])
			verificar(cena._computador._tempo.text.contains("min de jogo"), "cronômetro visível")
			verificar(cena._computador._tempo.get_global_rect().position.x < 830, "cronômetro dentro da tela")
			var desktop: Control = cena._computador
			for b in desktop._conteudo.find_children("*", "Button", true, false):
				if b.get_parent() is Container:
					continue
				verificar(desktop.get_global_rect().encloses(b.get_global_rect()), "botão cabe: %s / %s" % [area, b.text])
			if area == "devops":
				for passo in 2:
					await apertar("Adicionar etapa ▶")
					await apertar(str(d["opcoes"][int(d["correta"])]))
				await captura("pipeline-montada")
			await apertar("Executar ▶")
			verificar(game.state.trabalho["sprint"]["tarefas"][id]["etapa"] == "concluida", "execução do minigame: " + area)
		if area == "dados":
			game.state.minuto = 600
			game.state.trabalho["jornada"]["fase"] = "quadro"
			game.acao_trabalho("tarefa", 1)
			await acomodar()
			var d: Dictionary = game.state.trabalho["jornada"]["desafio"]
			await apertar(str(d["opcoes"][int(d["correta"])]))
			root.get_node("Settings").reduzir_movimento = false
			game.rodando = true
			await apertar("Executar ▶")
			verificar(cena._computador._executando, "execução animada em andamento")
			await create_timer(0.8).timeout
			game.rodando = false
			verificar(game.state.trabalho["sprint"]["tarefas"][1]["etapa"] == "concluida", "animação conclui uma única resposta")
			root.get_node("Settings").reduzir_movimento = true
		cena.queue_free()
		await process_frame
	print("Desktop: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
