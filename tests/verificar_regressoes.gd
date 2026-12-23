extends SceneTree

var falhas := 0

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
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/regressao-%s.png" % nome)

func rodar() -> void:
	create_timer(60).timeout.connect(func(): quit(1))
	root.size = Vector2i(844, 390)
	var game := root.get_node("Game")
	game.state = Simulation.nova_partida({"semente": 42})
	game.rodando = false
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\nfunc tem_save() -> bool:\n\treturn false\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	root.get_node("Settings").reduzir_movimento = true
	var etapa: Control = load("res://scenes/novo_jogo/etapa_personagem.gd").new()
	var personagem := Catalogo.personagem_padrao()
	personagem["cabelo"] = "curto"
	personagem["peca"] = "camiseta"
	etapa.escolhas = {"personagem": personagem}
	root.add_child(etapa)
	await acomodar()
	for texto in ["Baixo", "Magro", "Alto", "Gordo", "Médio"]:
		var achou := false
		for botao in etapa.find_children("*", "Button", true, false):
			if botao.text == texto:
				achou = true
				verificar(not botao.disabled, texto + " fica disponível")
		verificar(achou, texto + " aparece na criação")
		await acomodar()

	verificar(etapa.escolhas["personagem"]["altura"] == "medio", "altura sem arquivo não muda")
	verificar(etapa.escolhas["personagem"]["corpo"] == "medio", "corpo sem arquivo não muda")
	verificar(etapa._vitrine._figura.usa_paper(), "combinação completa usa o paper doll")
	var imagem: Image = etapa._vitrine._figura.textura().get_image()
	game.state = GameState.from_dict(Simulation.nova_partida(etapa.escolhas).to_dict())
	var moradores: Control = load("res://ui/moradores.gd").new()
	root.add_child(moradores)
	verificar(moradores._figura.usa_paper(), "casa usa o paper doll")
	verificar(moradores._figura.textura().get_image().get_data() == imagem.get_data(), "casa preserva a aparência após save")
	verificar(moradores._figura.position == moradores.pe_personagem - moradores._figura.ancora_pes(), "pés da casa no mesmo ponto")
	await captura("personagem")
	moradores.queue_free()
	etapa.queue_free()
	await acomodar()
	var celular: Control = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(celular)
	game.state.vagas[0]["cargo"] = "Unicórnio Analista de BI Júnior com muitas responsabilidades"
	game.state.vagas[0]["empresa"] = "Codeify IT Services Consultoria Corporativa"
	celular.abrir_app("vagas")
	await acomodar()
	var app: Control = celular._app
	var scroll: ScrollContainer = app.get("_lista_rolagem")
	# Celular V4: a lista do Linkadão usa a área do manifesto (552 de largura), sem scroll horizontal.
	verificar(scroll.size.x <= 552 and scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED, "Linkadão não cresce horizontalmente")
	var cartoes: Array = app.cartoes()
	verificar(not cartoes.is_empty(), "Linkadão mostra cartões")
	for cartao in cartoes:
		verificar(cartao.size.x <= 552, "cartão cabe no painel")
	await captura("linkadao")
	game.state.emprego = {"candidatura": "pj", "empresa": "Codeify IT Services", "inicio_dia": 11, "salario": 270000, "pagamento": "dia_10"}
	Banco.atualizar(game.state)
	celular.abrir_app("banco")
	await acomodar()
	app = celular._app
	app._mudar_aba(3)
	await acomodar()
	var textos := ""
	for rotulo in app._conteudo.get_children():
		textos += rotulo.text + "\n"
	verificar(textos.contains("10 Fevereiro 2024"), "data PJ usa dia do mês")
	verificar(textos.contains("R$ 2.700,00/mês"), "demonstrativo mostra salário contratado")
	verificar(textos.contains("21/31 = R$ 1.829,03"), "demonstrativo explica proporcional")
	await captura("banco")
	app._rolagem.scroll_vertical = 10000
	await acomodar()
	await captura("demonstrativo")
	app._mudar_aba(1)
	app._abrir_conta("aluguel:30")
	var saldo: int = game.state.saldo
	app._acao.pressed.emit()
	verificar(game.state.saldo == saldo, "primeiro clique apenas confirma")
	app._acao.pressed.emit()
	verificar(game.state.saldo == saldo - game.state.aluguel, "confirmação paga boleto")
	celular.queue_free()
	await acomodar()
	var teste: Control = load("res://scenes/teste/teste_tecnico.tscn").instantiate()
	root.add_child(teste)
	teste._vaga.text = "Codeify IT Services · Unicórnio Analista de BI Júnior"
	teste._avancar()
	teste._responder(0)
	await acomodar()
	var janela: Control = teste.get_node("Palco/Janela")
	verificar(janela.size.x <= 804 and janela.size.y <= 366, "teste técnico cabe no palco")
	verificar(janela.get_global_rect().encloses(teste._proxima.get_global_rect()), "Próxima cabe na janela")
	await captura("teste")
	for pergunta in BancoPerguntas.todas():
		var p: Dictionary = pergunta.duplicate(true)
		p["eliminada"] = -1
		teste._mostrar_pergunta(p)
		teste._feedback.text = "Certo! " + str(p["explicacao"])
		teste._proxima.show()
		await acomodar()
		verificar(janela.size.x <= 804 and janela.size.y <= 366, "pergunta longa cabe: " + str(p.get("id", "")))
	teste.queue_free()
	await acomodar()
	game.state = Simulation.nova_partida({"semente": 42})
	game.rodando = false
	game.chegada_pendente = false
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await acomodar()
	casa._pausar()
	casa._abrir_opcoes()
	await acomodar()
	var opcoes: Control = casa.get_node_or_null("Opcoes")
	verificar(opcoes != null, "pausa abre opções")
	if opcoes != null:
		var figura_z: int = casa._moradores._figura.z_index
		var hud_z: int = casa.get_node("Palco/Botoes").z_index
		verificar(opcoes.z_index > figura_z, "opções ficam acima do personagem")
		verificar(opcoes.z_index > hud_z, "opções ficam acima do HUD da casa")
		verificar(opcoes.z_index > casa.get_node("Palco/Pausa").z_index, "opções ficam acima da pausa")
	await captura("opcoes-casa")
	if opcoes != null:
		opcoes.fechar()
	casa.queue_free()
	paused = false
	await acomodar()
	print("Regressões de interface: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
