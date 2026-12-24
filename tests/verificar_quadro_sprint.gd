extends SceneTree
## Expediente V2, lote 2 (ADR 0025): quadro de sprint no desktop do expediente.
##   godot --headless -s tests/verificar_quadro_sprint.gd
##   godot -s tests/verificar_quadro_sprint.gd -- --capturas            (844×390)
##   godot -s tests/verificar_quadro_sprint.gd -- --capturas --grande   (1688×780)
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
		await create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var tam := DisplayServer.window_get_size()
		var pasta := ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/expediente_v2/%dx%d/" % [tam.x, tam.y])
		DirAccess.make_dir_recursive_absolute(pasta)
		root.get_texture().get_image().save_png(pasta + nome + ".png")

func responder(id: int, tipo: String) -> void:
	var s: GameState = game.state
	s.trabalho["jornada"]["fase"] = "quadro"
	s.minuto = 600
	s.energia = 100
	Trabalho.agir(s, "tarefa", id)
	var d: Dictionary = s.trabalho["jornada"]["desafio"]
	var valor := int(d["correta"])
	if tipo == "parcial":
		valor = int(d["parcial"])
	elif tipo == "errada":
		for i in 4:
			if i != int(d["correta"]) and i != int(d["parcial"]):
				valor = i
				break
	Trabalho.agir(s, "responder", valor)

func rodar() -> void:
	create_timer(40).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	var settings := root.get_node("Settings")
	var reduzir_original: bool = settings.reduzir_movimento
	settings.reduzir_movimento = true
	if OS.get_cmdline_user_args().has("--grande") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_size(Vector2i(1688, 780))
	game = root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	var s: GameState = game.state
	s.dia = 8
	s.candidaturas = [{"id": "c1", "vaga": "v-teste", "empresa": "Firma da Daily Eterna", "cargo": "Dev Back-end Pleno", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1}]
	s.emprego = {"candidatura": "c1", "empresa": "Firma da Daily Eterna", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(s)
	s.minuto = 540
	Trabalho.agir(s, "iniciar")
	Trabalho.agir(s, "onboarding", 0)
	Trabalho.agir(s, "esperar_daily")
	Trabalho.agir(s, "entrar_daily")
	Trabalho.agir(s, "daily", 0)
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	current_scene = cena
	await acomodar()
	game.rodando = false
	await captura("01-quadro-inicial")
	# Estados variados: correta, parcial (2 bugs) e errada (10 bugs).
	responder(0, "correta")
	responder(1, "parcial")
	responder(2, "errada")
	s.minuto = 620
	s.trabalho["jornada"]["fase"] = "quadro"
	cena._computador.atualizar()
	await acomodar()
	await captura("02-quadro-com-bugs")
	var desktop: Control = cena._computador
	var area := desktop.get_global_rect()
	var sprint: Dictionary = s.trabalho["sprint"]
	var ind := QuadroSprint.indicadores(sprint)
	verificar(int(ind["retrabalho"]) == 12, "retrabalho 2 + 10: %d" % int(ind["retrabalho"]))
	var colunas: Array[ScrollContainer] = []
	for col in 3:
		var sc := desktop._conteudo.get_node_or_null("Coluna%d" % col) as ScrollContainer
		verificar(sc != null, "coluna %d com rolagem própria" % col)
		if sc:
			colunas.append(sc)
			verificar(area.encloses(sc.get_global_rect()), "coluna %d dentro do desktop" % col)
	for i in colunas.size():
		for k in range(i + 1, colunas.size()):
			verificar(not colunas[i].get_global_rect().intersects(colunas[k].get_global_rect()), "colunas %d e %d sem sobreposição" % [i, k])
	var cards := 0
	var rodape: Array[Rect2] = []
	for b in desktop._conteudo.find_children("*", "Button", true, false):
		if b.get_parent() is Container:
			cards += 1
			continue
		verificar(area.encloses(b.get_global_rect()), "botão cabe: " + b.text)
		if b.text in ["Pausa · 15 min", "Almoço · 1h", "Cumprir restante"]:
			rodape.append(b.get_global_rect())
	verificar(cards == sprint["tarefas"].size(), "um card por tarefa: %d/%d" % [cards, sprint["tarefas"].size()])
	verificar(rodape.size() == 3, "rodapé com três ações")
	for r in rodape:
		for sc in colunas:
			verificar(not r.intersects(sc.get_global_rect()), "rodapé não cobre colunas")
	var indicadores := desktop._conteudo.get_node_or_null("Indicadores") as Label
	verificar(indicadores != null and indicadores.text.contains("Retrabalho 12"), "indicadores no rodapé")
	if indicadores:
		for r in rodape:
			verificar(not r.intersects(indicadores.get_global_rect()), "indicadores não cobrem botões")
	var titulos := 0
	for l in desktop._conteudo.find_children("*", "Label", true, false):
		if l.text.contains(" pts") and (l.text.begins_with("A FAZER") or l.text.begins_with("EM ANDAMENTO") or l.text.begins_with("CONCLUÍDO")):
			titulos += 1
	verificar(titulos == 3, "três colunas com soma de pontos")
	var bug: Node = desktop._conteudo.find_child("B-*", true, false)
	verificar(bug != null, "card de bug no quadro")
	# Rolagem independente: a coluna A FAZER rola sem mexer nas outras.
	if colunas.size() == 3:
		colunas[0].scroll_vertical = 400
		await acomodar()
		verificar(colunas[1].scroll_vertical == 0 and colunas[2].scroll_vertical == 0, "rolagem independente")
		await captura("03-a-fazer-rolada")
	# Desafio do catálogo novo (card ímpar) com alternativas longas.
	s.trabalho["jornada"]["fase"] = "quadro"
	s.minuto = 640
	s.energia = 100
	Trabalho.agir(s, "tarefa", 3)
	cena._computador.atualizar()
	await acomodar()
	await captura("04-desafio-senioridade")
	for b in desktop._conteudo.find_children("*", "Button", true, false):
		verificar(area.encloses(b.get_global_rect()), "botão do desafio cabe: " + b.text.left(30))
	settings.reduzir_movimento = reduzir_original
	print("Quadro de sprint V2: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
