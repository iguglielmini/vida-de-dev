extends SceneTree
## Capturas reais do Celular V3. Precisa de janela.
## godot -s tests/capturar_celular_v3.gd
## godot -s tests/verificar_celular_v3.gd -- --capturas
## GIF: os quadros saem em gif_quadros/; depois python3 tools/montar_gif_celular_v3.py

const PASTA := "res://_arquivo_local/relatorios_validacao/celular_v3/"

var _game: Node
var _pasta := ""


func _init() -> void:
	_rodar.call_deferred()


func _esperar(n := 8) -> void:
	for i in n:
		await process_frame


func _esperar_pose() -> void:
	await create_timer(0.28).timeout
	await _esperar(4)


func _capturar(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_pasta + nome + ".png")


func _quadros(sequencia: String, n: int) -> void:
	var dir := _pasta + "gif_quadros/" + sequencia + "/"
	DirAccess.make_dir_recursive_absolute(dir)
	for i in n:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir + "%02d.png" % i)
		await process_frame
		await process_frame


func _rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("As capturas precisam de janela: rode sem --headless.")
		quit(1)
		return
	_pasta = ProjectSettings.globalize_path(PASTA)
	DirAccess.make_dir_recursive_absolute(_pasta)
	root.size = Vector2i(844, 390)
	var memoria := GDScript.new()
	memoria.source_code = "extends Node\nfunc escrever(_dados: Dictionary) -> Error:\n\treturn OK\n"
	memoria.reload()
	root.get_node("SaveSystem").set_script(memoria)
	_game = root.get_node("Game")
	_game.state = Simulation.nova_partida({"semente": 42, "pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"}})
	_game.rodando = false
	root.get_node("Settings").reduzir_movimento = false

	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await _esperar(16)
	await _capturar("01-casa-antes")
	casa._abrir_celular()
	await _quadros("abrir", 10)
	await _esperar_pose()
	await _capturar("02-home-pagina-1")
	var celular: Control = casa.get_node("Palco/Celular")
	celular._app.mostrar_pagina(1)
	await _esperar()
	await _capturar("03-home-pagina-2")
	celular._app.mostrar_pagina(0)
	await _esperar()
	celular.abrir_app("vagas")
	await _quadros("linkadao", 8)
	await _esperar_pose()
	await _capturar("04-linkadao")
	if celular._app.has_method("abrir_detalhe") and not _game.state.vagas.is_empty():
		celular._app.abrir_detalhe(_game.state.vagas[0]["id"])
		await _quadros("detalhe", 6)
		await _esperar()
		await _capturar("05-linkadao-detalhe")
		celular._app.fechar_detalhe()
		await _esperar()
	celular.abrir_app("inicio")
	await _esperar_pose()
	await _capturar("06-volta-home")
	for id in ["empregos", "banco", "mensagens", "agenda", "saude", "trabalho", "transporte"]:
		celular.abrir_app(id)
		await _esperar_pose()
		await _capturar("app-" + id)
	celular.abrir_app("banco")
	await _quadros("banco", 6)
	await _esperar_pose()
	celular.mostrar_popup("alerta", "Aviso", "Confira o vencimento no Banco.")
	await _esperar_pose()
	await _capturar("07-popup")
	celular.popup().fechar()
	await _esperar_pose()
	casa._fechar_celular()
	await _quadros("fechar", 8)
	await _esperar(10)
	await _capturar("08-casa-depois")
	casa.queue_free()
	await _esperar()

	root.get_node("Settings").reduzir_movimento = true
	casa = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	await _esperar(12)
	casa._abrir_celular()
	await _esperar_pose()
	await _capturar("09-reduzir-movimento")
	casa._fechar_celular()
	await _esperar()
	casa.queue_free()
	await _esperar()

	_game.state.personagem["barba"] = true
	_game.state.personagem["barba_estilo"] = "longa"
	_game.state.personagem["oculos"] = true
	_game.state.personagem["cabelo"] = "cacheado"
	_game.state.personagem = Aparencia.normalizar(_game.state.personagem)
	var celular2: Control = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(celular2)
	await _esperar_pose()
	await _capturar("10-personalizado")
	celular2.queue_free()
	await _esperar()

	_game.state = Simulation.nova_partida({
		"semente": 9,
		"pet": {},
		"personagem": {
			"sexo": "m", "corpo": "medio", "altura": "medio", "cabelo": "curto",
			"peca": "camiseta", "barba": false, "oculos": false,
		},
	})
	var celular3: Control = load("res://scenes/celular/celular.tscn").instantiate()
	root.add_child(celular3)
	await _esperar_pose()
	await _capturar("11-sem-pet")
	celular3.queue_free()
	print("Capturas do Celular V3 em ", _pasta)
	quit(0)
