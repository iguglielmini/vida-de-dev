extends SceneTree
## Capturas reais da quitinete jogável V1.2.
## godot -s tests/capturar_moradias_v12.gd

var pasta := ""
var quadros := ""
var _indice := 0


func _init() -> void:
	rodar.call_deferred()


func acomodar(n := 2) -> void:
	for i in n:
		await process_frame


func salvar(nome: String) -> void:
	await process_frame
	await process_frame
	root.get_texture().get_image().save_png(pasta + nome)


func gravar() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(quadros)
	root.get_texture().get_image().save_png(quadros.path_join("quadro_%04d.png" % _indice))
	_indice += 1


func _partida(minuto: int) -> void:
	var game: Node = root.get_node("Game")
	game.state = Simulation.nova_partida({
		"personagem": CatalogoCaminhadaV3A.aparencia_piloto("m"),
		"pet": {"tipo": "cachorro", "raca": "pug", "nome": "Pug"},
		"origem": "bootcamp",
		"regiao_grupo": "brasil",
		"regiao_lugar": "Paraíba",
	})
	game.state.minuto = minuto
	game.chegada_pendente = false
	game.rodando = false
	root.get_node("Settings").reduzir_movimento = false
	root.get_node("Settings").caminhada_casa = true


func _casa() -> Control:
	load("res://tests/apoio_progressao.gd").concluir_distribuicao(root.get_node("Game").state)
	var casa: Control = load("res://scenes/casa/casa.tscn").instantiate()
	root.add_child(casa)
	return casa


func _gravar_por(duracao_ms: int, passo: int) -> void:
	var i := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < duracao_ms:
		if i % passo == 0:
			await gravar()
		else:
			await process_frame
		i += 1
	print("captura circulacao quadros=", _indice)


func rodar() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("captura precisa de janela")
		quit(1)
		return
	create_timer(90).timeout.connect(func():
		printerr("captura v12 estourou o tempo")
		quit(1)
	)
	pasta = ProjectSettings.globalize_path("res://_arquivo_local/relatorios_validacao/moradias_v12/")
	quadros = pasta.path_join("quadros")
	DirAccess.make_dir_recursive_absolute(pasta)
	DirAccess.make_dir_recursive_absolute(quadros)
	root.size = Vector2i(844, 390)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)

	_partida(7 * 60 + 30)
	var casa := _casa()
	await acomodar(10)
	await salvar("quitinete-v12-manha.png")
	casa.queue_free()
	await acomodar(4)

	_partida(12 * 60)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-v12-dia.png")
	var img := root.get_texture().get_image()
	img.get_region(Rect2i(0, 160, 280, 200)).save_png(pasta + "detalhe-cama-v12.png")
	img.get_region(Rect2i(250, 160, 280, 200)).save_png(pasta + "detalhe-estacao-v12.png")
	casa.queue_free()
	await acomodar(4)

	_partida(17 * 60 + 30)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-v12-tarde.png")
	casa.queue_free()
	await acomodar(4)

	_partida(21 * 60)
	casa = _casa()
	await acomodar(10)
	await salvar("quitinete-v12-noite.png")
	casa.queue_free()
	await acomodar(4)

	_partida(12 * 60)
	casa = _casa()
	await acomodar(10)
	var moradores = casa.get_node("%Moradores")
	moradores.ir_para(CatalogoMoradiasV1.ponto_aproximacao("quitinete", "aproximar_estacao"))
	await _gravar_por(3500, 2)
	moradores.ir_para(CatalogoMoradiasV1.ponto_aproximacao("quitinete", "dormir"))
	await _gravar_por(3500, 2)
	moradores._destino_jogador = false
	await _gravar_por(5000, 3)
	casa.queue_free()

	print("capturas v12 em ", pasta)
	quit()
