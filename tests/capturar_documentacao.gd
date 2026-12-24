extends SceneTree
## Capturas de todas as telas como estão hoje, para a documentação do projeto.
##   godot -s tests/capturar_documentacao.gd
## Precisa de janela. Saída: _arquivo_local/relatorios_validacao/documentacao/NN-nome.png
## O save do jogador é guardado antes e devolvido no fim. As opções não são gravadas
## (Settings ignora salvar() em scripts de teste).
const PASTA := "res://_arquivo_local/relatorios_validacao/documentacao/"

var game: Node
var atual: Node
var _n := 0
var _save := PackedByteArray()
var _tinha_save := false
var falhas: Array[String] = []

func _init() -> void:
	rodar.call_deferred()

func esperar(segundos := 0.6) -> void:
	for i in 10:
		await process_frame
	await create_timer(segundos).timeout

func foto(nome: String) -> void:
	await esperar()
	await RenderingServer.frame_post_draw
	var dir := ProjectSettings.globalize_path(PASTA)
	DirAccess.make_dir_recursive_absolute(dir)
	_n += 1
	var arquivo := "%02d-%s.png" % [_n, nome]
	root.get_texture().get_image().save_png(dir.path_join(arquivo))
	print("captura: ", arquivo)

func cena(caminho: String) -> Node:
	if is_instance_valid(atual):
		atual.queue_free()
		await process_frame
	atual = load(caminho).instantiate()
	root.add_child(atual)
	current_scene = atual
	game.rodando = false
	return atual

func falhou(etapa: String) -> void:
	falhas.append(etapa)
	printerr("FALHA ao capturar: " + etapa)

