extends SceneTree
## Verificação de interface: app Saúde no dock, HUD de humor/estresse e tela de Fim de Jogo.
## godot --headless -s tests/verificar_consequencias.gd
## Com janela, -- --capturas grava PNGs em /tmp/consequencias-*.png.

var falhas := 0
var game: Node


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
		root.get_texture().get_image().save_png("/tmp/consequencias-%s.png" % nome)


func rodar() -> void:
	create_timer(40.0).timeout.connect(func(): quit(1))
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nvar dados: Dictionary = {}\nfunc escrever(d: Dictionary) -> Error:\n\tdados = d.duplicate(true)\n\treturn OK\nfunc ler() -> Dictionary:\n\treturn dados.duplicate(true)\n"
	verificar(memoria.reload() == OK, "save isolado")
	root.get_node("SaveSystem").set_script(memoria)
	game = root.get_node("Game")
	root.get_node("Settings").reduzir_movimento = true
	root.size = Vector2i(844, 390)

	game.state = Simulation.nova_partida({
		"pet": {"tipo": "cachorro", "raca": "caramelo", "nome": "Deploy"},
		"origem": "autodidata",
		"semente": 42,
	})
	game.state.estresse = 65
	game.state.humor = 50
	game.rodando = false

	# 1. Casa mostra indicador de humor e estresse.
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	current_scene = casa
	await acomodar()
	game.rodando = false
	var humor: Label = casa.get_node("%HumorValor")
	var estresse: Label = casa.get_node("%EstresseValor")
	verificar(humor != null and humor.text.contains("50%"), "HUD da casa mostra humor")
	verificar(estresse != null and estresse.text.contains("65%"), "HUD da casa mostra estresse")

	# 2. Abre Celular e acessa app Saúde pelo dock.
	var celular: Control = load("res://scenes/celular/celular.tscn").instantiate()
	casa.get_node("Palco").add_child(celular)
	await acomodar()
	var botao_saude: Button
	for b in celular.get_node("%TelaHome").find_children("*", "Button", true, false):
		if b.tooltip_text == "Saúde":
			botao_saude = b
			break
	verificar(botao_saude != null, "botão Saúde existe na home")
	botao_saude.pressed.emit()
	await acomodar()
	var app: Control = celular._app
	verificar(app.titulo() == "SAÚDE", "dock abre app Saúde")
	var area := Rect2(app.global_position, Vector2(536, 204))
	verificar(area.encloses(app.get("_rolagem").get_global_rect()), "rolagem cabe na tela do celular")
	verificar(area.encloses(app.get("_status").get_global_rect()), "rodapé cabe na tela do celular")
	verificar(app.get("_rolagem").get_global_rect().end.y <= app.get("_status").global_position.y, "conteúdo não cobre rodapé")
	await captura("app-saude")

	# 3. Executa Caminhada pelo botão real e verifica atualização.
	var estresse_antes: int = game.state.estresse
	var humor_antes: int = game.state.humor
	for b in app.find_children("*", "Button", true, false):
		if b.text.begins_with("Caminhada"):
			b.pressed.emit()
			break
	await acomodar()
	verificar(game.state.estresse == estresse_antes - 10, "caminhada reduz estresse")
	verificar(game.state.humor == humor_antes + 6, "caminhada melhora humor")
	for b in app.find_children("*", "Button", true, false):
		if b.text.begins_with("Caminhada"):
			verificar(b.disabled, "botão desativa após uso diário")

	# 4. Aposentadoria em 2 cliques dentro do app Saúde.
	game.state.saldo = Consequencias.meta_aposentadoria(game.state)
	app._mostrar()
	await acomodar()
	var botao_aposentar: Button
	for b in app.find_children("*", "Button", true, false):
		if b.text.begins_with("Aposentar"):
			botao_aposentar = b
			break
	verificar(botao_aposentar != null, "botão Aposentar aparece ao atingir meta")
	botao_aposentar.pressed.emit()
	await acomodar()
	verificar(not Consequencias.encerrado(game.state), "primeiro clique apenas confirma aposentadoria")
	for b in app.find_children("*", "Button", true, false):
		if b.text.begins_with("Confirmar aposentadoria"):
			b.pressed.emit()
			break
	await acomodar()
	verificar(Consequencias.encerrado(game.state) and game.state.fim_de_jogo["tipo"] == "aposentadoria", "segundo clique encerra com aposentadoria")
	verificar(current_scene != null and current_scene.scene_file_path == "res://scenes/fim_de_jogo/fim_de_jogo.tscn", "aposentar troca automaticamente para a tela de Fim de Jogo")
	if is_instance_valid(casa):
		casa.queue_free()
	if current_scene != null and current_scene.scene_file_path == "res://scenes/fim_de_jogo/fim_de_jogo.tscn":
		current_scene.queue_free()
	await acomodar()

	# 5. Tela de Fim de Jogo: limites, dados e reduzir movimento.
	for tipo in ["aposentadoria", "burnout", "avc", "falencia"]:
		game.state.fim_de_jogo = {
			"tipo": tipo, "titulo": tipo.to_upper(), "texto": "Resumo satírico do final " + tipo,
			"dia": 42, "saldo": 123456, "moeda": "R$", "entregas": 12, "demissoes": 1, "skills": 7, "empresa": "TechNorte",
		}
		var fim: Control = load("res://scenes/fim_de_jogo/fim_de_jogo.tscn").instantiate()
		root.add_child(fim)
		await acomodar()
		var palco := Rect2(fim.get_node("Palco").global_position, Vector2(844, 390))
		verificar(palco.encloses(fim.get_node("Palco/Janela").get_global_rect()), "janela cabe no palco (%s)" % tipo)
		verificar(palco.encloses(fim.get_node("Palco/MolduraVitrine").get_global_rect()), "vitrine cabe no palco (%s)" % tipo)
		var pos: Vector2 = fim._boneco.position
		await acomodar()
		verificar(fim._boneco.position == pos, "reduzir movimento mantém boneco parado (%s)" % tipo)
		if tipo == "burnout":
			await captura("fim-burnout")
		if tipo == "aposentadoria":
			root.get_node("Settings").reduzir_movimento = false
			await create_timer(0.3).timeout
			verificar(fim._boneco.position != pos, "boneco anima na aposentadoria com movimento ligado")
			root.get_node("Settings").reduzir_movimento = true
		fim.queue_free()
		await acomodar()

	print("Consequências, app Saúde e Fim de Jogo: %d falhas" % falhas)
	quit(0 if falhas == 0 else 1)
