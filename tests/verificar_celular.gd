extends SceneTree
## Integração real dos apps e seus limites. Não escreve no save do jogador.
## godot --headless -s tests/verificar_celular.gd
## Sem --headless, -- --capturas grava PNGs em /tmp/vida-de-dev-*.png.

var _falhas: Array[String] = []
var _game: Node
var _celular: Control


func _init() -> void:
	_rodar.call_deferred()


func _verificar(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
		printerr("FALHA: " + mensagem)


func _proposta(vaga_id: String) -> Dictionary:
	ProcessoSeletivo.candidatar(_game.state, Catalogo.vaga(vaga_id))
	var c := ProcessoSeletivo.situacao(_game.state, vaga_id)
	c["etapa"] = "entrevista"
	ProcessoSeletivo.registrar_entrevista(_game.state, c["id"], 100, 0)
	return c


func _acomodar() -> void:
	for i in 6:
		await process_frame


func _capturar(nome: String) -> void:
	if OS.get_cmdline_user_args().has("--capturas") and DisplayServer.get_name() != "headless":
		await create_timer(2.6).timeout # espera o aviso temporário sair
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/vida-de-dev-%s.png" % nome)


func _limites(app: Control) -> void:
	var area := Rect2(app.global_position, Vector2(548, 204))
	for nome in ["_acao", "_recusar", "_rodape"]:
		var no: Control = app.get(nome)
		_verificar(area.encloses(no.get_global_rect()), nome + " dentro do celular")
	var rolagem: ScrollContainer = app.get("_corpo_rolagem")
	_verificar(area.encloses(rolagem.get_global_rect()), "texto rola dentro do celular")
	_verificar(rolagem.get_global_rect().end.y <= app.get("_rodape").global_position.y, "texto não cobre botões")


func _dentro_de(no: Node, nome: String) -> bool:
	var pai := no.get_parent()
	while pai != null:
		if pai.name == nome:
			return true
		pai = pai.get_parent()
	return false


func _rodar() -> void:
	create_timer(40.0).timeout.connect(func():
		printerr("Verificação da interface excedeu 40 segundos.")
		quit(1))
	# Substitui apenas a escrita em disco durante este processo de teste.
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	_verificar(memoria.reload() == OK, "stub de save carrega")
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_game.state = Simulation.nova_partida({"semente": 42})
	_game.rodando = false
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	_celular = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(_celular)
	var partida: GameState = _game.state
	await _verificar_abas_mensagens()
	# Reproduz o feed antigo da captura: descrição e requisito eram iguais.
	_game.state = GameState.from_dict({"schema_version": 4})
	_celular.abrir_app("vagas")
	await _acomodar()
	# Linkadão (V1 e V4): o lado negativo e o requisito ficam no detalhe da vaga, não no cartão.
	var linkadao: Control = _celular._app
	for vaga in _game.state.vagas:
		linkadao.abrir_detalhe(vaga["id"])
		await _acomodar()
		var rotulos: Array[Node] = linkadao.detalhe().find_children("*", "Label", true, false)
		var negativas := 0
		var requisitos := 0
		for rotulo in rotulos:
			if rotulo.text == "Na prática: " + Catalogo.lado_negativo_da_vaga(vaga):
				negativas += 1
				# Celular V4: o lado negativo fica no bloco "Pontos negativos" (borda coral), texto creme.
				_verificar(_dentro_de(rotulo, "Negativos"), "lado negativo no bloco de negativos")
			if str(rotulo.text) == str(vaga["requisito"]):
				requisitos += 1
		_verificar(negativas == 1, "cada vaga tem seu lado negativo")
		_verificar(requisitos == 1, "requisito antigo aparece uma vez")
		linkadao.fechar_detalhe()
		await _acomodar()
	await _capturar("linkadao")
	_game.state = partida
	_celular.abrir_app("empregos")
	await _acomodar()
	_verificar(_celular._app.subtitulo() == "Open to boleto", "app sem emprego")
	await _capturar("sem-emprego")
	var a := _proposta("technorte_jr")
	var b := _proposta("kaboom_jr")
	# Remove o e-mail: a proposta precisa continuar acessível pelo app Empregos.
	ProcessoSeletivo.excluir_mensagem(_game.state, _game.state.mensagens[0]["id"])
	_celular.abrir_proposta(a["id"])
	await _acomodar()
	var app: Control = _celular._app
	_verificar(not app.get("_apagar").visible, "proposta sem e-mail não oferece apagar")
	_verificar(app.get("_acao").visible and app.get("_recusar").visible, "botões de proposta disponíveis")
	_verificar(str(app.get("_texto").text).contains("R$ 3.200,00"), "salário revelado")
	_limites(app)
	await _capturar("proposta")
	app.get("_acao").pressed.emit()
	await _acomodar()
	_verificar(_game.state.emprego.get("candidatura", "") == a["id"], "botão contrata")
	_verificar(_celular._app.titulo() == "EMPREGOS", "aceitar abre Empregos")
	_verificar(b["etapa"] == "proposta", "outra proposta continua aberta")
	app = _celular._app
	var chefe: Control = app.get("_chefe")
	var posicao := chefe.position
	await _acomodar()
	_verificar(chefe.position == posicao, "reduzir movimento mantém retrato parado")
	await _capturar("emprego")
	# Textos longos e troca de emprego não podem empurrar o rodapé para fora.
	b["empresa"] = "Consultoria de Sistemas Corporativos e Reuniões Intermináveis"
	_celular.abrir_proposta(b["id"])
	await _acomodar()
	app = _celular._app
	_verificar(app.get("_acao").text == "Aceitar troca", "troca explicitada no botão")
	_verificar(str(app.get("_texto").text).contains("você sai da TechNorte"), "troca explicada no texto")
	_limites(app)
	await _capturar("troca")
	app.get("_recusar").pressed.emit()
	await _acomodar()
	_verificar(b["etapa"] == "proposta_recusada", "botão recusa")
	_verificar(_game.state.emprego.get("candidatura", "") == a["id"], "recusar mantém emprego")
	var c := _proposta("itaqua_jr")
	_celular.abrir_proposta(c["id"])
	_game.state.dia = 3
	_game.state.minuto = GameClock.FIM_DIA
	_game.dormir()
	await _acomodar()
	_celular.abrir_proposta(c["id"])
	await _acomodar()
	_verificar(not _celular._app.get("_acao").visible, "expiração remove aceitar com app aberto")
	_verificar(not _celular._app.get("_recusar").visible, "expiração remove recusar")
	# Também monta a versão animada e verifica que há movimento.
	root.get_node("Settings").reduzir_movimento = false
	_celular.abrir_app("empregos")
	await create_timer(0.8).timeout
	_verificar(_celular._app.get("_chefe").position.y != 2, "retrato animado respira")
	_celular.queue_free()
	await process_frame
	# Carrega e monta a entrevista em modo exemplo, que usa o sorteio da linha 59.
	var script_entrevista: GDScript = load("res://scenes/entrevista/entrevista.gd")
	_verificar(script_entrevista != null and script_entrevista.can_instantiate(), "script da entrevista compila")
	if script_entrevista != null and script_entrevista.can_instantiate():
		var entrevista: Control = load("res://scenes/entrevista/entrevista.tscn").instantiate()
		root.add_child(entrevista)
		await _acomodar()
		_verificar(not entrevista.get("_recrutador").is_empty(), "entrevista sorteia recrutador no modo exemplo")
		entrevista.queue_free()
		await process_frame
	print("Interface do celular e entrevista: %d falhas" % _falhas.size())
	quit(0 if _falhas.is_empty() else 1)


func _verificar_abas_mensagens() -> void:
	var partida: GameState = _game.state
	var s := GameState.new()
	_game.state = s
	_celular.abrir_app("mensagens")
	await _acomodar()
	var app: Control = _celular._app
	_verificar(app.get("_botoes").is_empty(), "caixa vazia não cria mensagens")
	_verificar(app.get("_aba_nao_lidas").text == "Não lidas (0)", "contador vazio")
	ProcessoSeletivo.enviar_mensagem(s, "RH · TechNorte", "Primeiro contato", "Seu currículo está em análise.")
	s.mensagens[0]["lida"] = true
	ProcessoSeletivo.enviar_mensagem(s, "RH · Kaboom Labs", "Convite para conversar", "Prometemos que são só cinco minutinhos.")
	ProcessoSeletivo.enviar_mensagem(s, "RH · Banco Itaquá", "Retorno do RH", "O processo avançou. O salário segue em análise.")
	_game.evento.emit("mensagem_nova")
	await _acomodar()
	_verificar(_celular._app == app, "novas mensagens não recriam o app")
	_verificar(app.get("_botoes").size() == 2, "Não lidas mostra apenas duas mensagens")
	_verificar(ProcessoSeletivo.nao_lidas(s) == 2, "abrir o app não lê automaticamente")
	_verificar(app.get("_aba_lidas").text == "Lidas (1)", "contador de lidas")
	await _capturar("mensagens-nao-lidas")
	app.get("_botoes")[0].pressed.emit()
	await _acomodar()
	_verificar(s.mensagens[2]["lida"], "abrir marca a mensagem escolhida como lida")
	_verificar(not s.mensagens[1]["lida"], "outra mensagem continua não lida")
	_verificar(app.get("_botoes").size() == 1, "mensagem sai de Não lidas")
	_verificar(app.get("_assunto").text == "Retorno do RH", "conteúdo continua aberto após mover")
	_verificar(app.get("_aba_nao_lidas").text == "Não lidas (1)", "contador atualiza ao ler")
	_verificar(app.get("_aba_lidas").text == "Lidas (2)", "contador de lidas aumenta")
	var volta := GameState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_verificar(volta.mensagens[2]["lida"] and not volta.mensagens[1]["lida"], "leitura preservada no save")
	app.get("_aba_lidas").pressed.emit()
	await _acomodar()
	_verificar(app.get("_botoes").size() == 2, "Lidas recebe a mensagem aberta")
	_verificar(ProcessoSeletivo.nao_lidas(s) == 1, "trocar de aba não lê outras mensagens")
	app.get("_botoes")[0].pressed.emit()
	var aberta: Dictionary = app.get("_aberta")
	ProcessoSeletivo.enviar_mensagem(s, "RH · DataCaju", "Mais uma etapa", "Só falta a entrevista da entrevista.")
	_game.evento.emit("mensagem_nova")
	await _acomodar()
	_verificar(app.get("_mostrar_lidas"), "nova mensagem não troca a aba")
	_verificar(app.get("_aberta") == aberta, "nova mensagem não interrompe a leitura")
	_verificar(app.get("_aba_nao_lidas").text == "Não lidas (2)", "nova mensagem entra em Não lidas")
	var area := Rect2(app.global_position, Vector2(548, 204))
	for campo in ["_aba_nao_lidas", "_aba_lidas", "_rolagem_lista"]:
		var controle: Control = app.get(campo)
		_verificar(area.encloses(controle.get_global_rect()), campo + " cabe no celular")
	await _capturar("mensagens-lidas")
	app.get("_apagar").pressed.emit()
	app.get("_apagar").pressed.emit()
	await _acomodar()
	_verificar(s.mensagens.size() == 3, "exclusão remove só a mensagem aberta")
	_verificar(app.get("_aba_lidas").text == "Lidas (1)", "exclusão atualiza contador")
	_verificar(ProcessoSeletivo.nao_lidas(s) == 2, "excluir não abre outra não lida")
	app.get("_aba_nao_lidas").pressed.emit()
	app.get("_botoes")[0].pressed.emit()
	app.get("_botoes")[0].pressed.emit()
	await _acomodar()
	_verificar(app.get("_botoes").is_empty(), "última leitura esvazia Não lidas")
	_verificar(not app.get("_aberta").is_empty(), "última mensagem continua legível")
	_celular.abrir_app("inicio")
	_celular.abrir_app("mensagens")
	await _acomodar()
	_verificar(_celular._app.get("_assunto").text == "Tudo em dia!", "aba Não lidas tem estado vazio claro")
	_verificar(_celular._app.get("_aba_lidas").text == "Lidas (3)", "histórico continua acessível ao reabrir")
	_game.state = partida