func partida() -> void:
	game.state = Simulation.nova_partida({
		"personagem": {"nome": "Italo", "sexo": "m", "corpo": "gordo", "altura": "alto",
			"cabelo": "curto", "barba": true, "barba_estilo": "longa", "oculos": true,
			"peca": "camiseta", "cores_personalizadas": [], "pele": "f2b48a",
			"cor_cabelo": "3b2418", "cor_roupa": "e0475a", "cor_calca": "34508a"},
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": "bootcamp", "regiao_grupo": "brasil", "regiao_lugar": "Paraíba", "semente": 42})
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.chegada_pendente = false
	game.rodando = false

func contratar() -> void:
	var s: GameState = game.state
	s.dia = 8
	s.candidaturas.append({"id": "doc1", "vaga": "v-doc", "empresa": "Firma da Daily Eterna", "cargo": "Dev Back-end Pleno", "stack": "back", "nivel": "pleno", "etapa": "contratada", "dia_resultado": 1})
	s.emprego = {"candidatura": "doc1", "empresa": "Firma da Daily Eterna", "cargo": "Dev Back-end Pleno", "stack": "back", "contrato": "PJ remoto", "inicio_dia": 1, "chefe": "nara", "salario": 900000, "pagamento": "pj"}
	Trabalho.preparar(s)

func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("a captura precisa de janela: rode sem --headless")
		quit(1)
		return
	create_timer(300, true).timeout.connect(func():
		printerr("captura estourou o tempo")
		_devolver()
		quit(1))
	_tinha_save = FileAccess.file_exists("user://save.json")
	if _tinha_save:
		_save = FileAccess.get_file_as_bytes("user://save.json")
	DisplayServer.window_set_size(Vector2i(1688, 780))
	root.get_node("Settings").reduzir_movimento = false
	game = root.get_node("Game")
	await esperar()

	# Menu, opções e criação.
	await cena("res://scenes/menu/tela_inicial.tscn")
	await foto("menu-inicial")
	await cena("res://scenes/opcoes/opcoes.tscn")
	await foto("opcoes")
	var nj = await cena("res://scenes/novo_jogo/novo_jogo.tscn")
	await foto("novo-jogo-personagem")
	for i in [1, 2, 3]:
		nj._mostrar(i)
		await foto(["", "novo-jogo-pet", "novo-jogo-origem", "novo-jogo-regiao"][i])

	# Casa e celular.
	partida()
	var casa = await cena("res://scenes/casa/casa.tscn")
	await foto("casa-hud")
	casa._abrir_celular()
	await esperar(0.8)
	var celular = casa.get_node_or_null("Palco/Celular")
	if celular == null:
		falhou("celular")
	else:
		await foto("celular-inicio")
		for app in ["vagas", "mensagens", "empregos", "agenda", "trabalho", "transporte", "banco", "saude", "evolucao"]:
			celular.selecionar_app(app)
			await foto("app-" + app)
			if app == "vagas" and not game.state.vagas.is_empty():
				celular.app().abrir_detalhe(str(game.state.vagas[0]["id"]))
				await foto("app-vagas-detalhe")

	# Processo seletivo (modo exemplo das cenas).
	await cena("res://scenes/teste/teste_tecnico.tscn")
	await foto("teste-tecnico")
	var entrevista = await cena("res://scenes/entrevista/entrevista.tscn")
	await esperar(1.5)
	await foto("entrevista-apresentacao")
	if entrevista.acao() and not entrevista.acao().disabled:
		entrevista.acao().pressed.emit()
		await esperar(1.5)
		await foto("entrevista-conversa")

	# Expediente: decisão de entrada, videochamadas, daily, quadro, desafio e XP.
	partida()
	contratar()
	var s: GameState = game.state
	s.minuto = Trabalho.aviso_entrada(s)
	casa = await cena("res://scenes/casa/casa.tscn")
	game._sincronizar_pausas_automaticas()
	var convite = game.get_node("ConviteDaily")
	convite._atualizar(s)
	await foto("expediente-decisao-de-entrada")
	game.acao_trabalho("iniciar")
	var trabalho = await cena("res://scenes/trabalho/trabalho.tscn")
	await foto("expediente-onboarding")
	if trabalho._videochamada.respostas().is_empty():
		falhou("onboarding")
	else:
		trabalho._videochamada.respostas()[0].pressed.emit()
	await esperar()
	game.acao_trabalho("esperar_daily")
	convite._atualizar(s)
	await foto("expediente-convite-daily")
	convite._entrar.pressed.emit()
	await esperar()
	await foto("expediente-daily")
	if not trabalho._videochamada.respostas().is_empty():
		trabalho._videochamada.respostas()[0].pressed.emit()
	await esperar()
	game.rodando = false
	await foto("expediente-quadro")
	s.energia = 100
	game.acao_trabalho("tarefa", 1)
	trabalho._computador.atualizar()
	await foto("expediente-desafio")
	var d: Dictionary = s.trabalho["jornada"].get("desafio", {})
	if d.is_empty():
		falhou("desafio")
	else:
		game.acao_trabalho("responder", int(d["correta"]))
		await esperar(0.3)
		await foto("expediente-xp")
	s.energia = 100
	if s.trabalho["jornada"]["fase"] == "quadro":
		game.acao_trabalho("tarefa", 2)
		d = s.trabalho["jornada"].get("desafio", {})
		if not d.is_empty():
			var errada := 0
			for i in 4:
				if i != int(d["correta"]) and i != int(d["parcial"]):
					errada = i
					break
			game.acao_trabalho("responder", errada)
	await esperar(3.5)
	if s.trabalho["jornada"]["fase"] == "interrupcao":
		await foto("expediente-call-do-colega")
		trabalho._videochamada.respostas()[1].pressed.emit()
		await esperar()
	trabalho._computador.atualizar()
	await foto("expediente-quadro-com-bug")
	# Conversa sobre ausência (dia seguinte com daily perdida).
	s.trabalho["daily_pendente"] = true
	s.trabalho["daily_falta_dia"] = s.dia - 1
	s.trabalho["jornada"]["fase"] = "justificativa"
	trabalho._mostrar()
	await foto("expediente-conversa-ausencia")

	# Fim de jogo (exemplo da cena).
	game.state.fim_de_jogo = {}
	await cena("res://scenes/fim_de_jogo/fim_de_jogo.tscn")
	await foto("fim-de-jogo")

	_devolver()
	print("Documentação: %d capturas, %d falhas %s" % [_n, falhas.size(), str(falhas)])
	quit(0 if falhas.is_empty() else 1)

func _devolver() -> void:
	if _tinha_save:
		var f := FileAccess.open("user://save.json", FileAccess.WRITE)
		if f:
			f.store_buffer(_save)
	elif FileAccess.file_exists("user://save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save.json"))
