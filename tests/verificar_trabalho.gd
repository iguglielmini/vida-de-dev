extends SceneTree
## Fluxos reais de UI sem escrever no save do jogador. -- --capturas grava /tmp/trabalho-*.png.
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
		root.get_texture().get_image().save_png("/tmp/trabalho-%s.png" % nome)

func apertar(prefixo: String) -> void:
	for b in cena.find_children("*", "Button", true, false):
		if b.text.begins_with(prefixo) and not b.disabled:
			b.pressed.emit()
			await acomodar()
			return
	verificar(false, "botão disponível: " + prefixo)

func limites() -> void:
	var area := Rect2(cena.get_node("Palco").global_position, Vector2(844, 390))
	verificar(area.encloses(cena._scroll.get_global_rect()), "rolagem cabe no palco")
	verificar(cena._conteudo.size.x <= cena._scroll.size.x, "textos não alargam expediente")
	for b in [cena._casa, cena._pausa]:
		verificar(area.encloses(b.get_global_rect()), "rodapé cabe")

func abrir() -> void:
	if is_instance_valid(cena):
		cena.queue_free()
		await process_frame
	var minuto := int(game.state.minuto)
	cena = load("res://scenes/trabalho/trabalho.tscn").instantiate()
	root.add_child(cena)
	game.rodando = false
	await acomodar()
	verificar(game.state.minuto == minuto, "abrir expediente não adianta o relógio")
	limites()

func rodar() -> void:
	create_timer(50).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	game = root.get_node("Game")
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)
	game.state = Simulation.nova_partida({"semente": 42, "origem": "autodidata"})
	game.state.dia = 8
	game.state.emprego = {"candidatura": "a", "empresa": "Consultoria de Reuniões Intermináveis e Sistemas Corporativos", "contrato": "CLT remoto", "inicio_dia": 1, "salario": 270000, "pagamento": "clt"}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.state.minuto = 540
	await abrir()
	await apertar("Iniciar expediente")
	await captura("onboarding")
	await apertar("Teste do caso corrigido")
	await apertar("Aguardar chamada")
	await apertar("Entrar na daily")
	await apertar("Pedir ajuda")
	verificar(game.state.trabalho["jornada"]["fase"] == "quadro", "daily abre quadro")
	limites()
	await captura("quadro")
	await apertar("T-") # Expediente V2: card com código e pontos
	await captura("desafio")
	var dados: Dictionary = JSON.parse_string(JSON.stringify(game.state.to_dict()))
	game.state = GameState.from_dict(dados)
	await abrir()
	var jornada: Dictionary = game.state.trabalho.get("jornada", {})
	verificar(str(jornada.get("fase", "")) == "desafio", "save retoma desafio")
	var d: Dictionary = jornada.get("desafio", {})
	verificar(d.has("opcoes") and d.has("correta"), "desafio salvo tem opções")
	if d.has("opcoes") and d.has("correta"):
		await apertar(str(d["opcoes"][int(d["correta"])]))
		await apertar("Executar")
		await apertar("T-") # correta conclui; abre o próximo card
		d = game.state.trabalho["jornada"].get("desafio", {})
		if d.has("opcoes") and d.has("correta"):
			await apertar(str(d["opcoes"][int(d["correta"])]))
			await apertar("Executar")
			await apertar("Combinar outro")
			await apertar("Cumprir restante")
	verificar(game.state.trabalho["jornada"]["fase"] == "concluido", "home office encerra em casa")
	await captura("resumo")
	# Presencial, cancelamento e retorno são testados na mesma tela de ações.
	game.state = Simulation.nova_partida({"semente": 42})
	game.state.dia = 8
	game.state.emprego = {"candidatura": "b", "empresa": "Firma Presencial", "contrato": "PJ presencial", "inicio_dia": 1}
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(game.state)
	game.state.minuto = 480
	for i in 100:
		game.state.semente = i
		if Transporte.cancela(game.state, 0, false):
			break
	await abrir()
	await captura("transporte")
	await apertar("Carro por app")
	verificar(game.state.trabalho["jornada"]["fase"] == "pronto", "cancelamento mantém escolha")
	await captura("cancelamento")
	await apertar("Carro por app")
	await captura("trajeto")
	verificar(cena._casa.disabled, "não teletransporta para casa")
	game.state = GameState.from_dict(JSON.parse_string(JSON.stringify(game.state.to_dict())))
	await abrir()
	await apertar("Chegar ao destino")
	verificar(int(game.state.trabalho["jornada"]["atraso"]) >= 20, "atraso aparece na jornada")
	await captura("presencial")
	await apertar("Explicar que o motorista")
	await apertar("Não prestar atenção")
	await apertar("Aguardar chamada")
	await apertar("Entrar na daily")
	await apertar("Informar progresso")
	await apertar("Cumprir restante")
	await apertar("Voltar a pé")
	await apertar("Chegar ao destino")
	verificar(not cena._casa.disabled, "casa liberada após retorno")
	# App da garagem: confirmação e proteção contra compra repetida.
	cena.queue_free()
	await process_frame
	var celular: Control = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(celular)
	celular.abrir_app("transporte")
	await acomodar()
	var app: Control = celular._app
	var saldo: int = game.state.saldo
	app._comprar("bicicleta")
	verificar(game.state.saldo == saldo, "primeiro toque confirma compra")
	await captura("garagem")
	app._comprar("bicicleta")
	verificar(game.state.veiculos.has("bicicleta"), "garagem compra bicicleta")
	verificar(game.state.saldo == saldo - Transporte.preco(game.state, "bicicleta"), "compra debita uma vez")
	verificar(app.get_child(0).size.x <= 536, "garagem cabe no celular")
	celular.queue_free()
	await process_frame
	# Reduzir movimento mantém pose e cenário parados.
	await abrir()
	var posicao: Vector2 = cena._ambiente._dev.position
	await create_timer(0.25).timeout
	verificar(cena._ambiente._dev.position == posicao, "reduzir movimento respeitado")
	cena.queue_free()
	await process_frame
	print("Interface de trabalho: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
